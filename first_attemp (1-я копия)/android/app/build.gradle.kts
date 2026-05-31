import java.io.ByteArrayOutputStream

plugins {
    id("com.android.application")
    id("kotlin-android")
    // The Flutter Gradle Plugin must be applied after the Android and Kotlin Gradle plugins.
    id("dev.flutter.flutter-gradle-plugin")
    id("com.google.gms.google-services")
}

android {
    namespace = "com.example.first_attemp_provider"
    compileSdk = flutter.compileSdkVersion
    ndkVersion = flutter.ndkVersion

    compileOptions {
        sourceCompatibility = JavaVersion.VERSION_11
        targetCompatibility = JavaVersion.VERSION_11
        isCoreLibraryDesugaringEnabled = true
    }

    kotlinOptions {
        jvmTarget = JavaVersion.VERSION_11.toString()
    }

    defaultConfig {
        // TODO: Specify your own unique Application ID (https://developer.android.com/studio/build/application-id.html).
        applicationId = "com.example.first_attemp_provider"
        // You can update the following values to match your application needs.
        // For more information, see: https://flutter.dev/to/review-gradle-config.
        minSdk = maxOf(21, flutter.minSdkVersion)
        targetSdk = flutter.targetSdkVersion
        versionCode = flutter.versionCode
        versionName = flutter.versionName
    }

    buildTypes {
        release {
            // TODO: Add your own signing config for the release build.
            // Signing with the debug keys for now, so `flutter run --release` works.
            signingConfig = signingConfigs.getByName("debug")
        }
    }
}

flutter {
    source = "../.."
}

dependencies {
    coreLibraryDesugaring("com.android.tools:desugar_jdk_libs:2.1.4")

    implementation(platform("com.google.firebase:firebase-bom:34.7.0"))
    implementation("com.google.firebase:firebase-analytics")
}

fun findFirstAndroidDeviceId(flutterSdkPath: String, workDir: File): String? {
    val output = ByteArrayOutputStream()
    try {
        exec {
            workingDir = workDir
            commandLine = listOf("$flutterSdkPath/bin/flutter", "devices")
            standardOutput = output
            errorOutput = output
            isIgnoreExitValue = true
        }
    } catch (_: Exception) {
        return null
    }

    val text = output.toString()
    // Example line:
    // Redmi Note 9S (mobile) • 30bf64b • android-arm64 • Android 12 (API 31)
    val regex = Regex("•\\s*([^\\s•]+)\\s*•\\s*android-")
    return regex.find(text)?.groupValues?.get(1)
}

// Задача для запуска Flutter тестов перед запуском приложения
tasks.register<Exec>("flutterTest") {
    group = "verification"
    description = "Запускает Flutter тесты перед запуском приложения"
    
    val flutterSdkPath = System.getenv("FLUTTER_ROOT")
        ?: run {
            // Читаем из local.properties напрямую
            val localProperties = file("${rootProject.projectDir}/local.properties")
            if (localProperties.exists()) {
                val lines = localProperties.readLines()
                val flutterSdkLine = lines.find { it.startsWith("flutter.sdk=") }
                flutterSdkLine?.substringAfter("=")?.trim()
            } else {
                null
            }
        }
        ?: "/home/user/Downloads/for_studying/flutter"
    
    workingDir = rootProject.projectDir.parentFile
    commandLine = listOf(
        "$flutterSdkPath/bin/flutter",
        "test",
        "test/unit/",                          // Все unit тесты (5 тестов с Mockito)
        "test/widget/minimal_widget_tests.dart", // Widget тесты 1-5
        "--reporter",
        "expanded",
        "--no-pub"
    )
    
    // Разрешаем продолжение даже если тесты упали (для отладки)
    isIgnoreExitValue = true
    
    doFirst {
        println("")
        println("═══════════════════════════════════════════════════════════")
        println("🧪 ЗАПУСК FLUTTER ТЕСТОВ")
        println("═══════════════════════════════════════════════════════════")
        println("")
    }
    
    doLast {
        println("")
        println("═══════════════════════════════════════════════════════════")
        println("🧪 ЗАПУСК ТЕСТОВ ЗАВЕРШЕН")
        println("═══════════════════════════════════════════════════════════")
        println("Проверьте вывод выше для деталей о результатах тестов")
        println("(Некоторые unit-тесты могут не пройти из-за Firebase зависимостей)")
        println("═══════════════════════════════════════════════════════════")
        println("")
    }
}

