# Assinatura Android e migração do NevKey

## Identidades de assinatura

A instalação anterior de `br.com.nevkey` usa o certificado `CN=Android Debug`, SHA-256 `534450c19fc568dafda8245541d8dddaa749bfb9e5674926c660a41af40f6922`. O APK de referência e o relatório Gradle conferem com a entrada `AndroidDebugKey` de `%USERPROFILE%\.android\debug.keystore`. O arquivo é a origem da assinatura anterior e deve ser preservado. O suporte a rotação usa o signatário legítimo da instalação. [Assinatura Android](https://developer.android.com/studio/publish/app-signing)

A chave definitiva foi gerada no Windows em `%LOCALAPPDATA%\NevKey\Signing\nevkey-release.p12`. O certificado `CN=NevKey Release` usa RSA de 3.072 bits e SHA-256, com validade de 24/12/2026 a 04/02/2057. A chave usa o alias `nevkey-release` e o SHA-256 público `a8cf700f638c7301ab391f2dec9aa72ea88b355673256d07a20f006f723c53ac`. A pasta está fora do Git e a ACL observada concede acesso ao proprietário e ao sistema. A frase-senha foi definida no prompt local oculto e o Gradle confirmou que o keystore abre com ela e contém o certificado fixado. A compilação sem a frase-senha falhou no controle de identidade. O APK de transição 1.0.0+17 foi assinado com essa chave e validado antes da atualização do Samsung. [Verificação do artefato](VALIDATION.md#transição-para-100-build-17)

## Build de distribuição

O Gradle verifica a origem externa do PKCS#12, o alias, o tamanho da chave e a igualdade do certificado com a impressão pública em `android/nevkey-release-cert.sha256`. O build release exige o perfil dedicado e falha antes de empacotar quando a configuração está ausente. A compilação em modo debug ou profile continua disponível para testes.

Para compilar o APK release ARM64, execute `pwsh -NoProfile -File .\scripts\NevKey-ReleaseKey.ps1 -Action Build`. O script solicita a frase-senha localmente e a disponibiliza ao processo de compilação. As credenciais do PKCS#12 não pertencem a `gradle.properties`, arquivos versionados ou argumentos de linha de comando. Depois do build, valide o identificador, o código da versão e o certificado público com as ferramentas do Android SDK. [Flutter para Android](https://docs.flutter.dev/deployment/android) · [apksigner](https://developer.android.com/tools/apksigner)

O NevKey 1.1.0+18 usa a compilação release regular, com mínimo de API 24, pacote `br.com.nevkey` e apenas bibliotecas ARM64. Use a linhagem somente para a transição de instalações ainda assinadas com a chave anterior. Para uma atualização sobre a 1.0.0+17 já migrada, valide o certificado definitivo e o código de versão do APK. A seção Sobre usa o repositório oficial `https://github.com/DarkNeves/NevKey`. O script local aceita `-GithubUrl` para compilações que precisem de outro repositório GitHub.

## Cópias de segurança do keystore

1. Guarde uma cópia do PKCS#12 em uma mídia criptografada sob seu controle e outra em local independente. Preserve com elas o certificado público, a impressão SHA-256, o alias e a documentação da linhagem se uma rotação for adotada.
2. Guarde a frase-senha em um meio independente das cópias e do próprio cofre NevKey. Isso evita depender de um dispositivo ou credencial que você esteja tentando recuperar.
3. Verifique cada cópia com `keytool -list -v -storetype PKCS12 -keystore CAMINHO_DA_COPIA -alias nevkey-release`, digitando a frase-senha no prompt nativo. Confirme o SHA-256 do certificado. Preserve a cópia anterior até verificar qualquer reposição.
4. Guarde a identidade Android Debug anterior separadamente durante a transição. Sua disponibilidade permite autorizar a linhagem da chave nova. A custódia da chave definitiva e de sua senha determina a capacidade de assinar atualizações futuras.

## Rotação verificada no laboratório

O SDK criou a linhagem oficial da chave Debug local para a chave definitiva. A linhagem validada está em `%LOCALAPPDATA%\NevKey\Signing\nevkey-release.lineage`. Seu SHA-256 é `d3193019f32ecc6393a8420b97153d72a915e3dfa1450bde9db68370e87f1839`. A linhagem autoriza a preservação dos dados, com as capacidades legadas de rollback, permissões de assinatura, UID compartilhado e autenticação desabilitadas.

| Caso | Resultado |
| --- | --- |
| APK com certificado novo e sem linhagem sobre a instalação Debug | O instalador Android recusou a substituição e preservou o banco e as preferências. |
| Primeiro APK rotacionado para API 33+ | O instalador recusou a nova declaração da permissão de compatibilidade `DYNAMIC_RECEIVER_NOT_EXPORTED_PERMISSION`. |
| APK de transição API 33+ com a linhagem e manifesto ajustado | O emulador Android 15 aceitou a atualização com o certificado definitivo. A variante usa a proteção nativa `RECEIVER_NOT_EXPORTED` do Android. |
| Atualização subsequente regular, com mínimo API 24 e assinatura exclusiva da chave definitiva | O mesmo emulador aceitou a atualização após a transição. O manifesto regular voltou a declarar a permissão necessária à compatibilidade com versões anteriores do Android. |

A transição e a atualização subsequente preservaram o UID, o registro da primeira instalação, o SQLite e as preferências, com hashes idênticos. O cofre reabriu com a senha mestra e com a digital já cadastrada no emulador, sem novo cadastro biométrico. O teste usa o armazenamento e o Android Keystore reais do emulador, com dados e digital simulados. O APK ativo da transição também manteve `FLAG_SECURE`. O auditor encontrou e corrigiu um erro no descarte de bytes da chave biométrica, com regressão reproduzida e confirmada. [AndroidX ContextCompat](https://android.googlesource.com/platform/frameworks/support/+/4d0b56080497b79e6ac3d1b3b87f1029edf9c3c7/core/core/src/main/java/androidx/core/content/ContextCompat.java) · [Validação](VALIDATION.md)

## Estratégia de atualização e recuperação

O Android verifica o pacote e a identidade de assinatura ao substituir uma instalação. Uma linhagem oficial permite à chave anterior autorizar a nova. Use `pwsh -NoProfile -File .\scripts\NevKey-ReleaseKey.ps1 -Action BuildTransition` para produzir `nevkey-transition-android13.apk`, com mínimo API 33, certificado novo como único signatário ativo e a linhagem validada. O script confirma a impressão da linhagem e verifica o certificado ativo do APK. A opção se aplica somente ao APK de transição. O build release normal mantém a identidade nova e serve a instalações limpas nas APIs que o app suporta e a instalações já migradas. Uma compilação com fallback para Android 24 a 32 necessariamente mantém o autor anterior nessas versões e fica fora da distribuição exclusivamente release. [Rotação no Android](https://source.android.com/docs/security/features/apksigning/v3-1) · [apksigner](https://developer.android.com/tools/apksigner)

Para a futura migração autorizada, confirme a API do aparelho, o pacote instalado, o certificado anterior e o código de versão. A transição `1.0.0+17` foi aplicada sobre o build 16 no Samsung Android 17, com o certificado anterior e a linhagem conferidos. O proprietário confirmou a atualização manualmente em 24/12/2026. Atualizações posteriores usam `Build` com um código superior e a chave definitiva. Guarde o backup criptografado existente e a senha do backup em separado. Antes de instalar, verifique o SHA-256 do APK, o certificado definitivo, a linhagem e a ausência de capacidade de rollback para o signatário antigo. Use a substituição in-place somente depois dessas verificações. Depois, confira o desbloqueio pela senha mestra, a biometria e os dados no próprio aparelho.

Se a linhagem não for aceita, mantenha a instalação original e trate a migração como uma recuperação de backup. Uma instalação paralela com identificador explicitamente escolhido permite validar a restauração sem remover a atual. Para conservar `br.com.nevkey` sem uma linhagem aceita, uma futura substituição limpa dependerá de autorização expressa após validar a cópia criptografada em uma instalação isolada. Na instalação de destino, defina a senha mestra, restaure o arquivo com a senha do backup, confira as contas e configure a biometria local. A biometria e as preferências locais são configuradas no destino numa reinstalação, pois a exportação cobre o conteúdo do cofre. [Backup e recuperação](BACKUP-RECOVERY.md)
