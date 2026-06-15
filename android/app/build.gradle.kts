import java.util.Properties

plugins {
    id("com.android.application")
    // Kotlin plugin needed for plugins that haven't migrated to Built-in Kotlin yet
    id("org.jetbrains.kotlin.android")
    // START: FlutterFire Configuration
    id("com.google.gms.google-services")
    // END: FlutterFire Configuration
    // The Flutter Gradle Plugin must be applied after the Android Gradle plugin.
    id("dev.flutter.flutter-gradle-plugin")
}

flutter {
    source = "../.."
}

dependencies {
    implementation("androidx.security:security-crypto:1.1.0-alpha06")
    implementation(platform("com.google.firebase:firebase-bom:33.12.0"))
    implementation("com.google.firebase:firebase-analytics")
    implementation("com.google.firebase:firebase-auth")
    implementation("com.github.50ButtonsEach:flic2lib-android:1.+")
    implementation("androidx.core:core-ktx:1.9.0")
    implementation("androidx.lifecycle:lifecycle-runtime-ktx:2.4.1")
    implementation("androidx.activity:activity-ktx:1.6.1")
    coreLibraryDesugaring("com.android.tools:desugar_jdk_libs:2.1.5")
}

val localProperties = Properties().apply {
    load(rootProject.file("local.properties").inputStream())
}

val minSdkVersion = localProperties.getProperty("flutter.minSdkVersion")?.toInt() ?: 24

val noonlightSecret = localProperties.getProperty("NOONLIGHT_SECRET") ?: ""
val analyticsToken = localProperties.getProperty("ANALYTICS_TOKEN") ?: ""
val googleMapsApiKey = localProperties.getProperty("GOOGLE_MAPS_API_KEY") ?: ""
val googleCivicApiKeyAndroid = localProperties.getProperty("GOOGLE_CIVIC_API_KEY_ANDROID") ?: ""
val davoiceApiKey = localProperties.getProperty("DAVOICE_API_KEY") ?: ""

/* 
tasks.register("printSecrets") {
    doLast {
        println("== Loaded secrets from local.properties ==")
        println("NOONLIGHT_SECRET: $noonlightSecret")
        println("ANALYTICS_TOKEN: $analyticsToken")
        println("GOOGLE_MAPS_API_KEY: $googleMapsApiKey")
        println("GOOGLE_CIVIC_API_KEY_ANDROID: $googleCivicApiKeyAndroid")
        println("DAVOICE_API_KEY: $davoiceApiKey")
    }
}
*/

tasks.withType<JavaCompile>().configureEach {
    options.compilerArgs.add("-Xlint:deprecation")
}

android {
    namespace = "app.safeword.mobile"
    compileSdk = flutter.compileSdkVersion
    // Use NDK r28 as required by integration_test and speech_to_text plugins
    ndkVersion = "28.2.13676358"

    compileOptions {
        sourceCompatibility = JavaVersion.VERSION_17
        targetCompatibility = JavaVersion.VERSION_17
        isCoreLibraryDesugaringEnabled = true
    }

    kotlinOptions {
        jvmTarget = "17"
    }

    buildFeatures {
        buildConfig = true
    }

    defaultConfig {
        // TODO: Specify your own unique Application ID (https://developer.android.com/studio/build/application-id.html).
        applicationId = "app.safeword.mobile"
        // You can update the following values to match your application needs.
        // For more information, see: https://flutter.dev/to/review-gradle-config.
        minSdk = minSdkVersion
        targetSdk = flutter.targetSdkVersion
        versionCode = flutter.versionCode
        versionName = flutter.versionName
        buildConfigField("String", "NOONLIGHT_SECRET", "\"$noonlightSecret\"")
        buildConfigField("String", "ANALYTICS_TOKEN", "\"$analyticsToken\"")
        buildConfigField("String", "GOOGLE_MAPS_API_KEY", "\"$googleMapsApiKey\"")
        buildConfigField("String", "GOOGLE_CIVIC_API_KEY_ANDROID", "\"$googleCivicApiKeyAndroid\"")
        buildConfigField("String", "DAVOICE_API_KEY", "\"$davoiceApiKey\"")

        // Manifest placeholders for API keys
        manifestPlaceholders["GOOGLE_MAPS_API_KEY"] = googleMapsApiKey
    }

    buildTypes {
        release {
            // TODO: Add your own signing config for the release build.
            // Signing with the debug keys for now, so `flutter run --release` works.
            signingConfig = signingConfigs.getByName("debug")
            isMinifyEnabled = true
            proguardFiles(getDefaultProguardFile("proguard-android-optimize.txt"), "proguard-rules.pro")
        }
    }

    packaging {
        jniLibs {
            // Use modern packaging for Android 15+ (API 35) 16KB page alignment compatibility
            // Setting to false ensures native libraries are stored uncompressed and page-aligned
            useLegacyPackaging = false
            pickFirsts += listOf(
                "lib/armeabi-v7a/libc++_shared.so",
                "lib/arm64-v8a/libc++_shared.so",
                "lib/x86/libc++_shared.so",
                "lib/x86_64/libc++_shared.so",
                "**/libc++_shared.so",
                "lib/armeabi-v7a/libonnxruntime.so",
                "lib/arm64-v8a/libonnxruntime.so",
                "lib/x86/libonnxruntime.so",
                "lib/x86_64/libonnxruntime.so",
                "**/libonnxruntime.so"
            )
        }
        resources {
            pickFirsts += listOf("**/libc++_shared.so")
        }
    }
}

// Don't build-cache asset compression: packing the large sherpa ONNX models
// into the Gradle build cache races Flutter's asset copy under parallel
// execution ("Request to write N bytes exceeds size in header"), and
// recompressing assets is cheaper than caching them anyway.
tasks.matching { it.name.startsWith("compress") && it.name.endsWith("Assets") }
    .configureEach {
        outputs.cacheIf { false }
    }
