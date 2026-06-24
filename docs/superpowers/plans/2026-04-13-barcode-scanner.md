# Barcode Scanner Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** Add barcode scanning to the calorie tracker so users can scan product barcodes, look up nutritional info from Open Food Facts, and save entries to their food history.

**Architecture:** New `BarcodeScannerPage` uses `mobile_scanner` for camera-based barcode detection. On detection, `BarcodeLookupService` queries Open Food Facts API. Results display in a `ProductCardSheet` bottom sheet. User confirms portion and meal type, then the entry is saved via existing `HistoryService`.

**Tech Stack:** Flutter, mobile_scanner, http, Open Food Facts API, Drift (existing DB), Provider (existing state management)

---

## File Structure

| Action | File | Responsibility |
|--------|------|----------------|
| Create | `lib/models/product_info.dart` | Data model for Open Food Facts product |
| Create | `lib/services/barcode_lookup_service.dart` | HTTP client for Open Food Facts API |
| Create | `lib/UI/barcode_scanner_page.dart` | Camera scanner page with animated overlay |
| Create | `lib/UI/widgets/product_card_sheet.dart` | Bottom sheet showing product details |
| Modify | `pubspec.yaml` | Add `mobile_scanner` and `http` dependencies |
| Modify | `lib/UI/food_analyzer_page.dart` | Add "Barcode" button to input options |

---

### Task 1: Add Dependencies

**Files:**
- Modify: `pubspec.yaml:30-58`

- [ ] **Step 1: Add mobile_scanner and http to pubspec.yaml**

In `pubspec.yaml`, add these two lines under `dependencies:` (after `lottie: ^3.3.1` on line 58):

```yaml
  mobile_scanner: ^6.0.0
  http: ^1.2.0
```

- [ ] **Step 2: Run flutter pub get**

Run: `flutter pub get`
Expected: Dependencies resolve successfully, no errors.

- [ ] **Step 3: Commit**

```bash
git add pubspec.yaml pubspec.lock
git commit -m "feat: add mobile_scanner and http dependencies for barcode scanning"
```

---

### Task 2: ProductInfo Model

**Files:**
- Create: `lib/models/product_info.dart`

- [ ] **Step 1: Create ProductInfo model**

Create `lib/models/product_info.dart`:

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
```

- [ ] **Step 2: Verify no analysis errors**

Run: `dart analyze lib/models/product_info.dart`
Expected: No issues found.

- [ ] **Step 3: Commit**

```bash
git add lib/models/product_info.dart
git commit -m "feat: add ProductInfo model with Open Food Facts JSON parsing"
```

---

### Task 3: BarcodeLookupService

**Files:**
- Create: `lib/services/barcode_lookup_service.dart`

- [ ] **Step 1: Create BarcodeLookupService**

Create `lib/services/barcode_lookup_service.dart`:

```dart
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
```

- [ ] **Step 2: Verify no analysis errors**

Run: `dart analyze lib/services/barcode_lookup_service.dart`
Expected: No issues found.

- [ ] **Step 3: Commit**

```bash
git add lib/services/barcode_lookup_service.dart
git commit -m "feat: add BarcodeLookupService for Open Food Facts API"
```

---

### Task 4: ProductCardSheet Widget

**Files:**
- Create: `lib/UI/widgets/product_card_sheet.dart`

- [ ] **Step 1: Create ProductCardSheet**

Create `lib/UI/widgets/product_card_sheet.dart`:

```dart
import 'package:calorie_tracker/constants/app_theme.dart';
import 'package:calorie_tracker/models/product_info.dart';
import 'package:flutter/material.dart';

class ProductCardSheet extends StatefulWidget {
  final ProductInfo product;
  final String initialMealType;

  const ProductCardSheet({
    super.key,
    required this.product,
    required this.initialMealType,
  });

  @override
  State<ProductCardSheet> createState() => _ProductCardSheetState();
}

