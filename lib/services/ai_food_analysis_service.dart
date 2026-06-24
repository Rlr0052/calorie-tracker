import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:google_generative_ai/google_generative_ai.dart';
import 'package:http/http.dart' as http;

// --- System Prompts ---

const _imageSystemPrompt =
    "Ти — професійний дієтолог-аналітик. Твоя єдина мета — проаналізувати надане зображення їжі та повернути її приблизну харчову цінність. "
    "Повертай результат виключно у форматі JSON. Якщо ти не можеш визначити страву, поверни порожній JSON. "
    "Включи в JSON приблизну оцінку порції, щоб калорії були реалістичними для тарілки/продукту на фото. "
    "Ключі JSON: 'dish_name', 'estimated_serving_size', 'calories_kcal', 'protein_g', 'fats_g', 'carbs_g'.";

const _textSystemPrompt =
    "Ти — професійний дієтолог-аналітик. Користувач описує що він з'їв текстом. "
    "Твоя мета — оцінити харчову цінність описаної їжі та повернути результат у форматі JSON. "
    "Включи приблизну оцінку порції. "
    "Ключі JSON: 'dish_name', 'estimated_serving_size', 'calories_kcal', 'protein_g', 'fats_g', 'carbs_g'. "
    "Повертай тільки JSON, нічого іншого.";

// --- Abstract Provider ---

abstract class AiProvider {
  Future<String> analyzeText(String foodDescription);
  Future<String> analyzeImage(Uint8List imageBytes, String mimeType);
}

// --- Gemini Provider ---

class GeminiProvider implements AiProvider {
  final GenerativeModel _model;

  GeminiProvider({required String apiKey})
      : _model = GenerativeModel(model: 'gemini-2.5-flash', apiKey: apiKey);

  @override
  Future<String> analyzeText(String foodDescription) async {
    final response = await _model.generateContent([
      Content.text(_textSystemPrompt),
      Content.text('Оціни цю їжу: $foodDescription'),
    ]);
    return response.text ?? '';
  }

  @override
  Future<String> analyzeImage(Uint8List imageBytes, String mimeType) async {
    final imagePart = DataPart(mimeType, imageBytes);
    final response = await _model.generateContent([
      Content.text(_imageSystemPrompt),
      Content.multi([TextPart('Оціни цю страву і поверни JSON.'), imagePart]),
    ]);
    return response.text ?? '';
  }
}

// --- Anthropic (Claude) Provider ---

class AnthropicProvider implements AiProvider {
  final String _apiKey;
  static const _endpoint = 'https://api.anthropic.com/v1/messages';
  static const _model = 'claude-opus-4-8';
  static const _maxTokens = 1024;

  AnthropicProvider({required String apiKey}) : _apiKey = apiKey;

  // Anthropic Messages API: автентифікація через x-api-key + версія API.
  Map<String, String> get _headers => {
        'content-type': 'application/json',
        'x-api-key': _apiKey,
        'anthropic-version': '2023-06-01',
      };

  @override
  Future<String> analyzeText(String foodDescription) async {
    // У Claude системний промпт — це окреме поле верхнього рівня (не повідомлення).
    final body = jsonEncode({
      'model': _model,
      'max_tokens': _maxTokens,
      'system': _textSystemPrompt,
      'messages': [
        {'role': 'user', 'content': 'Оціни цю їжу: $foodDescription'},
      ],
    });

    final response = await http.post(
      Uri.parse(_endpoint),
      headers: _headers,
      body: body,
    );

    if (response.statusCode != 200) {
      throw Exception(
          'Anthropic error ${response.statusCode}: ${response.body}');
    }

    return _extractText(response.body);
  }

  @override
  Future<String> analyzeImage(Uint8List imageBytes, String mimeType) async {
    final base64Image = base64Encode(imageBytes);

    final body = jsonEncode({
      'model': _model,
      'max_tokens': _maxTokens,
      'system': _imageSystemPrompt,
      'messages': [
        {
          'role': 'user',
          'content': [
            // Блок зображення ставимо перед текстом — так рекомендує Anthropic.
            {
              'type': 'image',
              'source': {
                'type': 'base64',
                'media_type': mimeType,
                'data': base64Image,
              },
            },
            {'type': 'text', 'text': 'Оціни цю страву і поверни JSON.'},
          ],
        },
      ],
    });

    final response = await http.post(
      Uri.parse(_endpoint),
      headers: _headers,
      body: body,
    );

    if (response.statusCode != 200) {
      throw Exception(
          'Anthropic error ${response.statusCode}: ${response.body}');
    }

    return _extractText(response.body);
  }

  // Відповідь Claude: { "content": [ { "type": "text", "text": "..." }, ... ] }
  String _extractText(String responseBody) {
    final json = jsonDecode(responseBody) as Map<String, dynamic>;
    final content = json['content'] as List<dynamic>;
    final buffer = StringBuffer();
    for (final block in content) {
      if (block is Map<String, dynamic> && block['type'] == 'text') {
        buffer.write(block['text'] as String);
      }
    }
    return buffer.toString();
  }
}

// --- Orchestrating Service ---

class FoodAnalysisService {
  final AiProvider _primary;
  final AiProvider _fallback;

  FoodAnalysisService({
    required AiProvider primary,
    required AiProvider fallback,
  })  : _primary = primary,
        _fallback = fallback;

  Future<String> analyzeText(String description) async {
    try {
      return await _primary
          .analyzeText(description)
          .timeout(const Duration(seconds: 30));
    } catch (e) {
      if (_shouldFallback(e)) {
        return await _fallback
            .analyzeText(description)
            .timeout(const Duration(seconds: 30));
      }
      rethrow;
    }
  }

  Future<String> analyzeImage(Uint8List imageBytes, String mimeType) async {
    try {
      return await _primary
          .analyzeImage(imageBytes, mimeType)
          .timeout(const Duration(seconds: 30));
    } catch (e) {
      if (_shouldFallback(e)) {
        return await _fallback
            .analyzeImage(imageBytes, mimeType)
            .timeout(const Duration(seconds: 30));
      }
      rethrow;
    }
  }

  bool _shouldFallback(Object error) {
    if (error is TimeoutException) return true;
    if (error is SocketException) return true;

    if (error is GenerativeAIException) {
      final msg = error.message;
      return msg.contains('503') ||
          msg.contains('500') ||
          msg.contains('429') ||
          msg.contains('overloaded') ||
          msg.contains('unavailable');
    }

    final errorStr = error.toString();
    return errorStr.contains('503') ||
        errorStr.contains('500') ||
        errorStr.contains('429') ||
        errorStr.contains('overloaded') ||
        errorStr.contains('unavailable');
  }
}
