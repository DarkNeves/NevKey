[CmdletBinding()]
param(
    [ValidateSet('Create', 'Build', 'BuildTransition')]
    [string] $Action = 'Create',

    [string] $LineagePath,

    [ValidatePattern('^https://github[.]com/[A-Za-z0-9][A-Za-z0-9-]*/[A-Za-z0-9][A-Za-z0-9._-]*$')]
    [string] $GithubUrl
)

$ErrorActionPreference = 'Stop'
$keyDirectory = Join-Path $env:LOCALAPPDATA 'NevKey\Signing'
$keyStorePath = Join-Path $keyDirectory 'nevkey-release.p12'
$certificatePath = Join-Path $keyDirectory 'nevkey-release.cer'
if (!$LineagePath) { $LineagePath = Join-Path $keyDirectory 'nevkey-release.lineage' }

function Get-PromptValue([Security.SecureString] $InputValue) {
    $pointer = [Runtime.InteropServices.Marshal]::SecureStringToBSTR($InputValue)
    try {
        [Runtime.InteropServices.Marshal]::PtrToStringBSTR($pointer)
    } finally {
        [Runtime.InteropServices.Marshal]::ZeroFreeBSTR($pointer)
    }
}

if ($Action -eq 'Create') {
    if ((Test-Path -LiteralPath $keyStorePath) -or (Test-Path -LiteralPath $certificatePath)) {
        throw 'Já existe um arquivo de assinatura neste destino. Preserve a identidade existente.'
    }
    $null = Get-Command keytool -ErrorAction Stop
} elseif (!(Test-Path -LiteralPath $keyStorePath)) {
    throw 'Crie a chave definitiva antes de compilar o APK release.'
}
if ($Action -eq 'BuildTransition') {
    if (!(Test-Path -LiteralPath $LineagePath -PathType Leaf)) {
        throw 'Forneça a linhagem validada antes de compilar a transição Android 13+.'
    }
    $lineagePin = (Get-Content -LiteralPath (Join-Path $PSScriptRoot '../android/nevkey-release-lineage.sha256') -Raw).Trim()
    if ((Get-FileHash -LiteralPath $LineagePath -Algorithm SHA256).Hash -ine $lineagePin) {
        throw 'A linhagem fornecida difere da que foi validada para o NevKey.'
    }
}

Write-Host 'NevKey | Senha local de assinatura'
if ($Action -eq 'Create') {
    Write-Host 'Defina a frase-senha neste prompt oculto. Use pelo menos 24 caracteres.'
} else {
    Write-Host 'Digite a frase-senha da chave definitiva somente neste prompt oculto.'
}
Write-Host 'O PKCS#12 usa a mesma frase-senha para o arquivo e a entrada da chave.'
$secret = Read-Host 'Frase-senha do keystore' -AsSecureString
if ($secret.Length -lt 24) {
    $secret.Dispose()
    throw 'A frase-senha deve ter pelo menos 24 caracteres.'
}

