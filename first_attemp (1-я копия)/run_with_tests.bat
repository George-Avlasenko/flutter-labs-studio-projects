@echo off
REM Скрипт для запуска тестов перед запуском приложения (Windows)

echo 🧪 Запуск тестов перед запуском приложения...
echo.

REM Запуск unit-тестов
echo 📋 Запуск Unit-тестов...
flutter test test/unit/ --reporter expanded
if %errorlevel% neq 0 (
    echo ❌ Unit-тесты упали! Приложение не будет запущено.
    exit /b 1
)

echo.

REM Запуск widget-тестов
echo 📋 Запуск Widget-тестов...
flutter test test/widget/ --reporter expanded
if %errorlevel% neq 0 (
    echo ❌ Widget-тесты упали! Приложение не будет запущено.
    exit /b 1
)

echo.
echo ✅ Все тесты прошли успешно!
echo.
echo 🚀 Запуск приложения...
echo.

REM Запуск приложения
flutter run





