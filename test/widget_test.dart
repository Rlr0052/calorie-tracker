import 'package:calorie_tracker/data/database.dart';
import 'package:calorie_tracker/main.dart';
import 'package:calorie_tracker/services/auth_service.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('Food analyzer app smoke test', (WidgetTester tester) async {
    final database = AppDatabase.instance;
    final authService = AuthService();
    await tester.pumpWidget(
      FoodAnalyzerApp(database: database, authService: authService),
    );
  });
}
