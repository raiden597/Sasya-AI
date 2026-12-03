import java.util.Properties

plugins {
    id("com.android.application")
    // The Flutter Gradle Plugin must be applied after the Android and Kotlin Gradle plugins.
    id("dev.flutter.flutter-gradle-plugin")
}

val keyPropertiesFile = rootProject.file("key.properties")
val keyProperties = Properties()
if (keyPropertiesFile.exists()) {
    keyProperties.load(keyPropertiesFile.inputStream())
}

android {
    namespace = "com.raiden597.cropdoctor"
    compileSdk = flutter.compileSdkVersion
    ndkVersion = flutter.ndkVersion

    compileOptions {
        isCoreLibraryDesugaringEnabled = true
        sourceCompatibility = JavaVersion.VERSION_17
        targetCompatibility = JavaVersion.VERSION_17
    }

    defaultConfig {
        applicationId = "com.raiden597.cropdoctor"
        minSdk = flutter.minSdkVersion
        targetSdk = flutter.targetSdkVersion
        versionCode = flutter.versionCode
        versionName = flutter.versionName
    }

    // key.properties only exists on the release machine; fall back to debug
    // signing elsewhere so debug builds and CI don't fail on the missing file.
    if (keyPropertiesFile.exists()) {
        signingConfigs {
            create("release") {
                keyAlias = keyProperties["keyAlias"] as String
                keyPassword = keyProperties["keyPassword"] as String
                storeFile = file(keyProperties["storeFile"] as String)
                storePassword = keyProperties["storePassword"] as String
            }
        }
    }

    buildTypes {
        release {
            // Debug-signed release builds are only allowed when explicitly
            // requested (ALLOW_DEBUG_SIGNING=true), e.g. for contributors
            // without the keystore. Otherwise a missing key.properties would
            // silently produce an APK that can't update existing installs.
            if (keyPropertiesFile.exists()) {
                signingConfig = signingConfigs.getByName("release")
            } else if (System.getenv("ALLOW_DEBUG_SIGNING") == "true") {
                signingConfig = signingConfigs.getByName("debug")
            }
        }
    }
}

// Fail fast with a clear message instead of producing an unsigned build.
gradle.taskGraph.whenReady {
    val releasePackaging = allTasks.any {
        it.project == project &&
            (it.name == "assembleRelease" || it.name == "bundleRelease")
    }
    if (releasePackaging && !keyPropertiesFile.exists() &&
        System.getenv("ALLOW_DEBUG_SIGNING") != "true"
    ) {
        throw GradleException(
            "android/key.properties not found, so the release build can't be " +
                "signed. Add it (see README), or set ALLOW_DEBUG_SIGNING=true " +
                "to build a debug-signed release for local testing only."
        )
    }
}

kotlin {
    compilerOptions {
        jvmTarget = org.jetbrains.kotlin.gradle.dsl.JvmTarget.JVM_17
    }
}

dependencies {
    coreLibraryDesugaring("com.android.tools:desugar_jdk_libs:2.1.4")
}

flutter {
    source = "../.."
}
