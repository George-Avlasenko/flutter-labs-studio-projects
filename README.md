# Flutter Labs — Studio Projects

Архив учебных Flutter-проектов, разработанных в Android Studio. Содержит несколько итераций одного приложения-магазина и отдельные лабораторные работы.

## Проекты

### `first_attemp` — Shop App (Provider + Hive)

Мобильное приложение магазина с каталогом товаров, избранным и ролевой моделью пользователей.

- **State management:** Provider
- **Локальное хранилище:** Hive (ORM)
- **Функции:** каталог товаров, избранное, роли (user / manager / admin), CRUD товаров для менеджеров, выбор текущего пользователя
- **Дополнительно:** работа с Wi‑Fi, камерой, разрешениями, secure storage

### `first_attemp (1-я копия)` — Shop App (BLoC + Firebase, лаб. 11–12)

Расширенная версия магазина с облачным бэкендом и тестами.

- **State management:** BLoC
- **Backend:** Firebase (Auth, Firestore, Realtime Database, Cloud Messaging, Remote Config, Analytics)
- **Аутентификация:** email/password, Google Sign-In
- **Тесты:** unit, widget, integration
- **Документация:** `FIREBASE_SETUP.md`, скрипты запуска

### `first_attemp_copy2` — SpaceX Crew (BLoC + API)

Приложение для просмотра экипажей SpaceX.

- **State management:** Cubit (flutter_bloc)
- **API:** SpaceX API через Dio
- **Кэш:** Hive + проверка сети (connectivity_plus)
- **Экраны:** список экипажа, детальная карточка

### `lab7_sqflite` — Pizza Manager (SQLite)

Лабораторная работа с локальной базой данных.

- **БД:** SQLite (sqflite)
- **CRUD:** управление записями о пицце (название, вкус, цена, ресторан)
- **Дополнительно:** работа с файлами через isolates

## Стек

Flutter · Dart · Provider · BLoC · Hive · SQLite · Firebase · Dio

## Запуск

```bash
cd <project_folder>
flutter pub get
flutter run
```

Для Firebase-версии — настройка по `FIREBASE_SETUP.md` (нужен свой `google-services.json`).

## Примечания

- Проекты учебные; часть папок — копии разных этапов разработки.
- Папки `build/`, `.dart_tool/` и `_reference/` в репозиторий не включаются.
- Конфиги Firebase и секреты не коммитятся — подставляются локально.
