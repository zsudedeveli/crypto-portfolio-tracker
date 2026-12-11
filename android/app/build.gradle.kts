import java.io.FileInputStream
import java.util.Properties

plugins {
    id("com.android.application")
    // The Flutter Gradle Plugin must be applied after the Android and Kotlin Gradle plugins.
    id("dev.flutter.flutter-gradle-plugin")
}

// Yayın imzası için android/key.properties dosyası (repoya girmez,
// .gitignore'da). Nasıl hazırlanacağı docs/YAYIN.md'de. Dosya yoksa
// release sürümü debug anahtarıyla imzalanır (yalnızca denemek için).
val anahtarDosyasi = rootProject.file("key.properties")
val anahtarAyarlari = Properties().apply {
    if (anahtarDosyasi.exists()) load(FileInputStream(anahtarDosyasi))
}

android {
    namespace = "com.asap.asap"
    compileSdk = flutter.compileSdkVersion
    ndkVersion = flutter.ndkVersion

    compileOptions {
        sourceCompatibility = JavaVersion.VERSION_17
        targetCompatibility = JavaVersion.VERSION_17
    }

    defaultConfig {
        // Uygulama kimliği. Değiştirirsen Firebase konsolunda yeni bir
        // Android uygulaması kaydetmen ve flutterfire configure çalıştırman
        // gerekir (docs/YAYIN.md).
        applicationId = "com.asap.asap"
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
            keyAlias = anahtarAyarlari["keyAlias"] as String?
            keyPassword = anahtarAyarlari["keyPassword"] as String?
            storeFile = (anahtarAyarlari["storeFile"] as String?)?.let { file(it) }
            storePassword = anahtarAyarlari["storePassword"] as String?
        }
    }

    buildTypes {
        release {
            signingConfig = if (anahtarDosyasi.exists()) {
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
