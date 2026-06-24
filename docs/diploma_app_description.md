# Мобільний застосунок для відстеження калорійності харчування

## 1. Загальний опис

Мобільний застосунок "Calorie Tracker" призначений для автоматизованого відстеження калорійності та нутрієнтного складу харчування з використанням технологій штучного інтелекту. Застосунок дозволяє користувачам вести щоденний облік спожитої їжі через кілька методів введення (фото, штрих-код, текст, голос), встановлювати персональні цілі по калоріях та макронутрієнтах, а також переглядати статистику харчування за обрані періоди.

**Платформи:** Android, iOS
**Мова інтерфейсу:** українська

---

## 2. Стек технологій

| Компонент | Технологія | Версія |
|-----------|------------|--------|
| Фреймворк | Flutter | ^3.9.0 |
| Мова програмування | Dart | ^3.9.0 |
| Локальна база даних | SQLite (через Drift ORM) | drift ^2.24.0 |
| Аутентифікація | Firebase Authentication | ^5.5.0 |
| ШІ-аналіз їжі | Google Gemini AI | ^0.4.7 |
| API продуктів | Open Food Facts API | HTTP ^1.2.0 |
| Розпізнавання мовлення | Speech to Text | ^7.0.0 |
| Сканер штрих-кодів | Mobile Scanner | ^6.0.0 |
| Управління станом | Provider | ^6.1.2 |
| Візуалізація даних | FL Chart | ^0.69.0 |

---

## 3. Функціональні можливості

### 3.1. Методи введення їжі

Застосунок підтримує чотири методи додавання записів про спожиту їжу:

#### Аналіз фото (камера/галерея)
- Користувач робить фото страви або обирає зображення з галереї
- Зображення надсилається до моделі Google Gemini 2.5 Flash
- ШІ повертає структурований JSON із назвою страви, розміром порції, калоріями та макронутрієнтами (білки, жири, вуглеводи)

#### Сканування штрих-коду
- Використовується камера пристрою для зчитування штрих-коду продукту в реальному часі
- Виконується запит до Open Food Facts API для отримання інформації про продукт
- Відображається картка продукту з нутрієнтним складом на 100 г, можливістю вказати розмір порції та оцінкою Nutri-Score

#### Текстовий опис
- Користувач вводить текстовий опис спожитої їжі
- Опис аналізується моделлю Gemini AI
- Результат парситься з JSON-відповіді

#### Голосовий опис
- Використовується модуль розпізнавання мовлення (Speech to Text)
- Розпізнаний текст передається до Gemini AI для аналізу нутрієнтного складу
- Інтерфейс відображає анімацію пульсації під час запису

### 3.2. Автоматичне визначення типу прийому їжі

Тип прийому їжі визначається автоматично на основі поточного часу:

| Час | Тип прийому |
|-----|-------------|
| до 10:00 | Сніданок |
| 10:00–14:00 | Обід |
| 14:00–18:00 | Вечеря/Перекус |
| після 18:00 | Вечеря |

### 3.3. Щоденне відстеження (TodayPage)

- Кругова діаграма прогресу калорій (спожито / ціль)
- Прогрес-бари макронутрієнтів (білки, жири, вуглеводи)
- Групування записів за прийомами їжі (сніданок, обід, вечеря, перекус)
- Оновлення в реальному часі через Stream із бази даних

### 3.4. Історія записів (HistoryPage)

- Повний список всіх збережених записів про їжу
- Жест свайпу для видалення окремих записів
- Масове очищення історії з діалогом підтвердження
- Pull-to-refresh з анімацією рідини (Liquid Pull to Refresh)
- Анімація Lottie для порожнього стану

### 3.5. Статистика (StatisticsPage)

- Перемикач періоду: тиждень / місяць
- Стовпчаста діаграма щоденного споживання калорій
- Діаграма розподілу макронутрієнтів
- Картки підсумків: середнє споживання, кращий/найгірший день, кількість прийомів їжі, днів із записами

### 3.6. Персональні дані (PersonalDataPage)

- Введення віку, зросту (см), ваги (кг), статі
- Автоматичний розрахунок індексу маси тіла (ІМТ/BMI)
- Категоризація BMI: недостатня вага / нормальна / надмірна / ожиріння

