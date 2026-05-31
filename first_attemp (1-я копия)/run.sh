#!/bin/bash

# Автоматический запуск тестов перед запуском приложения
# Используйте: ./run.sh вместо flutter run

echo "🧪 Автоматический запуск тестов..."
echo ""

# Запуск unit-тестов
echo "📋 Запуск Unit-тестов..."
if ! flutter test test/unit/ --reporter compact > /dev/null 2>&1; then
    echo "❌ Unit-тесты упали!"
    flutter test test/unit/ --reporter expanded
    exit 1
fi
echo "✅ Unit-тесты прошли!"

# Запуск widget-тестов
echo "📋 Запуск Widget-тестов..."
if ! flutter test test/widget/ --reporter compact > /dev/null 2>&1; then
    echo "❌ Widget-тесты упали!"
    flutter test test/widget/ --reporter expanded
    exit 1
fi
echo "✅ Widget-тесты прошли!"

echo ""
echo "✅ Все тесты прошли успешно!"
echo "🚀 Запуск приложения..."
echo ""

# Запуск приложения
flutter run "$@"





