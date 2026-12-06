plugins {
    id("com.android.application")
    id("dev.flutter.flutter-gradle-plugin")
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

    buildTypes.matching { it.name in setOf("debug", "profile") }.configureEach {
        applicationIdSuffix = validationSuffix
    }

    defaultConfig {
        applicationId = "br.com.nevkey"
        minSdk = flutter.minSdkVersion
        targetSdk = flutter.targetSdkVersion
        versionCode = flutter.versionCode
        versionName = flutter.versionName
    }
}

kotlin {
    compilerOptions {
        jvmTarget = org.jetbrains.kotlin.gradle.dsl.JvmTarget.JVM_17
    }
}

flutter {
    source = "../.."
}
