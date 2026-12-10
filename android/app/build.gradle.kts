import java.io.FileInputStream
import java.util.Properties

plugins {
    id("com.android.application")
    // The Flutter Gradle Plugin must be applied after the Android and Kotlin Gradle plugins.
    id("dev.flutter.flutter-gradle-plugin")
}

// Data kunci tanda tangan rilis dibaca dari android/key.properties.
// File itu TIDAK ikut ke GitHub (lihat android/.gitignore). Cara membuatnya
// ada di docs/RILIS.md.
val keystoreProperties = Properties()
val keystorePropertiesFile = rootProject.file("key.properties")
val adaKunciRilis = keystorePropertiesFile.exists()
if (adaKunciRilis) {
    keystoreProperties.load(FileInputStream(keystorePropertiesFile))
}

android {
    namespace = "com.catatuang.catat_uang"
    // compileSdk = versi SDK untuk menyusun kode. Plugin notifikasi butuh 37.
    // (Aman: tidak mengubah HP mana yang didukung.)
    compileSdk = 37
    ndkVersion = flutter.ndkVersion

    compileOptions {
        sourceCompatibility = JavaVersion.VERSION_17
        targetCompatibility = JavaVersion.VERSION_17
        // Dibutuhkan plugin notifikasi agar jalan di Android versi lama.
        isCoreLibraryDesugaringEnabled = true
    }

    defaultConfig {
        // ID unik aplikasi di Play Store. TIDAK BISA diganti setelah rilis pertama.
        applicationId = "com.catatuang.catat_uang"
        // You can update the following values to match your application needs.
        // For more information, see: https://flutter.dev/to/review-gradle-config.
        minSdk = flutter.minSdkVersion
        // targetSdk 36 (Android 16): syarat Play Store sejak 31 Agustus 2026.
        targetSdk = 36
        // Uses the version code from pubspec.yaml. When using split APKs, 1000 * ABI_VERSION
        // is added automatically by Flutter. (https://developer.android.com/studio/build/configure-apk-splits#configure-APK-versions)
        // You can force using the value of versionCode by specifying the `-P force-version-code-ignoring-abi=true`
        // flag during build.
        versionCode = flutter.versionCode
        versionName = flutter.versionName
    }

    signingConfigs {
        if (adaKunciRilis) {
            create("release") {
                keyAlias = keystoreProperties["keyAlias"] as String
                keyPassword = keystoreProperties["keyPassword"] as String
                storeFile = file(keystoreProperties["storeFile"] as String)
                storePassword = keystoreProperties["storePassword"] as String
            }
        }
    }

    buildTypes {
        release {
            // Pakai kunci rilis kalau key.properties ada. Kalau belum ada,
            // pakai kunci debug supaya `flutter run --release` tetap bisa,
            // tapi hasilnya TIDAK bisa diunggah ke Play Store.
            signingConfig = if (adaKunciRilis) {
                signingConfigs.getByName("release")
            } else {
                signingConfigs.getByName("debug")
            }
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

dependencies {
    coreLibraryDesugaring("com.android.tools:desugar_jdk_libs:2.1.4")
}
