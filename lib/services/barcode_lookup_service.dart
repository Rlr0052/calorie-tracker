import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:calorie_tracker/models/product_info.dart';

class BarcodeLookupService {
  static const _baseUrl = 'https://world.openfoodfacts.org/api/v2/product';
  static const _timeout = Duration(seconds: 10);

  final http.Client _client;

  BarcodeLookupService({http.Client? client})
      : _client = client ?? http.Client();

  /// Fetch product info by barcode. Returns null if not found.
  Future<ProductInfo?> fetchProduct(String barcode) async {
    try {
      final uri = Uri.parse('$_baseUrl/$barcode.json');
      final response = await _client.get(
        uri,
        headers: {
          'User-Agent': 'CalorieTracker/1.0 (Flutter app)',
        },
      ).timeout(_timeout);

      if (response.statusCode != 200) return null;

      final json = jsonDecode(response.body) as Map<String, dynamic>;
      final status = json['status'] as int?;
      if (status != 1) return null;

      return ProductInfo.fromOpenFoodFacts(barcode, json);
    } catch (e) {
      return null;
    }
  }

  void dispose() {
    _client.close();
  }
}
