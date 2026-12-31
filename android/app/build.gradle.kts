import java.util.Properties

plugins {
    id("com.android.application")
    // The Flutter Gradle Plugin must be applied after the Android and Kotlin Gradle plugins.
    id("dev.flutter.flutter-gradle-plugin")
    // The home screen widget is written with Glance, which uses Compose.
    id("org.jetbrains.kotlin.plugin.compose")
}

// The upload key for Google Play. Never commit this file or the key; see README.md.
val uploadKeyFile = rootProject.file("key.properties")
val hasUploadKey = uploadKeyFile.exists()

android {
    namespace = "com.iGurgi.angel_messages"
    // flutter_local_notifications needs 37, which is above Flutter's default.
    compileSdk = 37
    ndkVersion = flutter.ndkVersion

    compileOptions {
        // Needed by flutter_local_notifications to schedule on older Android versions.
        isCoreLibraryDesugaringEnabled = true
        sourceCompatibility = JavaVersion.VERSION_17
        targetCompatibility = JavaVersion.VERSION_17
    }

    buildFeatures {
        compose = true
    }

    defaultConfig {
        // TODO: Specify your own unique Application ID (https://developer.android.com/studio/build/application-id.html).
        applicationId = "com.iGurgi.angel_messages"
        // You can update the following values to match your application needs.
        // For more information, see: https://flutter.dev/to/review-gradle-config.
        minSdk = flutter.minSdkVersion
        targetSdk = flutter.targetSdkVersion
        versionCode = flutter.versionCode
        versionName = flutter.versionName
    }

    signingConfigs {
        if (hasUploadKey) {
            val uploadKey = Properties().apply { uploadKeyFile.inputStream().use { load(it) } }
            create("upload") {
                storeFile = rootProject.file(uploadKey.getValue("storeFile"))
                storePassword = uploadKey.getValue("storePassword") as String
                keyAlias = uploadKey.getValue("keyAlias") as String
                keyPassword = uploadKey.getValue("keyPassword") as String
            }
        }
    }

    buildTypes {
        release {
            // Without the upload key, `flutter run --release` still works with the debug key.
            signingConfig = signingConfigs.getByName(if (hasUploadKey) "upload" else "debug")
        }
    }
}

// Google Play rejects bundles signed with the debug key, so stop before building one.
if (!hasUploadKey) {
    gradle.taskGraph.whenReady {
        if (hasTask("${project.path}:bundleRelease")) {
            throw GradleException(
                "android/key.properties is missing, so this bundle can't be signed for " +
                    "Google Play. See \"Android builds: Google Play\" in README.md.",
            )
        }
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