### 3.7. Встановлення денних цілей (DailyGoalsPage)

- Ручне введення цільових значень калорій, білків, жирів, вуглеводів
- Автоматичний розрахунок на основі формули Міффліна-Сан Жеора:

**Формула BMR (базальний метаболізм):**
- Чоловіки: `BMR = 10 × вага(кг) + 6.25 × зріст(см) – 5 × вік – 161`
- Жінки: `BMR = 10 × вага(кг) + 6.25 × зріст(см) – 5 × вік + 5`

**Коефіцієнти активності:**

| Рівень | Коефіцієнт |
|--------|------------|
| Мінімальна активність | 1.2 |
| Легка активність (1-3 тренування/тиждень) | 1.375 |
| Помірна активність (3-5 тренувань/тиждень) | 1.55 |
| Висока активність (6-7 тренувань/тиждень) | 1.725 |
| Дуже висока активність | 1.9 |

**Розподіл макронутрієнтів:**
- Білки: 25% від калорій (4 ккал/г)
- Жири: 30% від калорій (9 ккал/г)
- Вуглеводи: 45% від калорій (4 ккал/г)

### 3.8. Аутентифікація

- Реєстрація та вхід за email/паролем через Firebase Authentication
- Вхід через Google (OAuth 2.0) за допомогою Google Sign-In
- Відновлення паролю через email
- Підтримка офлайн-режиму з локальним користувачем (`local_user`)

### 3.9. Онбординг

- Три слайди при першому запуску з описом можливостей застосунку:
  1. ШІ-аналіз їжі
  2. Щоденне відстеження
  3. Статистика та аналітика
- Стан перегляду зберігається в SharedPreferences

---

## 4. Архітектура застосунку

### 4.1. Структура проєкту

```
lib/
├── main.dart                          # Точка входу
├── navigation_controller.dart         # Управління навігацією
├── firebase_options.dart              # Конфігурація Firebase
│
├── constants/                         # Константи
│   ├── app_theme.dart                 # Визначення тем (світла/темна)
│   ├── color_constants.dart           # Палітра кольорів
│   └── app_constants.dart             # API-ключі
│
├── models/                            # Моделі даних
│   ├── user_profile.dart              # Профіль (вік, зріст, вага, BMI)
│   ├── scan_history.dart              # Запис про їжу
│   ├── food_analysis.dart             # Результат аналізу (КБЖВ)
│   ├── product_info.dart              # Продукт із Open Food Facts
│   └── statistics_models.dart         # Моделі статистики
│
├── data/                              # Рівень даних (Drift ORM)
│   ├── database.dart                  # Singleton бази даних
│   ├── migration_helper.dart          # Міграції схеми
│   ├── tables/                        # Визначення таблиць
│   │   ├── users.dart
│   │   ├── food_entries.dart
│   │   └── daily_goals.dart
│   └── daos/                          # Data Access Objects
│       ├── user_dao.dart
│       ├── food_entry_dao.dart
│       └── daily_goals_dao.dart
│
├── services/                          # Бізнес-логіка
│   ├── auth_service.dart              # Firebase Auth
│   ├── auth_state_provider.dart       # Стан аутентифікації
│   ├── user_profile_service.dart      # CRUD профілю
│   ├── history_service.dart           # CRUD записів їжі
│   ├── daily_goals_service.dart       # Управління цілями
│   ├── statistics_service.dart        # Агрегація статистики
│   ├── barcode_lookup_service.dart    # Open Food Facts API
│   └── theme_provider.dart            # Перемикання теми
│
└── UI/                                # Інтерфейс користувача
    ├── auth/                          # Сторінки аутентифікації
    │   ├── auth_wrapper.dart
    │   ├── login_page.dart
    │   ├── register_page.dart
    │   └── forgot_password_page.dart
    ├── widgets/                       # Перевикористовувані віджети
    │   ├── custom_app_bar.dart
    │   ├── calorie_progress_ring.dart
    │   ├── macro_nutrients_chart.dart
    │   ├── macro_progress_bar.dart
    │   ├── macro_breakdown_chart.dart
    │   ├── meal_group_section.dart
    │   ├── calories_bar_chart.dart
    │   ├── period_selector.dart
    │   ├── statistics_summary_cards.dart
    │   └── product_card_sheet.dart
    ├── home_page.dart                 # Головна (3 таби)
    ├── today_page.dart                # Щоденне відстеження
    ├── food_analyzer_page.dart        # Хаб аналізу їжі
    ├── barcode_scanner_page.dart      # Сканер штрих-кодів
    ├── text_input_page.dart           # Текстовий ввід
    ├── voice_input_page.dart          # Голосовий ввід
    ├── history_page.dart              # Історія записів
    ├── statistics_page.dart           # Статистика
    ├── profile_page.dart              # Профіль
    ├── personal_data_page.dart        # Персональні дані
    ├── daily_goals_page.dart          # Денні цілі
    └── onboarding_page.dart           # Онбординг
```

