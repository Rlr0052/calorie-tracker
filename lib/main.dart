import 'package:calorie_tracker/constants/app_theme.dart';
import 'package:calorie_tracker/data/database.dart';
import 'package:calorie_tracker/data/migration_helper.dart';
import 'package:calorie_tracker/navigation_controller.dart';
import 'package:calorie_tracker/constants/app_constants.dart';
import 'package:calorie_tracker/services/ai_food_analysis_service.dart';
import 'package:calorie_tracker/services/auth_service.dart';
import 'package:calorie_tracker/services/auth_state_provider.dart';
import 'package:calorie_tracker/services/daily_goals_service.dart';
import 'package:calorie_tracker/services/history_service.dart';
import 'package:calorie_tracker/services/statistics_service.dart';
import 'package:calorie_tracker/services/theme_provider.dart';
import 'package:calorie_tracker/services/user_profile_service.dart';
import 'package:calorie_tracker/UI/auth/auth_wrapper.dart';
import 'package:calorie_tracker/UI/home_page.dart';
import 'package:calorie_tracker/UI/onboarding_page.dart';
import 'package:calorie_tracker/firebase_options.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

bool _firebaseInitialized = false;

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Завантажуємо ключі з .env до старту застосунку.
  await dotenv.load(fileName: '.env');

  try {
    await Firebase.initializeApp(
      options: DefaultFirebaseOptions.currentPlatform,
    );
    _firebaseInitialized = true;
  } catch (e) {
    debugPrint('Firebase init error: $e');
  }

  final database = AppDatabase.instance;
  await MigrationHelper.migrateIfNeeded(database);

  final authService = AuthService(enabled: _firebaseInitialized);
  final savedTheme = await ThemeProvider.loadSavedTheme();

  final prefs = await SharedPreferences.getInstance();
  // TODO: змінити на true для продакшену
  const onboardingComplete = false;

  runApp(
    FoodAnalyzerApp(
      database: database,
      authService: authService,
      firebaseReady: _firebaseInitialized,
      onboardingComplete: onboardingComplete,
      initialTheme: savedTheme,
    ),
  );
}

/// Повертає UID поточного користувача або 'local_user' якщо Firebase не активний
String _getUid(AuthStateProvider authState) {
  return authState.user?.uid ?? 'local_user';
}

class FoodAnalyzerApp extends StatefulWidget {
  final AppDatabase database;
  final AuthService authService;
  final bool firebaseReady;
  final bool onboardingComplete;
  final ThemeMode initialTheme;

  const FoodAnalyzerApp({
    super.key,
    required this.database,
    required this.authService,
    this.firebaseReady = false,
    this.onboardingComplete = false,
    this.initialTheme = ThemeMode.light,
  });

  @override
  State<FoodAnalyzerApp> createState() => _FoodAnalyzerAppState();
}

class _FoodAnalyzerAppState extends State<FoodAnalyzerApp> {
  late bool _onboardingComplete;

  @override
  void initState() {
    super.initState();
    _onboardingComplete = widget.onboardingComplete;
  }

  Widget _getHomeWidget() {
    if (!_onboardingComplete) {
      return OnboardingPage(
        onComplete: () {
          setState(() => _onboardingComplete = true);
        },
      );
    }
    if (widget.firebaseReady) {
      return const AuthWrapper();
    }
    return const HomePage();
  }

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => NavigationController()),
        ChangeNotifierProvider(
          create: (_) => ThemeProvider(initialMode: widget.initialTheme),
        ),
        ChangeNotifierProvider(
          create: (_) => AuthStateProvider(widget.authService),
        ),
        Provider<AuthService>.value(value: widget.authService),
        Provider<FoodAnalysisService>(
          create: (_) => FoodAnalysisService(
            primary: GeminiProvider(apiKey: apiKey),
            fallback: AnthropicProvider(apiKey: anthropicApiKey),
          ),
        ),
        Provider<AppDatabase>.value(value: widget.database),
        // Сервіси залежать від UID авторизованого користувача
        ProxyProvider<AuthStateProvider, HistoryService>(
          update: (_, authState, __) =>
              HistoryService(widget.database, uid: _getUid(authState)),
        ),
        ProxyProvider<AuthStateProvider, UserProfileService>(
          update: (_, authState, __) =>
              UserProfileService(widget.database, uid: _getUid(authState)),
        ),
        ProxyProvider<AuthStateProvider, DailyGoalsService>(
          update: (_, authState, __) =>
              DailyGoalsService(widget.database, uid: _getUid(authState)),
        ),
        ProxyProvider<AuthStateProvider, StatisticsService>(
          update: (_, authState, __) =>
              StatisticsService(widget.database, uid: _getUid(authState)),
        ),
      ],
      child: Consumer<ThemeProvider>(
        builder: (context, themeProvider, _) {
          return MaterialApp(
            title: 'AI Food Analyzer',
            theme: buildLightTheme(),
            darkTheme: buildDarkTheme(),
            themeMode: themeProvider.themeMode,
            home: _getHomeWidget(),
          );
        },
      ),
    );
  }
}
