# Makefile для автоматического запуска тестов перед запуском приложения

.PHONY: test test-unit test-widget run help

# Запуск всех тестов
test:
	@echo "🧪 Запуск всех тестов..."
	@flutter test test/unit/ test/widget/

# Запуск только unit-тестов
test-unit:
	@echo "📋 Запуск Unit-тестов..."
	@flutter test test/unit/

# Запуск только widget-тестов
test-widget:
	@echo "📋 Запуск Widget-тестов..."
	@flutter test test/widget/

# Запуск приложения с автоматическими тестами
run: test
	@echo ""
	@echo "✅ Все тесты прошли успешно!"
	@echo "🚀 Запуск приложения..."
	@flutter run

# Запуск приложения без тестов (если нужно)
run-only:
	@flutter run

# Помощь
help:
	@echo "Доступные команды:"
	@echo "  make test       - Запустить все тесты"
	@echo "  make test-unit  - Запустить только unit-тесты"
	@echo "  make test-widget - Запустить только widget-тесты"
	@echo "  make run        - Запустить тесты и приложение (рекомендуется)"
	@echo "  make run-only   - Запустить приложение без тестов"
	@echo ""
	@echo "Или используйте: ./run.sh"