### 4.2. Архітектурний паттерн

Застосунок побудований на основі **багатошарової архітектури** з розділенням відповідальності:

1. **Рівень представлення (UI)** — сторінки та віджети Flutter
2. **Рівень бізнес-логіки (Services)** — сервіси, що інкапсулюють бізнес-правила
3. **Рівень даних (Data)** — Drift ORM, DAO-класи, таблиці SQLite

### 4.3. Управління станом

Застосунок використовує бібліотеку **Provider** для управління реактивним станом:

- `ChangeNotifierProvider` — для `NavigationController`, `ThemeProvider`, `AuthStateProvider`
- `ProxyProvider` — для сервісів, що залежать від UID аутентифікованого користувача (`HistoryService`, `UserProfileService`, `DailyGoalsService`, `StatisticsService`)
- `StreamBuilder` — для реактивного оновлення UI при зміні даних у базі

### 4.4. Схема бази даних (SQLite через Drift ORM)

**Версія схеми:** 3 (з підтримкою міграцій)

**Таблиця Users:**

| Поле | Тип | Опис |
|------|-----|------|
| id | INTEGER PK | Автоінкремент |
| firebaseUid | TEXT UNIQUE | Firebase UID або 'local_user' |
| age | INTEGER? | Вік |
| height | REAL? | Зріст (см) |
| weight | REAL? | Вага (кг) |
| gender | TEXT? | Стать ('male'/'female') |
| createdAt | DATETIME | Дата створення |
| updatedAt | DATETIME | Дата оновлення |

**Таблиця FoodEntries:**

| Поле | Тип | Опис |
|------|-----|------|
| id | TEXT PK | UUID |
| firebaseUid | TEXT (indexed) | UID користувача |
| dishName | TEXT | Назва страви |
| servingSize | TEXT | Розмір порції |
| caloriesKcal | REAL | Калорії (ккал) |
| proteinG | REAL | Білки (г) |
| fatsG | REAL | Жири (г) |
| carbsG | REAL | Вуглеводи (г) |
| imagePath | TEXT? | Шлях до фото |
| scanDate | DATETIME | Дата запису |
| mealType | TEXT? | Тип прийому їжі |
| source | TEXT | Джерело ('scan') |
| createdAt | DATETIME | Дата створення |

**Таблиця DailyGoals:**

| Поле | Тип | Опис |
|------|-----|------|
| id | INTEGER PK | Автоінкремент |
| firebaseUid | TEXT UNIQUE | UID користувача |
| caloriesGoal | REAL? | Ціль калорій |
| proteinGoal | REAL? | Ціль білків |
| fatsGoal | REAL? | Ціль жирів |
| carbsGoal | REAL? | Ціль вуглеводів |
| createdAt | DATETIME | Дата створення |

---

## 5. Інтеграція зовнішніх сервісів

### 5.1. Google Gemini AI

- **Модель:** gemini-2.5-flash
- **Призначення:** аналіз нутрієнтного складу їжі за зображенням, текстовим або голосовим описом
- **Формат відповіді:** структурований JSON
- **Системний промпт:** українською мовою, з інструкціями щодо формату відповіді

Приклад відповіді моделі:
```json
{
  "dish_name": "Борщ з м'ясом",
  "estimated_serving_size": "300g порція",
  "calories_kcal": 250.0,
  "protein_g": 15.0,
  "fats_g": 10.0,
  "carbs_g": 25.0
}
```

### 5.2. Open Food Facts API

