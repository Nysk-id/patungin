import java.util.Properties

plugins {
    id("com.android.application")
    // The Flutter Gradle Plugin must be applied after the Android and Kotlin Gradle plugins.
    id("dev.flutter.flutter-gradle-plugin")
}

// Data penandatanganan rilis dibaca dari android/key.properties.
// Berkas itu dibuat oleh scripts/buat_keystore.ps1 dan tidak boleh masuk git.
val keyPropertiesFile = rootProject.file("key.properties")
val keyProperties = Properties()
if (keyPropertiesFile.exists()) {
    keyPropertiesFile.inputStream().use { keyProperties.load(it) }
}

// Build rilis harus gagal jelas bila kunci rilis tidak ada,
// supaya tidak diam-diam memakai kunci debug.
gradle.taskGraph.whenReady {
    val buildRilis = hasTask(":app:assembleRelease") || hasTask(":app:bundleRelease")
    if (buildRilis && !keyPropertiesFile.exists()) {
        throw GradleException(
            "android/key.properties tidak ditemukan. " +
                "Jalankan scripts/buat_keystore.ps1 terlebih dahulu."
        )
    }
}

android {
    namespace = "com.izzataflah.patungin"
    compileSdk = flutter.compileSdkVersion
    ndkVersion = flutter.ndkVersion

    compileOptions {
        sourceCompatibility = JavaVersion.VERSION_17
        targetCompatibility = JavaVersion.VERSION_17
    }

    defaultConfig {
        applicationId = "com.izzataflah.patungin"
        minSdk = flutter.minSdkVersion
        targetSdk = flutter.targetSdkVersion
        versionCode = flutter.versionCode
        versionName = flutter.versionName
    }

    signingConfigs {
        create("release") {
            if (keyPropertiesFile.exists()) {
                keyAlias = keyProperties["keyAlias"] as String
                keyPassword = keyProperties["keyPassword"] as String
                storeFile = file(keyProperties["storeFile"] as String)
                storePassword = keyProperties["storePassword"] as String
            }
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
        jvmTarget = org.jetbrains.kotlin.gradle.dsl.JvmTarget.JVM_17
    }
}

flutter {
    source = "../.."
}
