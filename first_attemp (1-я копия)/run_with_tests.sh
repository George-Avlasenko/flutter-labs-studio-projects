#!/bin/bash

# Скрипт для запуска тестов перед запуском приложения

echo "🧪 Запуск тестов перед запуском приложения..."
echo ""

# Цвета для вывода
GREEN='\033[0;32m'
RED='\033[0;31m'
YELLOW='\033[1;33m'
NC='\033[0m' # No Color

# Функция для проверки результата
check_test_result() {
    if [ $? -eq 0 ]; then
        echo -e "${GREEN}✅ Тесты прошли успешно!${NC}"
        return 0
    else
        echo -e "${RED}❌ Тесты упали!${NC}"
        return 1
    fi
}

# Запуск unit-тестов
echo -e "${YELLOW}📋 Запуск Unit-тестов...${NC}"
flutter test test/unit/ --reporter expanded
UNIT_RESULT=$?

if [ $UNIT_RESULT -ne 0 ]; then
    echo -e "${RED}❌ Unit-тесты упали! Приложение не будет запущено.${NC}"
    exit 1
fi

echo ""

# Запуск widget-тестов
echo -e "${YELLOW}📋 Запуск Widget-тестов...${NC}"
flutter test test/widget/ --reporter expanded
WIDGET_RESULT=$?

if [ $WIDGET_RESULT -ne 0 ]; then
    echo -e "${RED}❌ Widget-тесты упали! Приложение не будет запущено.${NC}"
    exit 1
fi

echo ""
echo -e "${GREEN}✅ Все тесты прошли успешно!${NC}"
echo ""
echo -e "${YELLOW}🚀 Запуск приложения...${NC}"
echo ""

# Запуск приложения
flutter run





