import java.util.Properties
import java.io.FileInputStream

plugins {
    id("com.android.application")
    id("dev.flutter.flutter-gradle-plugin")
}

// ==================================================
// CHARGEMENT DES INFORMATIONS DE SIGNATURE
// ==================================================

val keystoreProperties = Properties()

val keystorePropertiesFile = rootProject.file("key.properties")

if (keystorePropertiesFile.exists()) {
    FileInputStream(keystorePropertiesFile).use {
        keystoreProperties.load(it)
    }
}

android {

    namespace = "com.example.flutter_application_2"

    compileSdk = flutter.compileSdkVersion
    ndkVersion = flutter.ndkVersion

    // Configuration Java
    compileOptions {
        sourceCompatibility = JavaVersion.VERSION_17
        targetCompatibility = JavaVersion.VERSION_17
    }

    // Configuration de l'application
    defaultConfig {

        applicationId = "com.example.flutter_application_2"

        minSdk = flutter.minSdkVersion
        targetSdk = flutter.targetSdkVersion

        versionCode = flutter.versionCode
        versionName = flutter.versionName
    }

    // ==================================================
    // CONFIGURATION DE LA SIGNATURE RELEASE
    // ==================================================

    signingConfigs {

        create("release") {

            keyAlias = keystoreProperties["keyAlias"] as String?

            keyPassword = keystoreProperties["keyPassword"] as String?

            storeFile = keystoreProperties["storeFile"]?.let {
                file(it)
            }

            storePassword = keystoreProperties["storePassword"] as String?
        }
    }

    // ==================================================
    // CONFIGURATION DE LA COMPILATION
    // ==================================================

    buildTypes {

        release {

            // Utiliser notre propre clé de signature
            signingConfig = signingConfigs.getByName("release")
        }
    }
}

// Configuration Kotlin
kotlin {
    compilerOptions {
        jvmTarget = org.jetbrains.kotlin.gradle.dsl.JvmTarget.JVM_17
    }
}

// Configuration Flutter
flutter {
    source = "../.."
}