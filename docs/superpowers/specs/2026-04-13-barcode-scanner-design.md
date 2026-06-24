# Barcode Scanner Feature — Design Spec

## Overview

Додавання сканування штрих-кодів продуктів у додаток для відстеження калорій. Користувач наводить камеру на штрих-код → додаток знаходить продукт у базі Open Food Facts → показує картку з нутрієнтами → додає запис в історію.

Мета: ефектна "вау"-фішка для захисту дипломної роботи. Демонстрація на Android.

## Architecture

```
┌─────────────────────────────────────────┐
│  UI Layer                               │
│  BarcodeScannerPage   ProductCardSheet   │
│  (камера + сканер)    (результат)        │
└──────────────┬──────────────────────────┘
               ↓
┌─────────────────────────────────────────┐
│  Service Layer                          │
│  BarcodeLookupService                   │
│  - fetchProduct(barcode) → ProductInfo? │
│  - HTTP запит до Open Food Facts        │
└──────────────┬──────────────────────────┘
               ↓
┌─────────────────────────────────────────┐
│  Model Layer                            │
│  ProductInfo                            │
│  - name, brand, imageUrl                │
│  - calories, protein, fats, carbs       │
│  - nutriScore (A/B/C/D/E)              │
│  - servingSize                          │
└─────────────────────────────────────────┘
```

### New Files

- `lib/UI/barcode_scanner_page.dart` — сторінка зі сканером
- `lib/UI/widgets/product_card_sheet.dart` — bottom sheet з результатом
- `lib/services/barcode_lookup_service.dart` — запити до Open Food Facts API
- `lib/models/product_info.dart` — модель продукту

### Integration with Existing Code

- На `FoodAnalyzerPage` додається третя кнопка "Штрих-код"
- Після підтвердження — створюється `FoodEntry` через існуючий `HistoryService`
- Використовується існуюча тема (`AppColorsExtension`) для dark mode

### Dependencies (pubspec.yaml)

- `mobile_scanner: ^6.0.0` — сканування штрих-кодів
- `http: ^1.2.0` — HTTP-запити до API

## UX Flow

1. **Вхід:** Користувач натискає кнопку "Штрих-код" на `FoodAnalyzerPage`
2. **Сканер:** Відкривається `BarcodeScannerPage`:
   - Повноекранне превʼю камери
   - Напівпрозорий оверлей з вирізаною рамкою по центру
   - Анімована лінія сканування (рухається вгору-вниз)
   - Кнопка "Назад" зверху
   - Підказка внизу: "Наведіть камеру на штрих-код продукту"
3. **Розпізнавання:** Штрих-код знайдено →
   - Вібрація (HapticFeedback)
   - Сканер зупиняється
   - Запит до Open Food Facts API
4. **Результат — успіх:** Знизу виїжджає `ProductCardSheet`:
   - Фото продукту (або placeholder-іконка)
   - Назва + бренд
   - Nutri-Score бейдж (кольоровий: A=зелений ... E=червоний)
   - Калорії на 100г
   - БЖУ — три кольорові прогрес-бари
   - Поле вводу порції (г) з перерахунком калорій в реальному часі
   - Вибір типу прийому їжі (Сніданок/Обід/Вечеря/Перекус)
   - Кнопка "Додати"
5. **Результат — не знайдено:** Діалог з двома опціями:
   - "Сфотографувати етикетку" → перехід до існуючого AI-аналізу
   - "Спробувати ще раз" → повернення до сканера
6. **Після додавання:** Повернення на головний екран з підтвердженням (SnackBar)

## Data Model

### ProductInfo

```dart
class ProductInfo {
  final String barcode;
  final String name;
  final String? brand;
  final String? imageUrl;
  final double caloriesPer100g;
  final double proteinPer100g;
  final double fatsPer100g;
  final double carbsPer100g;
  final String? nutriScore;    // "a", "b", "c", "d", "e"
  final double? servingSize;   // грами, якщо є в базі
}
```

### Open Food Facts API

- Endpoint: `GET https://world.openfoodfacts.org/api/v2/product/{barcode}.json`
- Без ключів, без реєстрації, без лімітів
- Поля з відповіді:
  - `product.product_name` → назва
  - `product.brands` → бренд
  - `product.image_url` → фото
  - `product.nutriments.energy-kcal_100g` → калорії
  - `product.nutriments.proteins_100g` → білки
  - `product.nutriments.fat_100g` → жири
  - `product.nutriments.carbohydrates_100g` → вуглеводи
  - `product.nutriscore_grade` → Nutri-Score
  - `product.serving_quantity` → розмір порції

### Conversion to FoodEntry

- `ProductInfo` → `FoodEntry` з перерахунком на вказану порцію
- `source` = `'barcode'`
- `imagePath` = `null`

## Visual Design

### Scanner Page

- Темний напівпрозорий оверлей (`Color(0x88000000)`) з вирізаною прямокутною областю
- Рамка сканування — заокруглені кути з акцентним кольором теми
- Анімована лінія сканування — горизонтальна лінія з градієнтом, рухається вгору-вниз (`AnimationController`, ~2с, repeat)
- При розпізнаванні — рамка змінює колір на зелений (300мс)

### Product Card Sheet

- `showModalBottomSheet` з анімацією `Curves.easeOutCubic`
- Фото продукту — `ClipRRect` з заокругленими кутами, `FadeInImage` з placeholder
- Nutri-Score бейдж — кольоровий контейнер:
  - A → `#3B7D23` (зелений)
  - B → `#85BB2F` (салатовий)
  - C → `#FECB02` (жовтий)
  - D → `#EE8100` (помаранчевий)
  - E → `#E63E11` (червоний)
- БЖУ бари — існуючий стиль `MacroProgressBar`
- Поле порції — `TextField` з числовою клавіатурою, перерахунок значень з анімацією

### Dark Mode

- Всі кольори через `AppColorsExtension`
- Nutri-Score кольори однакові в обох темах (стандарт)

## Error Handling

- Немає інтернету → повідомлення "Перевірте з'єднання з інтернетом" + кнопка "Спробувати ще раз"
- Продукт не знайдено → діалог з опціями "Сфотографувати етикетку" / "Спробувати ще раз"
- Неповні дані з API (відсутні калорії/БЖУ) → показати що є, відсутнє показати як "—"
- Таймаут API (10с) → повідомлення про помилку з повтором

## Testing

- Unit tests: `BarcodeLookupService` з mock HTTP
- Unit tests: `ProductInfo.fromJson()` парсинг з різними варіантами даних
- Widget tests: `ProductCardSheet` відображення та перерахунок порції
