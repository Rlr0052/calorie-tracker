import 'package:calorie_tracker/constants/app_theme.dart';
import 'package:calorie_tracker/services/auth_service.dart';
import 'package:calorie_tracker/services/auth_state_provider.dart';
import 'package:calorie_tracker/services/theme_provider.dart';
import 'package:calorie_tracker/UI/daily_goals_page.dart';
import 'package:calorie_tracker/UI/history_page.dart';
import 'package:calorie_tracker/UI/personal_data_page.dart';
import 'package:calorie_tracker/UI/statistics_page.dart';
import 'package:calorie_tracker/UI/widgets/custom_app_bar.dart';
import 'package:flutter/material.dart';
import 'package:iconsax_plus/iconsax_plus.dart';
import 'package:provider/provider.dart';

class ProfilePage extends StatelessWidget {
  const ProfilePage({super.key});

  Widget _buildProfileCard({
    required BuildContext context,
    required IconData icon,
    required String title,
    required String subtitle,
    required VoidCallback onTap,
    Color? iconColor,
    Widget? trailing,
  }) {
    final colors = context.appColors;
    final effectiveIconColor = iconColor ?? colors.activeElements;

    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
      elevation: 0,
      color: colors.cardBackground,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(
          color: colors.activeElements.withValues(alpha: 0.2),
          width: 1,
        ),
      ),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Row(
            children: [
              Container(
                width: 56,
                height: 56,
                decoration: BoxDecoration(
                  color: effectiveIconColor.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(icon, color: effectiveIconColor, size: 28),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: colors.textMain,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      subtitle,
                      style: TextStyle(fontSize: 14, color: colors.textLight),
                    ),
                  ],
                ),
              ),
              trailing ??
                  Icon(
                    IconsaxPlusLinear.arrow_right_3,
                    color: colors.textLight,
                    size: 20,
                  ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _signOut(BuildContext context) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Вийти з акаунту?'),
        content: const Text('Ви впевнені, що хочете вийти?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Скасувати'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            style: TextButton.styleFrom(foregroundColor: Colors.red),
            child: const Text('Вийти'),
          ),
        ],
      ),
    );

    if (confirmed == true && context.mounted) {
      await context.read<AuthService>().signOut();
    }
  }

  @override
  Widget build(BuildContext context) {
    final authState = context.watch<AuthStateProvider>();
    final themeProvider = context.watch<ThemeProvider>();
    final colors = context.appColors;
    final userEmail = authState.user?.email ?? '';

    return Scaffold(
      backgroundColor: colors.background,
      appBar: const CustomAppBar(title: 'Профіль'),
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 20),

            if (userEmail.isNotEmpty)
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: Card(
                  elevation: 0,
                  color: colors.cardBackground,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                    side: BorderSide(
                      color: colors.activeElements.withValues(alpha: 0.2),
                      width: 1,
                    ),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.all(20),
                    child: Row(
                      children: [
                        Container(
                          width: 56,
                          height: 56,
                          decoration: BoxDecoration(
                            gradient: LinearGradient(
                              colors: [
                                colors.activeElements,
                                colors.activeBlue,
                              ],
                            ),
                            shape: BoxShape.circle,
                          ),
                          child: Center(
                            child: Text(
                              userEmail[0].toUpperCase(),
                              style: const TextStyle(
                                fontSize: 24,
                                fontWeight: FontWeight.bold,
                                color: Colors.white,
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 16),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Ваш акаунт',
                                style: TextStyle(
                                  fontSize: 12,
                                  color: colors.textLight,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                userEmail,
                                style: TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.w600,
                                  color: colors.textMain,
                                ),
                                overflow: TextOverflow.ellipsis,
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            const SizedBox(height: 8),

            _buildProfileCard(
              context: context,
              icon: IconsaxPlusBold.profile_circle,
              title: 'Мої особисті дані',
              subtitle: 'Вік, зріст та вага',
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => const PersonalDataPage(),
                  ),
                );
              },
            ),

            _buildProfileCard(
              context: context,
              icon: IconsaxPlusBold.menu_board,
              title: 'Історія сканувань',
              subtitle: 'Всі попередні аналізи їжі',
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (context) => const HistoryPage()),
                );
              },
            ),

            _buildProfileCard(
              context: context,
              icon: IconsaxPlusBold.diagram,
              title: 'Статистика',
              subtitle: 'Графіки та аналітика харчування',
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => const StatisticsPage(),
                  ),
                );
              },
            ),

            _buildProfileCard(
              context: context,
              icon: IconsaxPlusBold.chart,
              title: 'Щоденні цілі КБЖВ',
              subtitle: 'Калорії, білки, жири, вуглеводи',
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => const DailyGoalsPage(),
                  ),
                );
              },
            ),

            // Перемикач теми
            _buildProfileCard(
              context: context,
              icon: themeProvider.isDark
                  ? IconsaxPlusBold.moon
                  : IconsaxPlusBold.sun_1,
              title: 'Темна тема',
              subtitle: themeProvider.isDark ? 'Увімкнено' : 'Вимкнено',
              onTap: () => themeProvider.toggleTheme(),
              trailing: Switch(
                value: themeProvider.isDark,
                onChanged: (_) => themeProvider.toggleTheme(),
                activeThumbColor: colors.activeElements,
              ),
            ),

            _buildProfileCard(
              context: context,
              icon: IconsaxPlusBold.logout,
              title: 'Вийти',
              subtitle: 'Вийти з акаунту',
              iconColor: Colors.red,
              onTap: () => _signOut(context),
            ),
          ],
        ),
      ),
    );
  }
}
