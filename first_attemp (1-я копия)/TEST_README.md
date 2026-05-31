# Тесты для приложения (Лабораторная работа №13)

## Структура тестов

### Unit-тесты (test/unit/) - 5+ тестов

1. **product_model_test.dart** - Тесты для ProductModel
   - Создание модели с обязательными полями
   - Преобразование в Map (toMap)
   - Создание из Map (fromMap)
   - Метод copyWith

2. **user_model_test.dart** - Тесты для UserModel
   - Создание модели с обязательными полями
   - Проверка ролей (isAdmin, isManager)
   - Преобразование в Map (toMap)
   - Создание из Map (fromMap)

3. **product_bloc_test.dart** - Тесты для ProductBloc
   - Проверка начального состояния
   - Тест загрузки продуктов (LoadProductsEvent)
   - Тест добавления продукта (AddProductEvent)
   - Тест обновления продукта (UpdateProductEvent)
   - Тест удаления продукта (DeleteProductEvent)

4. **auth_bloc_test.dart** - Тесты для AuthBloc
   - Проверка начального состояния
   - Тест проверки аутентификации (AuthCheckRequested)
   - Тест входа с неверными данными (AuthSignInRequested)
   - Тест выхода (AuthSignOutRequested)

5. **favorite_bloc_test.dart** - Тесты для FavoriteBloc
   - Проверка начального состояния
   - Тест загрузки избранного (LoadFavoritesEvent)

6. **remote_config_service_test.dart** - Тесты для RemoteConfigService
   - Преобразование hex в Color
   - Обработка hex без символа #
   - Обработка невалидного ввода

### Widget-тесты (test/widget/) - 5+ тестов

1. **login_page_test.dart** - Тесты страницы входа
   - Отображение полей email и password
   - **enterText**: Ввод текста в поле email
   - **enterText**: Ввод текста в поле password
   - **Tap**: Нажатие на кнопку входа
   - **Tap**: Нажатие на кнопку регистрации

2. **product_edit_page_test.dart** - Тесты страницы редактирования продукта
   - Отображение формы
   - **enterText**: Ввод текста в поле name
   - **enterText**: Ввод текста в поле price
   - **Tap**: Нажатие на кнопку сохранения

3. **favorites_page_test.dart** - Тесты страницы избранного
   - Отображение пустого списка
   - **Tap**: Нажатие на иконку избранного
   - **Drag**: Прокрутка списка избранного

4. **page1_test.dart** - Тесты главной страницы
   - **enterText**: Ввод текста в поле поиска
   - **Tap**: Нажатие на иконку избранного на карточке
   - **Drag**: Прокрутка контента

5. **page2_drag_test.dart** - Тесты страницы Page2
   - **Drag**: Прокрутка GridView с продуктами
   - **Tap**: Нажатие на карточку продукта

### Integration-тесты (integration_test/) - 3 теста

1. **app_test.dart** - Интеграционные тесты
   - **Тест админа**: Добавление продукта (вход админа, навигация, добавление)
   - **Тест пользователя**: Добавление в избранное (вход пользователя, добавление в избранное)
   - **Тест пользователя**: Просмотр профиля (вход, навигация к профилю, просмотр информации)

## Запуск тестов

### Unit-тесты
```bash
flutter test test/unit/
```

### Widget-тесты
```bash
flutter test test/widget/
```

### Все тесты
```bash
flutter test
```

### Integration-тесты
```bash
flutter test integration_test/
```

### Конкретный тест
```bash
flutter test test/unit/product_model_test.dart
```

## Требования

- Flutter SDK 3.9.0+
- Зависимости из `pubspec.yaml`:
  - `mockito` - для создания моков (используется в unit-тестах)
  - `bloc_test` - для тестирования BLoC
  - `integration_test` - для интеграционных тестов

## Примечания

- **Unit-тесты моделей** (ProductModel, UserModel, RemoteConfigService) работают изолированно и не требуют внешних зависимостей
- **Unit-тесты BLoC** могут требовать настройки Firebase для полной функциональности
- **Widget-тесты** используют `MultiBlocProvider` для предоставления BLoC виджетам
- **Integration-тесты** требуют реального подключения к Firebase и должны запускаться на устройстве/эмуляторе

## Покрытие тестами

- **Unit-тесты**: 6+ тестов для моделей, BLoC и сервисов
- **Widget-тесты**: 5+ тестов с использованием **enterText**, **Tap**, **Drag**
- **Integration-тесты**: 3 теста для основных сценариев использования

## Использованные действия в Widget-тестах

- **enterText**: Используется в `login_page_test.dart`, `product_edit_page_test.dart`, `page1_test.dart`
- **Tap**: Используется в `login_page_test.dart`, `product_edit_page_test.dart`, `favorites_page_test.dart`, `page1_test.dart`, `page2_drag_test.dart`
- **Drag**: Используется в `favorites_page_test.dart`, `page1_test.dart`, `page2_drag_test.dart`