class _ProductCardSheetState extends State<ProductCardSheet> {
  late final TextEditingController _portionController;
  late String _selectedMealType;
  double _portionGrams = 100.0;

  static const _mealTypes = {
    'breakfast': 'Сніданок',
    'lunch': 'Обід',
    'dinner': 'Вечеря',
    'snack': 'Перекус',
  };

  static const _nutriScoreColors = {
    'a': Color(0xFF3B7D23),
    'b': Color(0xFF85BB2F),
    'c': Color(0xFFFECB02),
    'd': Color(0xFFEE8100),
    'e': Color(0xFFE63E11),
  };

  @override
  void initState() {
    super.initState();
    _selectedMealType = widget.initialMealType;
    final initial = widget.product.servingSize != null && widget.product.servingSize! > 0
        ? widget.product.servingSize!
        : 100.0;
    _portionGrams = initial;
    _portionController = TextEditingController(text: initial.toStringAsFixed(0));
  }

  @override
  void dispose() {
    _portionController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final product = widget.product;

    return Container(
      decoration: BoxDecoration(
        color: colors.cardBackground,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
      ),
      child: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Drag handle
              Center(
                child: Container(
                  width: 40,
                  height: 4,
                  margin: const EdgeInsets.only(bottom: 16),
                  decoration: BoxDecoration(
                    color: colors.textLight.withOpacity(0.3),
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),

              // Product image + name + brand
              _buildHeader(colors, product),
              const SizedBox(height: 16),

              // Nutri-Score badge
              if (product.nutriScore != null)
                _buildNutriScore(product.nutriScore!),
              if (product.nutriScore != null) const SizedBox(height: 16),

              // Calories card
              _buildCaloriesCard(colors),
              const SizedBox(height: 16),

              // Macros bars
              _buildMacroBars(colors),
              const SizedBox(height: 20),

              // Portion input
              _buildPortionInput(colors),
              const SizedBox(height: 16),

              // Meal type selector
              _buildMealTypeSelector(colors),
              const SizedBox(height: 20),

              // Add button
              _buildAddButton(colors),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildHeader(AppColors colors, ProductInfo product) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Product image
        ClipRRect(
          borderRadius: BorderRadius.circular(12),
          child: product.imageUrl != null
              ? FadeInImage.assetNetwork(
                  placeholder: 'assets/lottie/searching.json',
                  image: product.imageUrl!,
                  width: 80,
                  height: 80,
                  fit: BoxFit.cover,
                  imageErrorBuilder: (_, __, ___) => _buildImagePlaceholder(colors),
                )
              : _buildImagePlaceholder(colors),
        ),
        const SizedBox(width: 16),
        // Name + brand
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                product.name,
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  color: colors.textMain,
                ),
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
              if (product.brand != null) ...[
                const SizedBox(height: 4),
                Text(
                  product.brand!,
                  style: TextStyle(
                    fontSize: 14,
                    color: colors.textLight,
                  ),
                ),
              ],
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildImagePlaceholder(AppColors colors) {
    return Container(
      width: 80,
      height: 80,
      decoration: BoxDecoration(
        color: colors.activeBlue.withOpacity(0.1),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Icon(
        Icons.inventory_2_outlined,
        color: colors.activeElements,
        size: 36,
      ),
    );
  }

  Widget _buildNutriScore(String score) {
    final color = _nutriScoreColors[score.toLowerCase()] ?? Colors.grey;
    return Row(
      children: [
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
          decoration: BoxDecoration(
            color: color,
            borderRadius: BorderRadius.circular(8),
          ),
          child: Text(
            'Nutri-Score ${score.toUpperCase()}',
            style: const TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.bold,
              fontSize: 14,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildCaloriesCard(AppColors colors) {
    final cals = widget.product.caloriesForPortion(_portionGrams);
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            const Color(0xFFFF6B35).withOpacity(0.15),
            const Color(0xFFFF8E53).withOpacity(0.1),
          ],
        ),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: const Color(0xFFFF6B35).withOpacity(0.3),
          width: 1.5,
        ),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: const Color(0xFFFF6B35).withOpacity(0.2),
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Icons.local_fire_department,
              color: Color(0xFFFF6B35),
              size: 28,
            ),
          ),
          const SizedBox(width: 12),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Калорії',
                style: TextStyle(fontSize: 13, color: colors.textLight),
              ),
              const SizedBox(height: 2),
              Text(
                '${cals.toStringAsFixed(0)} ккал',
                style: TextStyle(
                  fontSize: 28,
                  fontWeight: FontWeight.bold,
                  color: colors.textMain,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildMacroBars(AppColors colors) {
    final p = widget.product.proteinForPortion(_portionGrams);
    final f = widget.product.fatsForPortion(_portionGrams);
    final c = widget.product.carbsForPortion(_portionGrams);
    final total = p + f + c;

    return Column(
      children: [
        _buildSingleMacroBar('Білки', p, total, const Color(0xFF4CAF50), colors),
        const SizedBox(height: 12),
        _buildSingleMacroBar('Жири', f, total, const Color(0xFFFF9800), colors),
        const SizedBox(height: 12),
        _buildSingleMacroBar('Вуглеводи', c, total, const Color(0xFF2196F3), colors),
      ],
    );
  }

  Widget _buildSingleMacroBar(String label, double value, double total, Color color, AppColors colors) {
    final progress = total > 0 ? (value / total).clamp(0.0, 1.0) : 0.0;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(label, style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: colors.textMain)),
            Text('${value.toStringAsFixed(1)} г', style: TextStyle(fontSize: 13, color: colors.textLight)),
          ],
        ),
        const SizedBox(height: 6),
        ClipRRect(
          borderRadius: BorderRadius.circular(6),
          child: LinearProgressIndicator(
            value: progress,
            minHeight: 10,
            backgroundColor: color.withOpacity(0.15),
            valueColor: AlwaysStoppedAnimation<Color>(color),
          ),
        ),
      ],
    );
  }