$priorPassword = $env:NEVKEY_RELEASE_STORE_PASSWORD
$priorGradleOptions = $env:GRADLE_OPTS
$priorTransition = $env:NEVKEY_TRANSITION_API33
$priorArm64 = $env:NEVKEY_RELEASE_ARM64
try {
    $env:NEVKEY_RELEASE_STORE_PASSWORD = Get-PromptValue $secret
    if ($Action -eq 'Create') {
        $confirmation = Read-Host 'Repita a frase-senha do keystore' -AsSecureString
        try {
            if ($env:NEVKEY_RELEASE_STORE_PASSWORD -cne (Get-PromptValue $confirmation)) {
                throw 'As frases-senha digitadas são diferentes.'
            }
        } finally {
            $confirmation.Dispose()
        }

        $directory = New-Item -ItemType Directory -Path $keyDirectory -Force
        if ($directory.Attributes -band [IO.FileAttributes]::ReparsePoint) {
            throw 'Selecione um diretório local sem redirecionamento para o keystore.'
        }
        $owner = [Security.Principal.WindowsIdentity]::GetCurrent().User
        $system = [Security.Principal.SecurityIdentifier]::new('S-1-5-18')
        $acl = [Security.AccessControl.DirectorySecurity]::new()
        $acl.SetOwner($owner)
        $acl.SetAccessRuleProtection($true, $false)
        foreach ($identity in @($owner, $system)) {
            $rule = [Security.AccessControl.FileSystemAccessRule]::new(
                $identity, 'FullControl', 'ContainerInherit,ObjectInherit', 'None', 'Allow'
            )
            $acl.AddAccessRule($rule)
        }
        Set-Acl -LiteralPath $keyDirectory -AclObject $acl

        & keytool -genkeypair -storetype PKCS12 -keystore $keyStorePath -storepass:env NEVKEY_RELEASE_STORE_PASSWORD -alias nevkey-release -keyalg RSA -keysize 3072 -sigalg SHA256withRSA -validity 11000 -dname 'CN=NevKey Release'
        if ($LASTEXITCODE -ne 0) { throw 'A geração da chave não foi concluída.' }
        & keytool -exportcert -storetype PKCS12 -keystore $keyStorePath -storepass:env NEVKEY_RELEASE_STORE_PASSWORD -alias nevkey-release -file $certificatePath
        if ($LASTEXITCODE -ne 0) { throw 'A chave foi criada. A exportação do certificado público precisa ser retomada.' }
        Write-Host 'Chave definitiva criada no diretório privado do Windows.'
        Write-Host "Certificado público SHA-256 $((Get-FileHash -LiteralPath $certificatePath).Hash)"
    } else {
        $env:GRADLE_OPTS = "$priorGradleOptions -Dorg.gradle.configuration-cache=false -Dorg.gradle.daemon=false".Trim()
        $env:NEVKEY_RELEASE_ARM64 = '1'
        $env:NEVKEY_TRANSITION_API33 = if ($Action -eq 'BuildTransition') { '1' } else { '0' }
        $sdk = if ($env:ANDROID_HOME) { $env:ANDROID_HOME } else { Join-Path $env:LOCALAPPDATA 'Android\Sdk' }
        $buildTools = Get-ChildItem -LiteralPath (Join-Path $sdk 'build-tools') -Directory |
            Where-Object { $_.Name -match '^\d+\.\d+\.\d+$' -and (Test-Path (Join-Path $_.FullName 'apksigner.bat')) } |
            Sort-Object { [version] $_.Name } -Descending | Select-Object -First 1
        if (!$buildTools) { throw 'Instale o Android SDK Build Tools para validar o APK.' }
        $apkSigner = Join-Path $buildTools.FullName 'apksigner.bat'
        Push-Location (Split-Path -Parent $PSScriptRoot)
        try {
            $buildFlags = @('--release', '--target-platform', 'android-arm64', '--no-pub')
            if ($GithubUrl) { $buildFlags += "--dart-define=NEVKEY_GITHUB_URL=$GithubUrl" }
            & flutter build apk @buildFlags
            if ($LASTEXITCODE -ne 0) { throw 'A compilação release falhou.' }
            $apk = 'build/app/outputs/flutter-apk/app-release.apk'
            $aapt = Join-Path $buildTools.FullName 'aapt2.exe'
            $badging = & $aapt dump badging $apk
            $abis = @($badging | Where-Object { $_ -match '^native-code:' })
            if ($LASTEXITCODE -ne 0 -or $abis.Count -ne 1 -or $abis[0] -notmatch "^native-code: 'arm64-v8a'\s*$") {
                throw 'O APK precisa conter apenas bibliotecas ARM64.'
            }
            if ($Action -eq 'BuildTransition') {
                $manifest = & $aapt dump xmltree --file AndroidManifest.xml $apk
                $minimum = [regex]::Match(($manifest -join "`n"), '(?m)minSdkVersion[^\r\n]*=(\d+)\s*$')
                if ($LASTEXITCODE -ne 0 -or !$minimum.Success -or [int] $minimum.Groups[1].Value -lt 33 -or
                    ($manifest -match 'DYNAMIC_RECEIVER_NOT_EXPORTED_PERMISSION')) {
                    throw 'O APK de transição precisa do manifesto Android 13+ validado.'
                }
                $lineage = (Resolve-Path -LiteralPath $LineagePath).Path
                $transitionApk = 'build/app/outputs/flutter-apk/nevkey-transition-android13.apk'
                & $apkSigner sign --ks $keyStorePath --ks-key-alias nevkey-release --ks-pass env:NEVKEY_RELEASE_STORE_PASSWORD --lineage $lineage --rotation-min-sdk-version 33 --v1-signing-enabled false --v2-signing-enabled false --out $transitionApk $apk
                if ($LASTEXITCODE -ne 0) { throw 'A assinatura com a linhagem validada falhou.' }
                $apk = $transitionApk
            }

            $pin = (Get-Content -Raw 'android/nevkey-release-cert.sha256').Trim()
            $verification = & $apkSigner verify --print-certs $apk
            $signers = @($verification | Where-Object { $_ -match 'certificate SHA-256 digest:' })
            if ($LASTEXITCODE -ne 0 -or $signers.Count -ne 1 -or $signers[0] -notmatch "$pin\s*$") {
                throw 'O certificado do APK produzido difere da identidade release esperada.'
            }
            Get-FileHash -LiteralPath $apk -Algorithm SHA256
        } finally {
            Pop-Location
        }
    }
} finally {
    $env:NEVKEY_RELEASE_STORE_PASSWORD = $priorPassword
    $env:GRADLE_OPTS = $priorGradleOptions
    $env:NEVKEY_TRANSITION_API33 = $priorTransition
    $env:NEVKEY_RELEASE_ARM64 = $priorArm64
    $secret.Dispose()
}
