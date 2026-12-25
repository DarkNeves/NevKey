import java.security.KeyStore
import java.security.MessageDigest
import java.security.cert.X509Certificate
import java.security.interfaces.RSAPublicKey

plugins {
    id("com.android.application")
    id("dev.flutter.flutter-gradle-plugin")
}

val releaseStore = providers.environmentVariable("NEVKEY_RELEASE_KEYSTORE")
    .map { file(it).canonicalFile }
    .orElse(providers.environmentVariable("LOCALAPPDATA").map {
        file("$it/NevKey/Signing/nevkey-release.p12").canonicalFile
    })
val releasePassword = providers.environmentVariable("NEVKEY_RELEASE_STORE_PASSWORD")
val arm64Release = providers.environmentVariable("NEVKEY_RELEASE_ARM64").orNull == "1"
val transitionOnApi33 = providers.environmentVariable("NEVKEY_TRANSITION_API33").orNull == "1"
val releaseKeyAlias = "nevkey-release"
val releaseFingerprint = rootProject.layout.projectDirectory.file("nevkey-release-cert.sha256")
val repositoryPath = rootProject.projectDir.parentFile.canonicalFile.toPath()
val verifyReleaseIdentity = tasks.register("verifyNevKeyReleaseIdentity") {
    notCompatibleWithConfigurationCache("Credentials are supplied for this process only.")
    doLast {
        val store = releaseStore.orNull
        check(store != null && store.isFile && !store.toPath().startsWith(repositoryPath)) {
            "Use the dedicated NevKey release keystore outside the repository."
        }

        val expected = releaseFingerprint.asFile.takeIf { it.isFile }
            ?.readText()?.trim()?.lowercase()
        check(expected != null && expected.matches(Regex("[0-9a-f]{64}"))) {
            "Register the public SHA-256 fingerprint of the NevKey release certificate."
        }

        val password = releasePassword.orNull?.toCharArray()
        check(password != null && password.size >= 24) {
            "Supply the NevKey release passphrase in the local signing prompt."
        }
        val keystore = KeyStore.getInstance("PKCS12")
        try {
            store.inputStream().use { keystore.load(it, password) }
        } catch (_: Exception) {
            throw GradleException("Unable to unlock the NevKey release keystore.")
        } finally {
            password.fill('\u0000')
        }

        val certificate = keystore.getCertificate(releaseKeyAlias) as? X509Certificate
        val rsa = certificate?.publicKey as? RSAPublicKey
        check(
            certificate != null && keystore.isKeyEntry(releaseKeyAlias) &&
                rsa != null && rsa.modulus.bitLength() >= 3072
        ) { "The NevKey release entry must contain a dedicated RSA key of at least 3072 bits." }
        val sha256 = MessageDigest.getInstance("SHA-256").digest(certificate.encoded)
            .joinToString("") { "%02x".format(it.toInt() and 0xff) }
        check(sha256 == expected) { "The signing certificate differs from the pinned NevKey release certificate." }
        certificate.checkValidity()
    }
}

android {
    namespace = "br.com.nevkey"
    compileSdk = flutter.compileSdkVersion
    val validationSuffix = providers.environmentVariable("NEVKEY_VALIDATION_SUFFIX").orNull
    require(validationSuffix == null || validationSuffix in setOf(".validation", ".restore"))
    ndkVersion = flutter.ndkVersion

    compileOptions {
        sourceCompatibility = JavaVersion.VERSION_17
        targetCompatibility = JavaVersion.VERSION_17
    }

    signingConfigs.create("nevkeyRelease") {
        storeType = "PKCS12"
        storeFile = releaseStore.orNull
        storePassword = releasePassword.orNull
        keyAlias = releaseKeyAlias
        keyPassword = releasePassword.orNull
    }

    buildTypes.getByName("release") {
        signingConfig = signingConfigs.getByName("nevkeyRelease")
    }

    buildTypes.matching { it.name in setOf("debug", "profile") }.configureEach {
        applicationIdSuffix = validationSuffix
    }

    if (transitionOnApi33) {
        val transitionManifest = file("src/transition33/AndroidManifest.xml")
        sourceSets.getByName("release").manifest.srcFile(transitionManifest)
        sourceSets.getByName("profile").manifest.srcFile(transitionManifest)
    }

    defaultConfig {
        applicationId = "br.com.nevkey"
        minSdk = if (transitionOnApi33) maxOf(33, flutter.minSdkVersion) else flutter.minSdkVersion
        targetSdk = flutter.targetSdkVersion
        versionCode = flutter.versionCode
        versionName = flutter.versionName
    }
}

androidComponents.finalizeDsl {
    check(!transitionOnApi33 || (it.defaultConfig.minSdk ?: 0) >= 33) {
        "The migration manifest requires Android API 33 or higher."
    }
    check(it.buildTypes.getByName("release").signingConfig?.name == "nevkeyRelease") {
        "Release builds must use the dedicated NevKey signing configuration."
    }
}

androidComponents.onVariants(androidComponents.selector().withBuildType("release")) {
    if (arm64Release || transitionOnApi33) {
        it.packaging.jniLibs.excludes.addAll("lib/armeabi-v7a/**", "lib/x86/**", "lib/x86_64/**")
    }
}

tasks.matching {
    it.name in setOf("preReleaseBuild", "validateSigningRelease", "packageRelease", "signReleaseBundle")
}.configureEach {
    dependsOn(verifyReleaseIdentity)
}

kotlin {
    compilerOptions {
        jvmTarget = org.jetbrains.kotlin.gradle.dsl.JvmTarget.JVM_17
    }
}

flutter {
    source = "../.."
}