  Widget _buildPortionInput(AppColors colors) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: colors.cardBackground,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: colors.divider),
      ),
      child: Row(
        children: [
          Icon(Icons.scale, color: colors.activeElements),
          const SizedBox(width: 12),
          Text('Порція:', style: TextStyle(fontSize: 15, fontWeight: FontWeight.w600, color: colors.textMain)),
          const SizedBox(width: 12),
          SizedBox(
            width: 80,
            child: TextField(
              controller: _portionController,
              keyboardType: TextInputType.number,
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: colors.textMain),
              decoration: InputDecoration(
                isDense: true,
                contentPadding: const EdgeInsets.symmetric(vertical: 8, horizontal: 8),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8),
                  borderSide: BorderSide(color: colors.activeElements),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8),
                  borderSide: BorderSide(color: colors.activeElements, width: 2),
                ),
              ),
              onChanged: (value) {
                final parsed = double.tryParse(value);
                if (parsed != null && parsed > 0) {
                  setState(() => _portionGrams = parsed);
                }
              },
            ),
          ),
          const SizedBox(width: 8),
          Text('г', style: TextStyle(fontSize: 15, color: colors.textLight)),
        ],
      ),
    );
  }

  Widget _buildMealTypeSelector(AppColors colors) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 12),
      decoration: BoxDecoration(
        color: colors.cardBackground,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: colors.divider),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        children: _mealTypes.entries.map((entry) {
          final isSelected = _selectedMealType == entry.key;
          return GestureDetector(
            onTap: () => setState(() => _selectedMealType = entry.key),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
              decoration: BoxDecoration(
                color: isSelected
                    ? colors.activeElements
                    : colors.activeElements.withOpacity(0.08),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Text(
                entry.value,
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: isSelected ? Colors.white : colors.textMain,
                ),
              ),
            ),
          );
        }).toList(),
      ),
    );
  }

  Widget _buildAddButton(AppColors colors) {
    return SizedBox(
      width: double.infinity,
      child: ElevatedButton.icon(
        onPressed: () {
          Navigator.pop(context, {
            'portionGrams': _portionGrams,
            'mealType': _selectedMealType,
          });
        },
        icon: const Icon(Icons.add),
        label: const Text('Додати', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
        style: ElevatedButton.styleFrom(
          backgroundColor: colors.activeElements,
          foregroundColor: Colors.white,
          padding: const EdgeInsets.symmetric(vertical: 16),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          elevation: 2,
        ),
      ),
    );
  }
}
```

- [ ] **Step 2: Verify no analysis errors**

Run: `dart analyze lib/UI/widgets/product_card_sheet.dart`
Expected: No issues found.

- [ ] **Step 3: Commit**

```bash
git add lib/UI/widgets/product_card_sheet.dart
git commit -m "feat: add ProductCardSheet bottom sheet widget"
```

---

### Task 5: BarcodeScannerPage

**Files:**
- Create: `lib/UI/barcode_scanner_page.dart`

- [ ] **Step 1: Create BarcodeScannerPage**

Create `lib/UI/barcode_scanner_page.dart`:

```dart
import 'package:calorie_tracker/constants/app_theme.dart';
import 'package:calorie_tracker/models/food_analysis.dart';
import 'package:calorie_tracker/models/product_info.dart';
import 'package:calorie_tracker/models/scan_history.dart';
import 'package:calorie_tracker/services/barcode_lookup_service.dart';
import 'package:calorie_tracker/services/history_service.dart';
import 'package:calorie_tracker/UI/widgets/product_card_sheet.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:mobile_scanner/mobile_scanner.dart';
import 'package:provider/provider.dart';
import 'package:uuid/uuid.dart';

