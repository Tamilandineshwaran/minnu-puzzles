import java.util.Properties

plugins {
    id("com.android.application")
    // The Flutter Gradle Plugin must be applied after the Android and Kotlin Gradle plugins.
    id("dev.flutter.flutter-gradle-plugin")
}

android {
    namespace = "com.dineshwaran.minnupuzzles"
    compileSdk = flutter.compileSdkVersion
    ndkVersion = flutter.ndkVersion

    compileOptions {
        sourceCompatibility = JavaVersion.VERSION_17
        targetCompatibility = JavaVersion.VERSION_17
    }

    defaultConfig {
        // Play never lets this change after the first upload. Same pattern as
        // Tamil Alphabets with Kutti (com.dineshwaran.poonthottam).
        applicationId = "com.dineshwaran.minnupuzzles"
        // You can update the following values to match your application needs.
        // For more information, see: https://flutter.dev/to/review-gradle-config.
        minSdk = maxOf(flutter.minSdkVersion, 24) // the ads SDK needs Android 7 or newer
        targetSdk = flutter.targetSdkVersion
        // Uses the version code from pubspec.yaml. When using split APKs, 1000 * ABI_VERSION
        // is added automatically by Flutter. (https://developer.android.com/studio/build/configure-apk-splits#configure-APK-versions)
        // You can force using the value of versionCode by specifying the `-P force-version-code-ignoring-abi=true`
        // flag during build.
        versionCode = flutter.versionCode
        versionName = flutter.versionName
        // AdMob app ID: from -PadmobAppId or the ADMOB_APP_ID environment variable.
        // Falls back to Google's test app ID, so the app always starts.
        manifestPlaceholders["admobAppId"] =
            (project.findProperty("admobAppId") as String?)?.takeIf { it.isNotBlank() }
                ?: System.getenv("ADMOB_APP_ID")?.takeIf { it.isNotBlank() }
                ?: "ca-app-pub-3940256099942544~3347511713"
    }

    // Release signing reads android/key.properties, which stays out of git.
    // tool/build_release_mac.sh writes it while it builds and deletes it after.
    val keyProps = Properties().apply {
        val f = rootProject.file("key.properties")
        if (f.exists()) f.inputStream().use { load(it) }
    }
    signingConfigs {
        if (keyProps.getProperty("storeFile") != null) {
            create("release") {
                storeFile = file(keyProps.getProperty("storeFile"))
                storePassword = keyProps.getProperty("storePassword")
                keyAlias = keyProps.getProperty("keyAlias")
                keyPassword = keyProps.getProperty("keyPassword")
            }
        }
    }

    buildTypes {
        release {
            // Your upload key when key.properties is there; otherwise the debug key,
            // so `flutter run --release` still works (Play rejects debug-signed bundles).
            signingConfig = signingConfigs.findByName("release") ?: signingConfigs.getByName("debug")
            // Shrinks the app. proguard-rules.pro keeps the classes the ads SDK
            // loads by name at launch; without them release builds close at once.
            isMinifyEnabled = true
            isShrinkResources = true
            proguardFiles(getDefaultProguardFile("proguard-android-optimize.txt"), "proguard-rules.pro")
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
