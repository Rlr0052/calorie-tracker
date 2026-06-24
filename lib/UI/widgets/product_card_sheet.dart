import 'package:calorie_tracker/constants/app_theme.dart';
import 'package:calorie_tracker/models/product_info.dart';
import 'package:flutter/material.dart';

class ProductCardSheet extends StatefulWidget {
  final ProductInfo product;
  final String initialMealType;
  final ScrollController? scrollController;

  const ProductCardSheet({
    super.key,
    required this.product,
    required this.initialMealType,
    this.scrollController,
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
          controller: widget.scrollController,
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
                    color: colors.textLight.withValues(alpha: 0.3),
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
              ? Image.network(
                  product.imageUrl!,
                  width: 80,
                  height: 80,
                  fit: BoxFit.cover,
                  errorBuilder: (_, __, ___) => _buildImagePlaceholder(colors),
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
        color: colors.activeBlue.withValues(alpha: 0.1),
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
            const Color(0xFFFF6B35).withValues(alpha: 0.15),
            const Color(0xFFFF8E53).withValues(alpha: 0.1),
          ],
        ),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: const Color(0xFFFF6B35).withValues(alpha: 0.3),
          width: 1.5,
        ),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: const Color(0xFFFF6B35).withValues(alpha: 0.2),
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
            backgroundColor: color.withValues(alpha: 0.15),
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
                    : colors.activeElements.withValues(alpha: 0.08),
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
