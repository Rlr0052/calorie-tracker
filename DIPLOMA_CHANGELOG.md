# Журнал змін для дипломної роботи

## План функціоналу

| #   | Функціонал                         | Статус       | Дата завершення |
| --- | ---------------------------------- | ------------ | --------------- |
| 1   | База даних (SQLite/Drift)          | ✅ Завершено | 31.03.2026      |
| 2   | Авторизація (Firebase Auth)        | ✅ Завершено | 31.03.2026      |
| 3   | Денний трекінг калорій та макросів | ✅ Завершено | 31.03.2026      |
| 4   | Статистика та графіки              | ✅ Завершено | 31.03.2026      |
| 5   | Онбоардинг (екран першого запуску) | ✅ Завершено | 31.03.2026      |
| 6   | Темна тема                         | ✅ Завершено | 03.04.2026      |
| 7   | Голосовий ввід                     | ✅ Завершено | 03.04.2026      |

---

## Зміни

### 1. База даних

> Статус: ✅ Завершено (31.03.2026)

**Технологія:** Drift (SQLite ORM) замість SharedPreferences

**Нові залежності:**

- `drift: ^2.24.0` — ORM для SQLite
- `sqlite3_flutter_libs: ^0.5.28` — SQLite бібліотеки
- `path_provider: ^2.1.5` — шляхи до директорій
- `drift_dev: ^2.24.0` + `build_runner: ^2.4.14` — кодогенерація

**Створені файли:**

- `lib/data/tables/users.dart` — таблиця користувачів (id, age, height, weight, timestamps)
- `lib/data/tables/food_entries.dart` — таблиця записів їжі (id, dish_name, macros, scan_date, meal_type, source)
- `lib/data/tables/daily_goals.dart` — таблиця денних цілей КБЖВ (підготовка для трекінгу)
- `lib/data/database.dart` — AppDatabase клас (singleton, LazyDatabase, міграції)
- `lib/data/daos/user_dao.dart` — UserDao (CRUD + reactive stream)
- `lib/data/daos/food_entry_dao.dart` — FoodEntryDao (CRUD + статистика + фільтрація по датах)
- `lib/data/migration_helper.dart` — одноразова міграція даних з SharedPreferences в SQLite

**Змінені файли:**

- `pubspec.yaml` — додано залежності
- `lib/services/user_profile_service.dart` — переписано на використання UserDao
- `lib/services/history_service.dart` — переписано на використання FoodEntryDao + додано watchHistory() stream
- `lib/main.dart` — ініціалізація БД, міграція, Provider для сервісів
- `lib/UI/food_analyzer_page.dart` — отримання HistoryService через Provider
- `lib/UI/history_page.dart` — отримання HistoryService через Provider
- `lib/UI/personal_data_page.dart` — отримання UserProfileService через Provider
- `test/widget_test.dart` — оновлено під нову архітектуру

**Архітектурні рішення:**

- Таблиця `food_entries` має поля `meal_type` та `source` для майбутнього денного трекінгу
- Таблиця `daily_goals` створена заздалегідь для функціоналу трекінгу
- Сервіси отримують AppDatabase через конструктор і надаються через Provider
- Міграція зі старого формату відбувається автоматично при першому запуску

---

### 2. Авторизація

> Статус: ✅ Завершено (31.03.2026)

**Технологія:** Firebase Authentication (Email/Password + Google Sign-In)

**Нові залежності:**

- `firebase_core: ^3.12.0` — ядро Firebase
- `firebase_auth: ^5.5.0` — авторизація
- `google_sign_in: ^6.3.0` — вхід через Google

**Створені файли:**

- `lib/services/auth_service.dart` — сервіс авторизації (email sign-in/register, Google sign-in, sign-out, password reset)
- `lib/services/auth_state_provider.dart` — ChangeNotifier, слухає authStateChanges, надає isAuthenticated/isLoading/user
- `lib/UI/auth/login_page.dart` — сторінка входу (email + Google, валідація, локалізовані помилки)
- `lib/UI/auth/register_page.dart` — сторінка реєстрації (email + підтвердження паролю + Google)
- `lib/UI/auth/forgot_password_page.dart` — скидання паролю (відправка листа + success view)
- `lib/UI/auth/auth_wrapper.dart` — вирішує що показувати: loading / login / home

**Змінені файли:**

