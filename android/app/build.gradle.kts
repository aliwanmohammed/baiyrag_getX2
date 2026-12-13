plugins {
    id("com.android.application")
    // The Flutter Gradle Plugin must be applied after the Android and Kotlin Gradle plugins.
    id("dev.flutter.flutter-gradle-plugin")
}

import java.util.Properties
import java.io.FileInputStream

val signingPropertiesFile = rootProject.file("key.properties")
val signingProperties = Properties()
if (signingPropertiesFile.exists()) {
    FileInputStream(signingPropertiesFile).use { signingProperties.load(it) }
}

// Only a release build requires production signing. Never package secrets.
val releaseRequested = gradle.startParameter.taskNames.any {
    it.contains("release", ignoreCase = true)
}
if (releaseRequested) {
    val keys = listOf("storeFile", "storePassword", "keyAlias", "keyPassword")
    val missing = keys.filter { signingProperties.getProperty(it).isNullOrBlank() }
    if (!signingPropertiesFile.exists() || missing.isNotEmpty()) {
        throw GradleException("Release signing requires android/key.properties with storeFile, storePassword, keyAlias, keyPassword.")
    }
    val keystore = file(signingProperties.getProperty("storeFile"))
    if (!keystore.isFile) {
        throw GradleException("Release signing keystore file not found relative to android/app.")
    }
}

android {
    namespace = "kafo.hypermarket"
    compileSdk = flutter.compileSdkVersion
    ndkVersion = flutter.ndkVersion

    compileOptions {
        sourceCompatibility = JavaVersion.VERSION_17
        targetCompatibility = JavaVersion.VERSION_17
    }

    defaultConfig {
        // TODO: Specify your own unique Application ID (https://developer.android.com/studio/build/application-id.html).
        applicationId = "kafo.hypermarket"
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

    // Signing credentials are loaded locally; Debug never requires them.
    signingConfigs {
        create("release") {
            val storeFilePath = signingProperties.getProperty("storeFile")
            val storePasswordValue = signingProperties.getProperty("storePassword")
            val keyAliasValue = signingProperties.getProperty("keyAlias")
            val keyPasswordValue = signingProperties.getProperty("keyPassword")

            if (signingPropertiesFile.exists() &&
                !storeFilePath.isNullOrBlank() &&
                !storePasswordValue.isNullOrBlank() &&
                !keyAliasValue.isNullOrBlank() &&
                !keyPasswordValue.isNullOrBlank()) {
                storeFile = file(storeFilePath)
                storePassword = storePasswordValue
                keyAlias = keyAliasValue
                keyPassword = keyPasswordValue
            }
        }
    }

    buildTypes {
        release {
            signingConfig = signingConfigs.getByName("release")

            // R8 code shrinking/obfuscation + resource shrinking.
            // Rules live in proguard-rules.pro. ALWAYS smoke-test a release
            // build (login, checkout, scanner, map) after changing them.
            isMinifyEnabled = true
            isShrinkResources = true
            proguardFiles(
                getDefaultProguardFile("proguard-android-optimize.txt"),
                "proguard-rules.pro",
            )

            // Ship native debug symbols inside the AAB so Play Console can
            // symbolicate native crashes.
            ndk {
                debugSymbolLevel = "SYMBOL_TABLE"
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
