plugins {
    id("com.android.application")
    id("kotlin-android")
    id("dev.flutter.flutter-gradle-plugin")
    id("com.google.gms.google-services")
}

android {
    // FIX: Ensure namespace matches your actual package name
    namespace = "com.example.pitchbook"
    compileSdk = 35 // Updated to latest SDK for 2026 compatibility

    ndkVersion = flutter.ndkVersion

    compileOptions {
        // FIX: Gradle 8.11+ performs best with Java 17 or 21
        sourceCompatibility = JavaVersion.VERSION_17
        targetCompatibility = JavaVersion.VERSION_17
    }

    kotlinOptions {
        jvmTarget = JavaVersion.VERSION_17.toString()
    }

    defaultConfig {
        applicationId = "com.example.pitchbook"
        // Firebase requires at least 21, but flutter.minSdkVersion is usually 21+
        minSdk = flutter.minSdkVersion
        targetSdk = flutter.targetSdkVersion
        versionCode = flutter.versionCode
        versionName = flutter.versionName
    }

    buildTypes {
        release {
            // FIX: For your final year project, keep minify false
            // unless you have configured ProGuard/R8 rules.
            isMinifyEnabled = false
            signingConfig = signingConfigs.getByName("debug")
        }
    }
}

flutter {
    source = "../.."
}

dependencies {
    // ✅ Firebase BOM (Bill of Materials) - Stable for 2026
    implementation(platform("com.google.firebase:firebase-bom:34.11.0"))

    // ✅ Modern Firebase implementation (No -ktx needed in modern Kotlin)
    implementation("com.google.firebase:firebase-auth")
    implementation("com.google.firebase:firebase-firestore")
    implementation("com.google.firebase:firebase-analytics")

    // ✅ Core AndroidX
    implementation("androidx.core:core-ktx:1.13.0")
    implementation("androidx.appcompat:appcompat:1.7.0")
    implementation("com.google.android.material:material:1.12.0")
}