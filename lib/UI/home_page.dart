import 'package:calorie_tracker/UI/food_analyzer_page.dart';
import 'package:calorie_tracker/UI/profile_page.dart';
import 'package:calorie_tracker/UI/today_page.dart';
import 'package:calorie_tracker/constants/app_theme.dart';
import 'package:calorie_tracker/navigation_controller.dart';
import 'package:flutter/material.dart';
import 'package:iconsax_plus/iconsax_plus.dart';
import 'package:provider/provider.dart';

class HomePage extends StatelessWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context) {
    final navController = context.watch<NavigationController>();
    final colors = context.appColors;

    return Scaffold(
      bottomNavigationBar: SafeArea(
        child: Container(
          decoration: BoxDecoration(
            color: colors.background,
            border: Border(top: BorderSide(color: colors.activeElements, width: 2)),
          ),
          padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 10),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              _buildNavButton(
                icon: navController.selectedIndex == 0
                    ? IconsaxPlusBold.home_2
                    : IconsaxPlusLinear.home_2,
                isSelected: navController.selectedIndex == 0,
                onTap: () => navController.goToPage(0),
                colors: colors,
              ),
              _buildCenterCameraButton(
                isSelected: navController.selectedIndex == 1,
                onTap: () => navController.goToPage(1),
                colors: colors,
              ),
              _buildNavButton(
                icon: navController.selectedIndex == 2
                    ? IconsaxPlusBold.profile
                    : IconsaxPlusLinear.profile,
                isSelected: navController.selectedIndex == 2,
                onTap: () => navController.goToPage(2),
                colors: colors,
              ),
            ],
          ),
        ),
      ),
      body: const [
        TodayPage(),
        FoodAnalyzerScreen(),
        ProfilePage(),
      ][navController.selectedIndex],
    );
  }

  Widget _buildNavButton({
    required IconData icon,
    required bool isSelected,
    required VoidCallback onTap,
    required AppColors colors,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
        decoration: BoxDecoration(
          color: isSelected ? colors.navBarBackground : Colors.transparent,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Icon(
          icon,
          color: isSelected ? colors.activeElements : colors.textMain,
          size: 24,
        ),
      ),
    );
  }

  Widget _buildCenterCameraButton({
    required bool isSelected,
    required VoidCallback onTap,
    required AppColors colors,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 64,
        height: 64,
        decoration: BoxDecoration(
          color: isSelected ? colors.activeElements : colors.activeBlue,
          shape: BoxShape.circle,
          boxShadow: [
            BoxShadow(
              color: colors.activeElements.withValues(alpha: 0.3),
              blurRadius: 12,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: const Icon(Icons.camera_alt, color: Colors.white, size: 32),
      ),
    );
  }
}
