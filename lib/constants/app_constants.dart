import 'package:flutter_dotenv/flutter_dotenv.dart';

// Ключі читаються з файлу .env (див. .env.example).
// У коді секретів немає — сам файл .env у git не потрапляє.
String get apiKey => dotenv.env['GEMINI_API_KEY'] ?? '';
String get anthropicApiKey => dotenv.env['ANTHROPIC_API_KEY'] ?? '';
