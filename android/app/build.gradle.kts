import java.util.Properties

plugins {
    id("com.android.application")
    // The Flutter Gradle Plugin must be applied after the Android and Kotlin Gradle plugins.
    id("dev.flutter.flutter-gradle-plugin")
}

/** Host of SHARE_BASE_URL in the project's `.env` (the App Links host), or the dev host when unset. */
fun deepLinkHostFromEnv(): String {
    val fallbackHost = "devapp.2ndcareers.com"
    val envFile = rootProject.projectDir.parentFile.resolve(".env")
    if (!envFile.isFile) return fallbackHost
    val raw = envFile.readLines()
        .map { it.trim() }
        .firstOrNull { it.startsWith("SHARE_BASE_URL=") }
        ?.substringAfter("=")
        ?.trim()
        ?.trim('"', '\'')
        .orEmpty()
    val host = raw.substringAfter("://").substringBefore("/").substringBefore(":")
    return host.ifEmpty { fallbackHost }
}

/** Release signing values from `android/key.properties`, or null when the file does not exist (builds then fall back to the debug key). */
fun loadReleaseSigningProperties(): Properties? {
    val file = rootProject.file("key.properties")
    if (!file.isFile) return null
    return Properties().apply { file.inputStream().use { load(it) } }
}

val releaseSigningProperties = loadReleaseSigningProperties()

android {
    namespace = "com.secondcareers.second_careers"
    compileSdk = 37

    compileOptions {
        // flutter_local_notifications needs java.time on older Android versions.
        isCoreLibraryDesugaringEnabled = true
        sourceCompatibility = JavaVersion.VERSION_17
        targetCompatibility = JavaVersion.VERSION_17
    }

    defaultConfig {
        // TODO: Specify your own unique Application ID (https://developer.android.com/studio/build/application-id.html).
        applicationId = "com.secondcareers.second_careers"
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
        // Host of the web share links the app opens (App Links). Derived from SHARE_BASE_URL in .env; override with -PDEEP_LINK_HOST=...
        manifestPlaceholders["deepLinkHost"] = (project.findProperty("DEEP_LINK_HOST") as String?) ?: deepLinkHostFromEnv()
    }

    signingConfigs {
        // Only created when android/key.properties exists (see the README, "Release signing").
        releaseSigningProperties?.let { keys ->
            create("release") {
                keyAlias = keys.getProperty("keyAlias")
                keyPassword = keys.getProperty("keyPassword")
                storeFile = rootProject.file(keys.getProperty("storeFile"))
                storePassword = keys.getProperty("storePassword")
            }
        }
    }

    buildTypes {
        release {
            // Falls back to the debug key when there is no key.properties, so `flutter run --release` keeps working.
            signingConfig = signingConfigs.findByName("release") ?: signingConfigs.getByName("debug")
            isDebuggable = false
            // R8 shrinking, optimisation and resource shrinking; keep rules live in proguard-rules.pro.
            isMinifyEnabled = true
            isShrinkResources = true
            proguardFiles(getDefaultProguardFile("proguard-android-optimize.txt"), "proguard-rules.pro")
            // Native symbol table in the app bundle so Play Console can symbolicate native crashes.
            ndk {
                debugSymbolLevel = "SYMBOL_TABLE"
            }
        }
    }
}

// In CI a release artifact must never be debug-signed: fail instead of silently using the debug key.
gradle.taskGraph.whenReady {
    val buildsRelease = allTasks.any { Regex("(assemble|bundle|package)Release").containsMatchIn(it.name) }
    if (buildsRelease && System.getenv("CI") == "true" && releaseSigningProperties == null) {
        throw GradleException("Release build in CI requires android/key.properties (release signing). Refusing to sign with the debug key.")
    }
}

kotlin {
    compilerOptions {
        jvmTarget = org.jetbrains.kotlin.gradle.dsl.JvmTarget.JVM_17
    }
}

dependencies {
    coreLibraryDesugaring("com.android.tools:desugar_jdk_libs:2.1.5")
}

flutter {
    source = "../.."
}
