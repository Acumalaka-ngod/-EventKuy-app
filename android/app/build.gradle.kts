import java.util.Properties

plugins {
    id("com.android.application")
    // The Flutter Gradle Plugin must be applied after the Android and Kotlin Gradle plugins.
    id("dev.flutter.flutter-gradle-plugin")
}

// Terapkan plugin google-services hanya bila google-services.json tersedia.
// File ini di-gitignore, sehingga build di mesin tanpa konfigurasi Firebase
// tetap bisa berjalan (Firebase akan dilewati saat runtime).
if (file("google-services.json").exists()) {
    apply(plugin = "com.google.gms.google-services")
    // Plugin Crashlytics mengunggah mapping file dan simbol native saat build
    // release. Hanya diterapkan bila konfigurasi Firebase tersedia.
    apply(plugin = "com.google.firebase.crashlytics")
}

// Kunci upload rilis. File ini di-gitignore, jadi build tanpa kunci tetap
// memakai signing debug untuk keperluan lokal.
val keystorePropertiesFile = rootProject.file("key.properties")
val keystoreProperties = Properties()
if (keystorePropertiesFile.exists()) {
    keystoreProperties.load(keystorePropertiesFile.inputStream())
}

// Apakah invokasi Gradle ini benar-benar membangun varian release.
// Dipakai agar build debug tetap jalan di mesin tanpa keystore.
val releaseRequested = gradle.startParameter.taskNames.any {
    it.contains("release", ignoreCase = true)
}

android {
    namespace = "com.eventkuy.app"
    // flutter_local_notifications 23.x mensyaratkan compileSdk minimal 37.
    compileSdk = 37
    ndkVersion = flutter.ndkVersion

    compileOptions {
        // Core library desugaring wajib untuk flutter_local_notifications.
        isCoreLibraryDesugaringEnabled = true
        sourceCompatibility = JavaVersion.VERSION_17
        targetCompatibility = JavaVersion.VERSION_17
    }

    defaultConfig {
        multiDexEnabled = true
        // TODO: Specify your own unique Application ID (https://developer.android.com/studio/build/application-id.html).
        applicationId = "com.eventkuy.app"
        // You can update the following values to match your application needs.
        // For more information, see: https://flutter.dev/to/review-gradle-config.
        minSdk = flutter.minSdkVersion
        targetSdk = flutter.targetSdkVersion
        // Uses the version code from pubspec.yaml. When using split APKs, 1000 * ABI_VERSION
        // is added automatically by Flutter. (https://developer.android.com/studio/build/configure-apk-splits#configure-APK-versions)
        // You can force using the value of versionCode by specifying the `-P force-version-code-ignoring-abi=true`
        // flag during build.
        versionCode = flutter.versionCode
        versionName = flutter.versionName
    }

    signingConfigs {
        create("release") {
            if (keystorePropertiesFile.exists()) {
                keyAlias = keystoreProperties.getProperty("keyAlias")
                keyPassword = keystoreProperties.getProperty("keyPassword")
                storeFile = file(keystoreProperties.getProperty("storeFile"))
                storePassword = keystoreProperties.getProperty("storePassword")
            }
        }
    }

    buildTypes {
        debug {
            // Workaround: NDK llvm-strip gagal jika path project ada spasi
            // ("Pemrograman mobile Lanjut"). Matikan strip simbol debug saja.
            // Tidak berpengaruh ke release / Play Store.
            ndk {
                debugSymbolLevel = "NONE"
            }
        }
        release {
            // Fail-closed: rilis tidak boleh diam-diam memakai kunci debug.
            // Untuk build lokal tanpa keystore, lewati secara eksplisit dengan
            // -PallowDebugSigning=true. Jangan dipakai untuk unggah Play Store.
            if (releaseRequested &&
                !keystorePropertiesFile.exists() &&
                !project.hasProperty("allowDebugSigning")
            ) {
                throw GradleException(
                    "android/key.properties tidak ditemukan. Build release dibatalkan. " +
                        "Gunakan -PallowDebugSigning=true hanya untuk build lokal."
                )
            }
            signingConfig = if (keystorePropertiesFile.exists()) {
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
