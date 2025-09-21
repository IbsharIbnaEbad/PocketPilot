plugins {
    id("com.android.application")
    id("kotlin-android")
    // Flutter plugin must be last
    id("dev.flutter.flutter-gradle-plugin")
}

android {
    namespace = "com.example.pocketpilot"
    compileSdk = flutter.compileSdkVersion
    ndkVersion = flutter.ndkVersion

    defaultConfig {
        applicationId = "com.example.pocketpilot"
        minSdk = flutter.minSdkVersion
        targetSdk = 33
        versionCode = flutter.versionCode
        versionName = flutter.versionName
    }

    compileOptions {
        sourceCompatibility = JavaVersion.VERSION_11
        targetCompatibility = JavaVersion.VERSION_11
        isCoreLibraryDesugaringEnabled = true
    }

    kotlinOptions {
        jvmTarget = JavaVersion.VERSION_11.toString()
    }

    buildTypes {
        getByName("release") {
            // Use debug signing config temporarily; replace with release config in production
            signingConfig = signingConfigs.getByName("debug")
        }
    }
}

flutter {
    source = "../.."
}

dependencies {
    // Required for desugaring Java 8+ features like java.time.*
    coreLibraryDesugaring("com.android.tools:desugar_jdk_libs:2.1.4") // ✅ Updated version

    // Required for flutter_local_notifications
    implementation("androidx.core:core:1.12.0")

    // Optional (if using workmanager or scheduled notifications)
    implementation("androidx.work:work-runtime:2.9.0")
}