- `pubspec.yaml` — додано Firebase залежності
- `lib/main.dart` — Firebase.initializeApp(), AuthService та AuthStateProvider в MultiProvider, home → AuthWrapper
- `lib/UI/profile_page.dart` — відображення email користувача, аватар, кнопка "Вийти" з підтвердженням
- `test/widget_test.dart` — оновлено під нову архітектуру

**Архітектурні рішення:**

- AuthWrapper автоматично перемикає між LoginPage і HomePage на основі authStateChanges stream
- Авторизація працює як "ворота" — локальні дані (SQLite) не прив'язані до Firebase UID (спрощений підхід)
- Всі тексти українською, помилки Firebase перекладені

**Потрібно зробити користувачу:**

1. Створити Firebase проєкт на console.firebase.google.com
2. Увімкнути Email/Password та Google провайдери в Authentication
3. Запустити `flutterfire configure` для генерації конфіг-файлів
4. Додати google-services плагін в android/app/build.gradle.kts

---

### 3. Денний трекінг

> Статус: ✅ Завершено (31.03.2026)

**Головна функція:** Dashboard "Сьогодні" з повним відстеженням денного КБЖВ

**Створені файли:**

- `lib/UI/today_page.dart` — головний dashboard з круговим прогресом калорій, прогрес-барами макросів, групами прийомів їжі
- `lib/UI/daily_goals_page.dart` — екран налаштування щоденних цілей (слайдери + автоматичний розрахунок)
- `lib/UI/widgets/calorie_progress_ring.dart` — кругова діаграма прогресу калорій (CustomPaint)
- `lib/UI/widgets/macro_progress_bar.dart` — прогрес-бар макронутрієнта (LinearProgressIndicator)
- `lib/UI/widgets/meal_group_section.dart` — секція прийому їжі (Сніданок/Обід/Вечеря/Перекус)
- `lib/data/daos/daily_goals_dao.dart` — DAO для таблиці daily_goals (CRUD + reactive stream)
- `lib/services/daily_goals_service.dart` — сервіс з формулою Міффліна-Сан Жеора, 5 рівнів активності

**Змінені файли:**

- `lib/data/tables/users.dart` — додано поле `gender`
- `lib/data/database.dart` — schemaVersion 2, міграція для gender, додано DailyGoalsDao
- `lib/data/daos/food_entry_dao.dart` — додано watchEntriesByDateRange(), updateMealType()
- `lib/models/user_profile.dart` — додано поле gender, оновлено isComplete
- `lib/models/scan_history.dart` — додано поле mealType
- `lib/services/user_profile_service.dart` — передача gender в save/load
- `lib/services/history_service.dart` — mealType в addScan, watchTodayEntries(), updateMealType()
- `lib/UI/food_analyzer_page.dart` — вибір типу прийому їжі (chips), автодетект за часом
- `lib/UI/home_page.dart` — 4 вкладки (Сьогодні / Історія / Камера / Профіль)
- `lib/UI/profile_page.dart` — додано картку "Щоденні цілі КБЖВ"
- `lib/UI/personal_data_page.dart` — додано вибір статі (Чоловік/Жінка)
- `lib/navigation_controller.dart` — defaultIndex = 0 (Today)
- `lib/main.dart` — додано DailyGoalsService в Provider

**Ключові можливості:**

- Кругова діаграма калорій з кольоровою індикацією (зелений/помаранчевий/червоний)
- Прогрес-бари білків, жирів, вуглеводів з відсотком від цілі
- Групування прийомів їжі: Сніданок, Обід, Вечеря, Перекус
- Автоматичний розрахунок КБЖВ за формулою Міффліна-Сан Жеора
- 5 рівнів фізичної активності
- Автовизначення типу прийому їжі за часом доби
- Реактивне оновлення dashboard через Stream

---

### 4. Статистика та графіки

> Статус: ✅ Завершено (31.03.2026)

**Створені файли:**

