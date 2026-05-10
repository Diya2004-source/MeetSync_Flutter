pluginManagement {
    val flutterSdkPath = run {
        val properties = java.util.Properties()
        file("local.properties").inputStream().use { properties.load(it) }

        val sdkPath = properties.getProperty("flutter.sdk")
        require(sdkPath != null) { "flutter.sdk not set in local.properties" }

        sdkPath
    }

    includeBuild("$flutterSdkPath/packages/flutter_tools/gradle")

    repositories {
        google()
        mavenCentral()
        gradlePluginPortal()
    }
}

plugins {
    // Flutter plugin loader (DO NOT CHANGE)
    id("dev.flutter.flutter-plugin-loader") version "1.0.0"

    // Android Gradle Plugin (latest stable for Flutter 2026)
    id("com.android.application") version "8.6.0" apply false
    id("com.android.library") version "8.6.0" apply false

    // Kotlin (must be 2.1.0+ for AGP 8.6)
    id("org.jetbrains.kotlin.android") version "2.1.0" apply false

    // Google Services (Firebase)
    id("com.google.gms.google-services") version "4.4.4" apply false
}

include(":app")