- **Базова URL:** `https://world.openfoodfacts.org/api/v2/product/{barcode}.json`
- **Тайм-аут:** 10 секунд
- **Дані:** назва продукту, бренд, URL зображення, нутрієнти на 100 г, Nutri-Score, розмір порції

### 5.3. Firebase Authentication

- **Методи:** email/пароль, Google OAuth 2.0
- **Проєкт Firebase:** calorie-tracker-8e44c
- **Платформи:** Android, iOS

---

## 6. Дизайн інтерфейсу

### 6.1. Система тем

Застосунок підтримує **світлу та темну теми** з можливістю перемикання:

**Світла тема:**
- Фон: #F9FAFB
- Картки: #FFFFFF
- Акцент: #008DD2 (синій)
- Текст: #2B3952

**Темна тема:**
- Фон: #121212
- Картки: #1E1E1E
- Акцент: #29ABE2 (блакитний)
- Текст: #E0E0E0

**Кольори макронутрієнтів:**
- Білки: #4CAF50 (зелений)
- Жири: #FF9800 (помаранчевий)
- Вуглеводи: #2196F3 (синій)

### 6.2. Шрифт

Основний шрифт — **NotoSans** (variable font) для підтримки кириличних символів.

### 6.3. Навігація

- Нижня панель навігації з 3 табами: Сьогодні, Аналіз їжі, Профіль
- Стековая навігація для дочірніх сторінок
- Модальні вікна для деталей продуктів та підтверджень

### 6.4. Кастомні віджети

| Віджет | Опис |
|--------|------|
| CalorieProgressRing | Кругова діаграма прогресу калорій |
| MacroNutrientsChart | Кругова діаграма розподілу макронутрієнтів (fl_chart) |
| MacroProgressBar | Лінійний прогрес-бар для одного макронутрієнту |
| MealGroupSection | Секція прийому їжі з картками страв |
| CaloriesBarChart | Стовпчаста діаграма щоденних калорій |
| MacroBreakdownChart | Діаграма розподілу макронутрієнтів |
| StatisticsSummaryCards | Підсумкові картки статистики |
| PeriodSelector | Перемикач періоду (тиждень/місяць) |
| ProductCardSheet | Картка продукту у bottom sheet |

---

## 7. Бібліотеки та залежності

### 7.1. Основні залежності

| Бібліотека | Версія | Призначення |
|------------|--------|-------------|
| provider | ^6.1.2 | Управління станом (паттерн Provider) |
| drift | ^2.24.0 | ORM для SQLite, кодогенерація |
| sqlite3_flutter_libs | ^0.5.28 | Нативні бібліотеки SQLite |
| firebase_core | ^3.12.0 | Ініціалізація Firebase |
| firebase_auth | ^5.5.0 | Аутентифікація Firebase |
| google_sign_in | ^6.3.0 | Вхід через Google OAuth |
| google_generative_ai | ^0.4.7 | Google Gemini AI SDK |
| http | ^1.2.0 | HTTP-клієнт для REST API |
| mobile_scanner | ^6.0.0 | Сканування штрих-кодів через камеру |
| speech_to_text | ^7.0.0 | Розпізнавання мовлення |
| image_picker | ^1.1.2 | Вибір фото з камери/галереї |
| fl_chart | ^0.69.0 | Побудова графіків та діаграм |
| shared_preferences | ^2.2.2 | Локальне сховище ключ-значення |
| path_provider | ^2.1.5 | Доступ до директорій пристрою |
| uuid | ^4.5.1 | Генерація унікальних ідентифікаторів |
| google_nav_bar | ^5.0.7 | Стилізована нижня навігація |
| lottie | ^3.3.1 | Відтворення Lottie-анімацій |
| liquid_pull_to_refresh | ^3.0.1 | Анімований pull-to-refresh |
| flutter_slidable | - | Свайп-дії для елементів списку |
| flutter_html | - | Рендеринг HTML-контенту |
| iconsax_plus | ^1.0.0 | Набір іконок |

### 7.2. Залежності для розробки

| Бібліотека | Версія | Призначення |
|------------|--------|-------------|
| flutter_lints | ^5.0.0 | Правила статичного аналізу коду |
| flutter_test | SDK | Фреймворк тестування віджетів |
| drift_dev | ^2.24.0 | Кодогенерація для Drift ORM |
| build_runner | ^2.4.14 | Запуск генераторів коду |

