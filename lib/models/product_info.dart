class ProductInfo {
  final String barcode;
  final String name;
  final String? brand;
  final String? imageUrl;
  final double caloriesPer100g;
  final double proteinPer100g;
  final double fatsPer100g;
  final double carbsPer100g;
  final String? nutriScore;
  final double? servingSize;

  const ProductInfo({
    required this.barcode,
    required this.name,
    this.brand,
    this.imageUrl,
    required this.caloriesPer100g,
    required this.proteinPer100g,
    required this.fatsPer100g,
    required this.carbsPer100g,
    this.nutriScore,
    this.servingSize,
  });

  factory ProductInfo.fromOpenFoodFacts(String barcode, Map<String, dynamic> json) {
    final product = json['product'] as Map<String, dynamic>? ?? {};
    final nutriments = product['nutriments'] as Map<String, dynamic>? ?? {};

    return ProductInfo(
      barcode: barcode,
      name: product['product_name']?.toString() ?? 'Невідомий продукт',
      brand: product['brands']?.toString(),
      imageUrl: product['image_url']?.toString(),
      caloriesPer100g: _parseDouble(nutriments['energy-kcal_100g']),
      proteinPer100g: _parseDouble(nutriments['proteins_100g']),
      fatsPer100g: _parseDouble(nutriments['fat_100g']),
      carbsPer100g: _parseDouble(nutriments['carbohydrates_100g']),
      nutriScore: product['nutriscore_grade']?.toString(),
      servingSize: _parseDouble(product['serving_quantity']),
    );
  }

  static double _parseDouble(dynamic value) {
    if (value == null) return 0.0;
    if (value is double) return value;
    if (value is int) return value.toDouble();
    if (value is String) return double.tryParse(value) ?? 0.0;
    return 0.0;
  }

  /// Calculate nutritional values for a given portion in grams
  double caloriesForPortion(double grams) => caloriesPer100g * grams / 100;
  double proteinForPortion(double grams) => proteinPer100g * grams / 100;
  double fatsForPortion(double grams) => fatsPer100g * grams / 100;
  double carbsForPortion(double grams) => carbsPer100g * grams / 100;
}