class BarcodeScannerPage extends StatefulWidget {
  const BarcodeScannerPage({super.key});

  @override
  State<BarcodeScannerPage> createState() => _BarcodeScannerPageState();
}

class _BarcodeScannerPageState extends State<BarcodeScannerPage>
    with SingleTickerProviderStateMixin {
  final MobileScannerController _scannerController = MobileScannerController();
  final BarcodeLookupService _lookupService = BarcodeLookupService();
  final Uuid _uuid = const Uuid();

  late final AnimationController _animationController;
  late final Animation<double> _scanLineAnimation;

  bool _isProcessing = false;
  bool _hasDetected = false;

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 2),
    )..repeat(reverse: true);

    _scanLineAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _animationController, curve: Curves.easeInOut),
    );
  }

  @override
  void dispose() {
    _animationController.dispose();
    _scannerController.dispose();
    _lookupService.dispose();
    super.dispose();
  }

  String _autoDetectMealType() {
    final hour = DateTime.now().hour;
    if (hour < 10) return 'breakfast';
    if (hour < 14) return 'lunch';
    if (hour < 18) return 'dinner';
    return 'dinner';
  }

  Future<void> _onBarcodeDetected(BarcodeCapture capture) async {
    if (_isProcessing || _hasDetected) return;
    final barcode = capture.barcodes.firstOrNull?.rawValue;
    if (barcode == null || barcode.isEmpty) return;

    setState(() {
      _isProcessing = true;
      _hasDetected = true;
    });

    HapticFeedback.mediumImpact();
    _scannerController.stop();
    _animationController.stop();

    final product = await _lookupService.fetchProduct(barcode);

    if (!mounted) return;

    if (product != null) {
      await _showProductSheet(product);
    } else {
      await _showNotFoundDialog();
    }
  }

  Future<void> _showProductSheet(ProductInfo product) async {
    final result = await showModalBottomSheet<Map<String, dynamic>>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => DraggableScrollableSheet(
        initialChildSize: 0.85,
        minChildSize: 0.5,
        maxChildSize: 0.95,
        builder: (_, controller) => ProductCardSheet(
          product: product,
          initialMealType: _autoDetectMealType(),
        ),
      ),
    );

    if (result != null && mounted) {
      final portionGrams = result['portionGrams'] as double;
      final mealType = result['mealType'] as String;

      final scanHistory = ScanHistory(
        id: _uuid.v4(),
        scanDate: DateTime.now(),
        analysis: FoodAnalysis(
          dishName: product.brand != null
              ? '${product.name} (${product.brand})'
              : product.name,
          estimatedServingSize: '${portionGrams.toStringAsFixed(0)} г',
          caloriesKcal: product.caloriesForPortion(portionGrams),
          proteinG: product.proteinForPortion(portionGrams),
          fatsG: product.fatsForPortion(portionGrams),
          carbsG: product.carbsForPortion(portionGrams),
        ),
        mealType: mealType,
      );

      final historyService = context.read<HistoryService>();
      await historyService.addScan(scanHistory);

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('${product.name} додано!'),
            backgroundColor: context.appColors.activeElements,
            behavior: SnackBarBehavior.floating,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          ),
        );
        Navigator.pop(context);
      }
    } else {
      _resetScanner();
    }
  }

  Future<void> _showNotFoundDialog() async {
    final colors = context.appColors;
    final result = await showDialog<String>(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: colors.cardBackground,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Text(
          'Продукт не знайдено',
          style: TextStyle(color: colors.textMain),
        ),
        content: Text(
          'Цього продукту немає в базі даних. Що бажаєте зробити?',
          style: TextStyle(color: colors.textLight),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, 'retry'),
            child: Text('Спробувати ще', style: TextStyle(color: colors.activeElements)),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(context, 'photo'),
            style: ElevatedButton.styleFrom(
              backgroundColor: colors.activeElements,
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            ),
            child: const Text('Сфотографувати'),
          ),
        ],
      ),
    );

    if (!mounted) return;

    if (result == 'photo') {
      Navigator.pop(context, 'use_camera');
    } else {
      _resetScanner();
    }
  }

  void _resetScanner() {
    setState(() {
      _isProcessing = false;
      _hasDetected = false;
    });
    _scannerController.start();
    _animationController.repeat(reverse: true);
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final scanAreaSize = MediaQuery.of(context).size.width * 0.7;

    return Scaffold(
      backgroundColor: Colors.black,
      body: Stack(
        children: [
          // Camera preview
          MobileScanner(
            controller: _scannerController,
            onDetect: _onBarcodeDetected,
          ),

          // Dark overlay with cutout
          _ScannerOverlay(
            scanAreaSize: scanAreaSize,
            borderColor: _hasDetected ? Colors.green : colors.activeElements,
          ),

          // Animated scan line
          if (!_hasDetected)
            AnimatedBuilder(
              animation: _scanLineAnimation,
              builder: (context, _) {
                final screenHeight = MediaQuery.of(context).size.height;
                final top = (screenHeight - scanAreaSize) / 2;
                final lineY = top + _scanLineAnimation.value * scanAreaSize;
                final left = (MediaQuery.of(context).size.width - scanAreaSize) / 2;
                return Positioned(
                  top: lineY,
                  left: left + 4,
                  child: Container(
                    width: scanAreaSize - 8,
                    height: 2,
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: [
                          colors.activeElements.withOpacity(0.0),
                          colors.activeElements,
                          colors.activeElements.withOpacity(0.0),
                        ],
                      ),
                    ),
                  ),
                );
              },
            ),

          // Back button
          Positioned(
            top: MediaQuery.of(context).padding.top + 8,
            left: 8,
            child: IconButton(
              onPressed: () => Navigator.pop(context),
              icon: const Icon(Icons.arrow_back, color: Colors.white, size: 28),
              style: IconButton.styleFrom(
                backgroundColor: Colors.black38,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              ),
            ),
          ),

          // Bottom hint
          Positioned(
            bottom: MediaQuery.of(context).padding.bottom + 40,
            left: 0,
            right: 0,
            child: Center(
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                decoration: BoxDecoration(
                  color: Colors.black54,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  _isProcessing
                      ? 'Шукаю продукт...'
                      : 'Наведіть камеру на штрих-код продукту',
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 15,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
            ),
          ),

          // Loading indicator
          if (_isProcessing)
            Center(
              child: Container(
                padding: const EdgeInsets.all(24),
                decoration: BoxDecoration(
                  color: Colors.black54,
                  borderRadius: BorderRadius.circular(16),
                ),
                child: const CircularProgressIndicator(color: Colors.white),
              ),
            ),
        ],
      ),
    );
  }
}