---

## 8. Моделі даних

### 8.1. UserProfile
```dart
class UserProfile {
  int? age;           // Вік (роки)
  double? height;     // Зріст (см)
  double? weight;     // Вага (кг)
  String? gender;     // Стать ('male' | 'female')

  double? get bmi;           // Розрахований BMI
  String? get bmiCategory;   // Категорія BMI
}
```

### 8.2. FoodAnalysis
```dart
class FoodAnalysis {
  String dishName;              // Назва страви
  String estimatedServingSize;  // Розмір порції
  double caloriesKcal;          // Калорії
  double proteinG;              // Білки (г)
  double fatsG;                 // Жири (г)
  double carbsG;                // Вуглеводи (г)
}
```

### 8.3. ScanHistory
```dart
class ScanHistory {
  String id;                // UUID
  DateTime scanDate;        // Дата запису
  FoodAnalysis analysis;    // Результат аналізу
  String? imagePath;        // Шлях до зображення
  String? mealType;         // Тип прийому їжі
}
```

### 8.4. ProductInfo
```dart
class ProductInfo {
  String barcode;            // Штрих-код
  String name;               // Назва продукту
  String? brand;             // Бренд
  String? imageUrl;          // URL зображення
  double caloriesPer100g;    // Калорії на 100 г
  double proteinPer100g;     // Білки на 100 г
  double fatsPer100g;        // Жири на 100 г
  double carbsPer100g;       // Вуглеводи на 100 г
  String? nutriScore;        // Nutri-Score (a-e)
  double? servingSize;       // Розмір порції (г)
}
```

### 8.5. Моделі статистики
```dart
class DailyCalorieSummary {
  DateTime date;
  double totalCalories;
  double totalProtein;
  double totalFats;
  double totalCarbs;
  int mealCount;
}

class PeriodStatistics {
  double averageDailyCalories;
  int totalMeals;
  DailyCalorieSummary? bestDay;
  DailyCalorieSummary? worstDay;
  double averageProtein;
  double averageFats;
  double averageCarbs;
  int daysWithEntries;
}
```

---

## 9. Навігаційна структура

```
Онбординг (перший запуск)
    ↓
AuthWrapper (перевірка аутентифікації)
    ├── LoginPage (не авторизований)
    │   ├── RegisterPage
    │   └── ForgotPasswordPage
    └── HomePage (авторизований)
        ├── Tab 0: TodayPage (щоденне відстеження)
        ├── Tab 1: FoodAnalyzerScreen (аналіз їжі)
        │   ├── → BarcodeScannerPage (сканер штрих-кодів)
        │   ├── → TextInputPage (текстовий ввід)
        │   └── → VoiceInputPage (голосовий ввід)
        └── Tab 2: ProfilePage (профіль)
            ├── → PersonalDataPage (персональні дані)
            ├── → DailyGoalsPage (денні цілі)
            ├── → HistoryPage (історія)
            └── → StatisticsPage (статистика)
```

---

## 10. Особливості реалізації

### 10.1. Offline-first архітектура
- Усі дані зберігаються локально в SQLite через Drift ORM
- Firebase Authentication є опціональним — застосунок працює в офлайн-режимі з UID `local_user`
- При помилці ініціалізації Firebase застосунок продовжує роботу

### 10.2. Реактивне оновлення інтерфейсу
- Використання Stream-запитів Drift для відстеження змін у базі даних у реальному часі
- Provider забезпечує реактивну перебудову віджетів при зміні стану
- ProxyProvider автоматично оновлює сервіси при зміні UID користувача

### 10.3. Мультикористувацька підтримка
- Кожен запис у базі даних прив'язаний до `firebaseUid`
- Зміна облікового запису автоматично перемикає контекст даних

### 10.4. Міграції бази даних
- Підтримка інкрементальних міграцій схеми (версії 1 → 2 → 3)
- Додавання нових стовпців без втрати існуючих даних

### 10.5. Безпека
- Аутентифікація через Firebase з підтримкою OAuth 2.0
- Дані зберігаються локально на пристрої користувача
- Комунікація з API відбувається по HTTPS
