# Настройка Firebase для приложения

## Шаг 1: Создание проекта Firebase

1. Перейдите на https://console.firebase.google.com
2. Нажмите "Добавить проект" или "Create a project"
3. Введите название проекта (например, "Shop App")
4. Следуйте инструкциям мастера создания проекта

## Шаг 2: Настройка Android приложения

1. В Firebase Console выберите ваш проект
2. Нажмите на иконку Android или "Add app" → Android
3. Введите:
   - **Package name**: `com.example.first_attemp_provider` (из `android/app/build.gradle.kts`)
   - **App nickname** (опционально): Shop App
   - **Debug signing certificate SHA-1** (опционально, для Google Sign-In)
4. Нажмите "Register app"
5. Скачайте файл `google-services.json`
6. **ВАЖНО:** Замените существующий файл-заглушку `android/app/google-services.json` на скачанный файл

## Шаг 3: Настройка Gradle для Android

Убедитесь, что в `android/build.gradle.kts` есть:
```kotlin
buildscript {
    dependencies {
        classpath("com.google.gms:google-services:4.4.0")
    }
}
```

И в `android/app/build.gradle.kts` в конце файла:
```kotlin
plugins {
    id("com.google.gms.google-services") version "4.4.0" apply false
}
```

## Шаг 4: Настройка iOS приложения (если нужно)

1. В Firebase Console выберите "Add app" → iOS
2. Введите Bundle ID из `ios/Runner.xcodeproj`
3. Скачайте `GoogleService-Info.plist`
4. Поместите файл в `ios/Runner/GoogleService-Info.plist`
5. Откройте `ios/Runner.xcworkspace` в Xcode
6. Перетащите `GoogleService-Info.plist` в проект Runner

## Шаг 5: Включение сервисов Firebase

В Firebase Console включите следующие сервисы:

### Authentication
1. Перейдите в Authentication → Sign-in method
2. Включите:
   - Email/Password
   - Google (нужно настроить OAuth консоль)

### Firestore Database
1. Перейдите в Firestore Database
2. Создайте базу данных в режиме "Production" или "Test"
3. Выберите регион (например, europe-west)

### Realtime Database
1. Перейдите в Realtime Database
2. Создайте базу данных
3. Выберите регион

### Cloud Messaging
1. Перейдите в Cloud Messaging
2. Настройка происходит автоматически

### Remote Config
1. Перейдите в Remote Config
2. Создайте параметры:
   - `like_button_enabled` (Boolean, default: true)
   - `primary_color` (String, default: "red")

### Analytics
1. Analytics включен по умолчанию
2. События будут автоматически отслеживаться

## Шаг 6: Настройка Google Sign-In

1. В Firebase Console → Authentication → Sign-in method → Google
2. Включите Google Sign-In
3. Укажите email поддержки
4. Сохраните Web client ID (если нужно для веб-версии)

Для Android дополнительная настройка обычно не требуется, если используется правильный `google-services.json`.

## Проверка

После настройки перезапустите приложение. Если всё настроено правильно, вы увидите экран входа вместо экрана с ошибкой.

## Устранение проблем

### Ошибка "Failed to load FirebaseOptions"
- Убедитесь, что `google-services.json` находится в `android/app/`
- Проверьте, что package name в Firebase совпадает с `applicationId` в `build.gradle.kts`
- Выполните `flutter clean` и `flutter pub get`

### Ошибка "Missing google_app_id"
- Это нормально для тестирования, Analytics будет работать после полной настройки
- Убедитесь, что `google-services.json` правильно настроен

### Белый экран
- Проверьте логи в консоли: `flutter run -v`
- Убедитесь, что все зависимости установлены: `flutter pub get`
- Проверьте, что Firebase проект активен и все сервисы включены

