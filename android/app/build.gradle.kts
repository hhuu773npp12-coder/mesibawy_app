plugins {
    id("com.android.application")
    id("kotlin-android")
    // The Flutter Gradle Plugin must be applied after the Android and Kotlin Gradle plugins.
    id("dev.flutter.flutter-gradle-plugin")
    // ✅ إضافة Google Services
    id("com.google.gms.google-services")
}

android {
    namespace = "com.example.mesibawy"
    compileSdk = flutter.compileSdkVersion
    ndkVersion = flutter.ndkVersion

    compileOptions {
        sourceCompatibility = JavaVersion.VERSION_11
        targetCompatibility = JavaVersion.VERSION_11
    }

    kotlinOptions {
        jvmTarget = JavaVersion.VERSION_11.toString()
    }

    defaultConfig {
        // Application ID يجب أن يطابق الـ package_name الموجود داخل google-services.json
        applicationId = "com.example.mesibawy"
        minSdk = flutter.minSdkVersion
        targetSdk = flutter.targetSdkVersion
        versionCode = flutter.versionCode
        versionName = flutter.versionName
    }

    buildTypes {
        release {
            // مؤقتًا نستخدم debug key لتجربة التشغيل
            signingConfig = signingConfigs.getByName("debug")
        }
    }
}
dependencies {
        // ✅ هذا هو classpath المطلوب
        classpath "com.google.gms:google-services:4.4.2"
    }
flutter {
    source = "../.."
}
