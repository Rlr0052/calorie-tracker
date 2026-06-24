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
    if (hour < 18) return 'snack';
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
          scrollController: controller,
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
                          colors.activeElements.withValues(alpha: 0.0),
                          colors.activeElements,
                          colors.activeElements.withValues(alpha: 0.0),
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