- `lib/models/statistics_models.dart` — моделі DailyCalorieSummary, PeriodStatistics, StatisticsPeriod enum
- `lib/services/statistics_service.dart` — сервіс агрегації (групування по днях, заповнення пустих днів, середні/мін/макс)
- `lib/UI/statistics_page.dart` — головна сторінка статистики з перемикачем періодів
- `lib/UI/widgets/period_selector.dart` — перемикач Тиждень/Місяць
- `lib/UI/widgets/calories_bar_chart.dart` — BarChart (тиждень) / LineChart (місяць) з лінією цілі
- `lib/UI/widgets/statistics_summary_cards.dart` — 4 картки: середнє, всього, макс, мін
- `lib/UI/widgets/macro_breakdown_chart.dart` — PieChart середніх макронутрієнтів

**Змінені файли:**

- `lib/main.dart` — додано StatisticsService в Provider
- `lib/UI/profile_page.dart` — додано кнопку "Статистика"

**Ключові можливості:**

- Перемикач періодів: тиждень / місяць
- Bar chart для тижня з підписами днів тижня (Пн-Нд)
- Line chart для місяця з плавною кривою та градієнтною заливкою
- Пунктирна лінія цілі калорій на графіках
- Бари стають червоними при перевищенні цілі
- Tooltip при натисканні на точку/бар
- Summary картки з кольоровими іконками
- Кругова діаграма середніх макронутрієнтів за період
- Заповнення пустих днів нулями для безперервності графіків

---

### 5. Онбоардинг

> Статус: ✅ Завершено (31.03.2026)

**Створені файли:**

- `lib/UI/onboarding_page.dart` — 3 сторінки онбоардингу з PageView

**Змінені файли:**

- `lib/main.dart` — перевірка першого запуску, показ онбоардингу перед авторизацією/головною

**Ключові можливості:**

- 3 слайди: AI-аналіз їжі, Щоденний трекінг, Статистика
- Анімовані індикатори сторінок (розширюються при активності)
- Кнопка "Далі" / "Почати" з кольором поточного слайду
- Кнопка "Пропустити" для швидкого пропуску
- Зберігається в SharedPreferences — показується тільки при першому запуску
- Потік: Онбоардинг → Авторизація (якщо Firebase) → Головна

---

### 6. Темна тема

> Статус: ✅ Завершено (03.04.2026)

**Створені файли:**

- `lib/constants/app_theme.dart` — AppColors (light/dark палітри), AppColorsExtension (ThemeExtension), buildLightTheme/buildDarkTheme, context.appColors extension
- `lib/services/theme_provider.dart` — ThemeProvider (ChangeNotifier), збереження в SharedPreferences

**Змінені файли:**

- `lib/main.dart` — ThemeProvider в MultiProvider, Consumer для themeMode, light/dark ThemeData
- `lib/UI/home_page.dart` — використання context.appColors для навбару
- `lib/UI/profile_page.dart` — перемикач теми (Switch), всі кольори через context.appColors
- `lib/UI/widgets/custom_app_bar.dart` — динамічні кольори фону та тексту

**Ключові можливості:**

- Light та Dark палітри з повним набором кольорів
- ThemeExtension для доступу через context.appColors
- Перемикач теми в Профілі з іконкою сонця/місяця та Switch
- Збереження вибору в SharedPreferences
- Ключові екрани (home, profile, app bar) адаптовані під темну тему

---

### 7. Голосовий ввід

> Статус: ✅ Завершено (03.04.2026)

**Нові залежності:**

- `speech_to_text: ^7.0.0` — розпізнавання мови

**Створені файли:**

- `lib/UI/voice_input_page.dart` — повна сторінка голосового вводу з розпізнаванням мови, аналізом через Gemini, відображенням результатів та збереженням

**Змінені файли:**

- `pubspec.yaml` — додано speech_to_text
- `lib/UI/food_analyzer_page.dart` — кнопка "Голосовий ввід" під кнопкою фото
- `ios/Runner/Info.plist` — дозволи NSSpeechRecognitionUsageDescription, NSMicrophoneUsageDescription
- `android/app/src/main/AndroidManifest.xml` — дозвіл RECORD_AUDIO

**Ключові можливості:**

- Розпізнавання української мови (uk_UA) через speech_to_text
- Анімована кнопка мікрофону з пульсацією під час запису
- Текст → Gemini AI → JSON з КБЖВ (той самий підхід що і для фото)
- Відображення результатів: назва, калорії, макронутрієнти, діаграми
- Вибір типу прийому їжі (Сніданок/Обід/Вечеря/Перекус) з автодетектом
- Кнопка збереження в історію
- Доступ зі сторінки AI Food Analyzer

---
