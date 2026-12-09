pluginManagement {
    val flutterSdkPath =
        run {
            val properties = java.util.Properties()
            val localPropsFile = file("local.properties")
            if (localPropsFile.exists()) {
                localPropsFile.inputStream().use { properties.load(it) }
            }
            val sdkPath = properties.getProperty("flutter.sdk")
            if (sdkPath != null && java.io.File(sdkPath).exists()) {
                sdkPath
            } else {
                val candidates = listOf(
                    "/root/.phoneide/flutter/stable",
                    "/opt/flutter"
                )
                candidates.firstOrNull { java.io.File(it).exists() }
                    ?: throw GradleException("Flutter SDK not found. Set flutter.sdk in local.properties")
            }
        }

    includeBuild("$flutterSdkPath/packages/flutter_tools/gradle")

    repositories {
        google()
        mavenCentral()
        gradlePluginPortal()
    }
}

plugins {
    id("dev.flutter.flutter-plugin-loader") version "1.0.0"
    // Built-in Kotlin is off for this module (android.builtInKotlin=false in
    // gradle.properties — see FlutterProjectCreator), so applying this plugin
    // does not hit "plugin is no longer required for Kotlin support since AGP
    // 9.0" (https://kotl.in/gradle/agp-built-in-kotlin). It is applied on
    // purpose: every current AGP 9 release's built-in Kotlin is pinned below
    // Flutter's minimum supported KGP version — see the class doc.
    id("org.jetbrains.kotlin.android") version "2.4.10" apply false
    id("com.android.application") version "9.3.2" apply false
}

include(":app")
