plugins {
    id("com.android.application")
    // The Flutter Gradle Plugin must be applied after the Android and Kotlin Gradle plugins.
    id("dev.flutter.flutter-gradle-plugin")
}

android {
    namespace = "com.example.ekrili"
    compileSdk = flutter.compileSdkVersion
    ndkVersion = flutter.ndkVersion

    compileOptions {
        sourceCompatibility = JavaVersion.VERSION_17
        targetCompatibility = JavaVersion.VERSION_17
    }

    defaultConfig {
        // TODO: Specify your own unique Application ID (https://developer.android.com/studio/build/application-id.html).
        applicationId = "tn.supcom.ekrili"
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

    // Clé de signature fixe du projet (dans le dépôt, mot de passe public) :
    // chaque nouvel APK s'installe par-dessus le précédent, et Firebase
    // reconnaît l'application (empreinte SHA-1 enregistrée dans la console).
    // Pour une publication sur le Play Store, utiliser une clé privée.
    signingConfigs {
        create("projet") {
            storeFile = file("ekrili-projet.jks")
            storePassword = "ekrili-supcom"
            keyAlias = "ekrili"
            keyPassword = "ekrili-supcom"
        }
    }

    buildTypes {
        debug {
            signingConfig = signingConfigs.getByName("projet")
        }
        release {
            signingConfig = signingConfigs.getByName("projet")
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