// Интеграционные тесты: запускаются на подключенном Android-устройстве/эмуляторе
tasks.register<Exec>("flutterIntegrationTest") {
    group = "verification"
    description = "Запускает Flutter integration_test (на Android) перед запуском приложения"

    val flutterSdkPath = System.getenv("FLUTTER_ROOT")
        ?: run {
            val localProperties = file("${rootProject.projectDir}/local.properties")
            if (localProperties.exists()) {
                val lines = localProperties.readLines()
                val flutterSdkLine = lines.find { it.startsWith("flutter.sdk=") }
                flutterSdkLine?.substringAfter("=")?.trim()
            } else {
                null
            }
        }
        ?: "/home/user/Downloads/for_studying/flutter"

    val repoDir = rootProject.projectDir.parentFile
    workingDir = repoDir

    // Команда будет установлена в doFirst (после определения android device id)
    commandLine = listOf("$flutterSdkPath/bin/flutter", "--version")

    // Если нет устройства/эмулятора или тесты упали — не блокируем сборку
    isIgnoreExitValue = true

    doFirst {
        println("")
        println("═══════════════════════════════════════════════════════════")
        println("🧪 ЗАПУСК INTEGRATION-ТЕСТОВ (ANDROID)")
        println("═══════════════════════════════════════════════════════════")
        println("")

        val deviceId = findFirstAndroidDeviceId(flutterSdkPath, repoDir)
        if (deviceId == null) {
            println("⚠️ Android device/emu не найден. Integration-тесты пропущены.")
            // Ставим безопасную команду, чтобы задача не падала
            commandLine = listOf("$flutterSdkPath/bin/flutter", "--version")
        } else {
            println("📱 Найден Android device id: $deviceId")
            // КРИТИЧНО: flutter test на Android внутри себя вызывает Gradle assembleDebug.
            // А у нас assembleDebug подвязан на flutterAllTests -> flutterIntegrationTest.
            // Чтобы не получилась рекурсия (и не выносило RAM), передаём в дочерний Gradle
            // project property skipFlutterTests через env var.
            environment("ORG_GRADLE_PROJECT_skipFlutterTests", "true")
            commandLine = listOf(
                "$flutterSdkPath/bin/flutter",
                "test",
                // Ровно 3 integration-теста (как в задании)
                "integration_test/admin_adds_product_test.dart",
                "integration_test/user_with_favorites_test.dart",
                "integration_test/user_views_profile_test.dart",
                // Запуск на реальном Android устройстве/эмуляторе
                "-d",
                deviceId,
                "--reporter",
                "expanded",
                "--no-pub"
            )
        }
    }

    doLast {
        println("")
        println("═══════════════════════════════════════════════════════════")
        println("🧪 INTEGRATION-ТЕСТЫ ЗАВЕРШЕНЫ")
        println("═══════════════════════════════════════════════════════════")
        println("Проверьте вывод выше: там будут логи IntegrationTestWidgetsFlutterBinding и шаги сценариев")
        println("Если устройство не подключено — это нормально (тесты будут пропущены/упадут, сборка продолжится)")
        println("═══════════════════════════════════════════════════════════")
        println("")
    }
}

// Общая задача: unit+widget + integration
tasks.register("flutterAllTests") {
    group = "verification"
    description = "Запускает все тесты (unit/widget + integration) перед запуском приложения"
    dependsOn("flutterTest", "flutterIntegrationTest")
}

// Автоматический запуск тестов перед сборкой/установкой.
// ВАЖНО: по умолчанию ВЫКЛЮЧЕН (чтобы тесты не мешали сборке/`flutter run`).
// Включить вручную: -PautoFlutterTests=true
// Отключить даже при включенном auto: -PskipFlutterTests=true
tasks.whenTaskAdded {
    val auto = (project.findProperty("autoFlutterTests")?.toString() == "true")
    if (!auto) return@whenTaskAdded

    val skip = (project.findProperty("skipFlutterTests")?.toString() == "true")
    if (skip) return@whenTaskAdded

    // Защита от рекурсии: когда Gradle вызван из Flutter tool (flutter run/test),
    // он всегда передаёт -Ptarget=... или -Ptarget-platform=...
    val isCalledByFlutterTool = project.properties.containsKey("target") || project.properties.containsKey("target-platform")
    if (isCalledByFlutterTool) {
        logger.lifecycle("⚠️ Gradle вызван из Flutter tool (flutter run/test). Автоматические тесты пропущены, чтобы избежать рекурсии.")
        return@whenTaskAdded
    }

    // Не создаём циклы зависимостей
    if (this.name == "flutterAllTests" || this.name == "flutterTest" || this.name == "flutterIntegrationTest") {
        return@whenTaskAdded
    }

    // Цепляемся только к реальным задачам сборки/установки, а не ко всем подряд
    if (this.name.contains("assemble") ||
        this.name.contains("build") ||
        this.name.contains("install") ||
        this.name.contains("package")) {
        this.dependsOn("flutterAllTests")
    }
}