class _ScannerOverlay extends StatelessWidget {
  final double scanAreaSize;
  final Color borderColor;

  const _ScannerOverlay({
    required this.scanAreaSize,
    required this.borderColor,
  });

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      size: MediaQuery.of(context).size,
      painter: _ScannerOverlayPainter(
        scanAreaSize: scanAreaSize,
        borderColor: borderColor,
      ),
    );
  }
}

class _ScannerOverlayPainter extends CustomPainter {
  final double scanAreaSize;
  final Color borderColor;

  _ScannerOverlayPainter({
    required this.scanAreaSize,
    required this.borderColor,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Rect.fromCenter(
      center: Offset(size.width / 2, size.height / 2),
      width: scanAreaSize,
      height: scanAreaSize,
    );

    // Dark overlay
    final overlayPath = Path()
      ..addRect(Rect.fromLTWH(0, 0, size.width, size.height))
      ..addRRect(RRect.fromRectAndRadius(rect, const Radius.circular(16)))
      ..fillType = PathFillType.evenOdd;

    canvas.drawPath(
      overlayPath,
      Paint()..color = const Color(0x88000000),
    );

    // Corner brackets
    final cornerLength = scanAreaSize * 0.12;
    const cornerWidth = 4.0;
    final paint = Paint()
      ..color = borderColor
      ..strokeWidth = cornerWidth
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;

    final rrect = RRect.fromRectAndRadius(rect, const Radius.circular(16));

    // Top-left corner
    canvas.drawLine(Offset(rrect.left, rrect.top + cornerLength), Offset(rrect.left, rrect.top + 16), paint);
    canvas.drawLine(Offset(rrect.left + 16, rrect.top), Offset(rrect.left + cornerLength, rrect.top), paint);

    // Top-right corner
    canvas.drawLine(Offset(rrect.right, rrect.top + cornerLength), Offset(rrect.right, rrect.top + 16), paint);
    canvas.drawLine(Offset(rrect.right - 16, rrect.top), Offset(rrect.right - cornerLength, rrect.top), paint);

    // Bottom-left corner
    canvas.drawLine(Offset(rrect.left, rrect.bottom - cornerLength), Offset(rrect.left, rrect.bottom - 16), paint);
    canvas.drawLine(Offset(rrect.left + 16, rrect.bottom), Offset(rrect.left + cornerLength, rrect.bottom), paint);

    // Bottom-right corner
    canvas.drawLine(Offset(rrect.right, rrect.bottom - cornerLength), Offset(rrect.right, rrect.bottom - 16), paint);
    canvas.drawLine(Offset(rrect.right - 16, rrect.bottom), Offset(rrect.right - cornerLength, rrect.bottom), paint);
  }

  @override
  bool shouldRepaint(covariant _ScannerOverlayPainter oldDelegate) {
    return oldDelegate.borderColor != borderColor;
  }
}
```

**Note:** `AnimatedBuilder` is the correct Flutter widget name (Flutter 3.9+). If you get an error, use `AnimatedWidget` with a custom builder or simply wrap with `AnimatedBuilder`.

- [ ] **Step 2: Verify no analysis errors**

Run: `dart analyze lib/UI/barcode_scanner_page.dart`
Expected: No issues found. If `AnimatedBuilder` is not recognized, replace with a standard `AnimatedBuilder` pattern from Flutter.

- [ ] **Step 3: Commit**

```bash
git add lib/UI/barcode_scanner_page.dart
git commit -m "feat: add BarcodeScannerPage with animated overlay and product lookup"
```

---

### Task 6: Integrate into FoodAnalyzerPage

**Files:**
- Modify: `lib/UI/food_analyzer_page.dart:11,346-369`

- [ ] **Step 1: Add import for BarcodeScannerPage**

At the top of `lib/UI/food_analyzer_page.dart`, add this import after line 11 (`import 'package:calorie_tracker/UI/voice_input_page.dart';`):

```dart
import 'package:calorie_tracker/UI/barcode_scanner_page.dart';
```

- [ ] **Step 2: Add barcode button to the input row**

In `lib/UI/food_analyzer_page.dart`, find the `Row` widget containing the "Голос" and "Текст" buttons (lines 346-369). Replace the entire `Row(...)` widget with a three-button row:

```dart
              Row(
                children: [
                  Expanded(
                    child: _buildInputButton(
                      icon: Icons.mic,
                      label: 'Голос',
                      onTap: () => Navigator.push(
                        context,
                        MaterialPageRoute(builder: (_) => const VoiceInputPage()),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: _buildInputButton(
                      icon: Icons.qr_code_scanner,
                      label: 'Штрих-код',
                      onTap: () async {
                        final result = await Navigator.push<String>(
                          context,
                          MaterialPageRoute(builder: (_) => const BarcodeScannerPage()),
                        );
                        if (result == 'use_camera') {
                          _pickImage(ImageSource.camera);
                        }
                      },
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: _buildInputButton(
                      icon: Icons.edit_note,
                      label: 'Текст',
                      onTap: () => Navigator.push(
                        context,
                        MaterialPageRoute(builder: (_) => const TextInputPage()),
                      ),
                    ),
                  ),
                ],
              ),
```

- [ ] **Step 3: Verify no analysis errors**

Run: `dart analyze lib/UI/food_analyzer_page.dart`
Expected: No issues found.

- [ ] **Step 4: Commit**

```bash
git add lib/UI/food_analyzer_page.dart
git commit -m "feat: add barcode scanner button to food analyzer page"
```

---

### Task 7: Build and Smoke Test

- [ ] **Step 1: Run full project analysis**

Run: `flutter analyze`
Expected: No issues found.

- [ ] **Step 2: Build Android APK to verify compilation**

Run: `flutter build apk --debug`
Expected: Build succeeds without errors.

- [ ] **Step 3: Commit any fixes if needed**

If any issues were found and fixed in previous steps, commit them:

```bash
git add -A
git commit -m "fix: resolve build issues for barcode scanner feature"
```

---

### Task 8: Manual Testing Checklist

This task is for manual verification on a device/emulator:

- [ ] **Step 1: Verify scanner opens**

Launch app → Food Analyzer → Tap "Штрих-код" → camera preview should appear with animated scan line and corner brackets.

- [ ] **Step 2: Verify barcode detection**

Point camera at a product barcode (e.g., a bottle of water, snack bar). Expected: vibration, loading spinner, product card sheet appears.

- [ ] **Step 3: Verify product card**

Check that the sheet shows: product name, brand, Nutri-Score (if available), calories, macros bars, portion input, meal type selector, "Додати" button.

- [ ] **Step 4: Verify portion recalculation**

Change portion from 100g to 200g. Expected: calories and macros values double.

- [ ] **Step 5: Verify adding to history**

Tap "Додати". Expected: SnackBar confirmation, return to food analyzer, entry visible in history/today page.

- [ ] **Step 6: Verify "not found" flow**

Scan an unusual/fake barcode. Expected: dialog with "Сфотографувати" and "Спробувати ще" options.

- [ ] **Step 7: Verify dark mode**

Toggle dark mode in profile. Re-open scanner and product card. Expected: colors adapt to dark theme.
