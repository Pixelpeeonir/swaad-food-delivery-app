import java.util.Properties
import java.io.FileInputStream

plugins {
    id("com.android.application")
    // START: FlutterFire Configuration
    id("com.google.gms.google-services")
    // END: FlutterFire Configuration
    id("kotlin-android")
    // The Flutter Gradle Plugin must be applied after the Android and Kotlin Gradle plugins.
    id("dev.flutter.flutter-gradle-plugin")
}
val keystoreProperties = Properties()
val keystorePropertiesFile = rootProject.file("key.properties")
Select-String -Path android\app\build.gradle.kts -Pattern "KEYPROPS|swaad@123"
if (keystorePropertiesFile.exists()) {
    keystorePropertiesFile.inputStream().use { keystoreProperties.load(it) }
}
println("KEYPROPS keys=" + keystoreProperties.stringPropertyNames())

android {
    namespace = "com.example.swaad_app"
    compileSdk = flutter.compileSdkVersion
    ndkVersion = flutter.ndkVersion

    compileOptions {
        sourceCompatibility = JavaVersion.VERSION_17
        targetCompatibility = JavaVersion.VERSION_17
    }

    defaultConfig {
        applicationId = "com.example.swaad_app"
        minSdk = flutter.minSdkVersion
        targetSdk = flutter.targetSdkVersion
        versionCode = flutter.versionCode
        versionName = flutter.versionName
    }

        signingConfigs {
        create("release") {
            val sAlias = keystoreProperties.getProperty("keyAlias") ?: ""
            val sKeyPass = keystoreProperties.getProperty("keyPassword") ?: ""
            val sStorePass = keystoreProperties.getProperty("storePassword") ?: ""
            val sStoreFile = keystoreProperties.getProperty("storeFile") ?: "../upload-keystore.jks"

            keyAlias = sAlias
            keyPassword = sKeyPass
            storePassword = sStorePass
            storeFile = file(sStoreFile)
        }
    }

    buildTypes {
        release {
            signingConfig = signingConfigs.getByName("release")
        }
    }
}

kotlin {
    compilerOptions {
        jvmTarget.set(org.jetbrains.kotlin.gradle.dsl.JvmTarget.JVM_17)
    }
}

flutter {
    source = "../.."
}