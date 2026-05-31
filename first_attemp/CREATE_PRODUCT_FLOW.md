# Процесс создания товара для админов/менеджеров

## 📍 Места реализации создания товаров:

### 1. **Кнопка создания** (доступна только менеджерам/админам)
**Файл:** `lib/pages/product_list_page.dart`  
**Строки:** 32-45

```dart
actions: [
  if (widget.userService.isManager)  // ← Проверка роли
    IconButton(
      icon: const Icon(Icons.add),     // ← Кнопка "+"
      onPressed: () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => ProductEditPage(
              userService: widget.userService,
              // ← product НЕ передается = режим создания
            ),
          ),
        );
      },
    ),
],
```

**Как работает:**
- Кнопка "+" видна только если `userService.isManager == true`
- При нажатии открывается `ProductEditPage` БЕЗ параметра `product`
- Это означает режим создания нового товара

---

### 2. **Форма создания/редактирования**
**Файл:** `lib/pages/product_edit_page.dart`

#### 2.1. Определение режима (строка 10, 36, 100)
```dart
final ProductModel? product;  // ← null = создание, не null = редактирование

// В initState (строка 36):
if (widget.product != null) {
  // Заполняем поля для редактирования
} else {
  // Оставляем пустыми для создания
}

// В заголовке (строка 100):
title: Text(widget.product == null ? 'Добавить товар' : 'Редактировать товар')
```

#### 2.2. Сохранение товара (строки 69-93)
```dart
void _saveProduct() {
  if (_formKey.currentState!.validate()) {
    final product = ProductModel(
      id: widget.product?.id ?? DateTime.now().millisecondsSinceEpoch.toString(),
      // ↑ Если product == null, генерируем новый ID
      name: _nameController.text,
      price: double.tryParse(_priceController.text) ?? 0.0,
      imagePath: _imagePath,
      location: _locationController.text,
      reviewCount: int.tryParse(_reviewCountController.text) ?? 0,
      description: _descriptionController.text,
      isLiked: _isLiked,
      badge: _badgeController.text.isEmpty ? null : _badgeController.text,
      createdAt: widget.product?.createdAt,  // ← null при создании
      updatedAt: DateTime.now(),
    );

    if (widget.product != null) {
      HiveService.updateProduct(product);  // ← Редактирование
    } else {
      HiveService.addProduct(product);     // ← СОЗДАНИЕ (строка 88)
    }

    Navigator.pop(context);
  }
}
```

**Ключевой момент:**
- Если `widget.product == null` → вызывается `HiveService.addProduct()`
- Если `widget.product != null` → вызывается `HiveService.updateProduct()`

---

### 3. **Сохранение в Hive**
**Файл:** `lib/services/hive_service.dart`  
**Строки:** 243-245

```dart
static Future<void> addProduct(ProductModel product) async {
  await _productsBox!.put(product.id, product);
}
```

**Как работает:**
- Товар сохраняется в зашифрованный бокс `products`
- Используется `product.id` как ключ
- Данные автоматически шифруются (AES)

---

## 🔐 Проверка прав доступа

### Проверка роли менеджера/админа:
**Файл:** `lib/services/user_service.dart`

```dart
bool get isManager => _currentUser?.isManager ?? false;
// Возвращает true для ролей: manager или admin
```

**Использование:**
- `product_list_page.dart` строка 32: `if (widget.userService.isManager)`
- `product_list_page.dart` строка 85: `onEdit: widget.userService.isManager ? ... : null`
- `product_list_page.dart` строка 251: `if (onEdit != null && userService.isManager)`

---

## 📋 Полный путь создания товара:

1. **Пользователь с ролью менеджер/админ** открывает список товаров
2. **Видит кнопку "+"** в AppBar (только для менеджеров/админов)
3. **Нажимает "+"** → открывается `ProductEditPage` в режиме создания
4. **Заполняет форму:**
   - Название
   - Цена
   - Расположение
   - Количество отзывов
   - Описание
   - Бейдж (опционально)
   - Выбирает изображение
   - Статус лайка
5. **Нажимает "Сохранить"** → вызывается `_saveProduct()`
6. **Проверяется:** `widget.product == null` → режим создания
7. **Вызывается:** `HiveService.addProduct(product)`
8. **Товар сохраняется** в зашифрованный бокс Hive
9. **Возврат** на страницу списка товаров

---

## 🎯 Альтернативные способы доступа к созданию:

### Через детальную страницу (редактирование существующего):
**Файл:** `lib/pages/product_detail_page.dart`

Если пользователь менеджер/админ, он видит кнопку редактирования, которая открывает `ProductEditPage` с параметром `product` (режим редактирования).

---

## ✅ Итог:

**Создание товара происходит в:**
- `lib/pages/product_list_page.dart` - кнопка "+" (строки 32-45)
- `lib/pages/product_edit_page.dart` - форма и логика сохранения (строки 69-93)
- `lib/services/hive_service.dart` - метод `addProduct()` (строки 243-245)

**Доступ ограничен:**
- Только пользователи с ролью `manager` или `admin`
- Проверка через `userService.isManager`

