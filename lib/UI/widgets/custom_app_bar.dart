import 'package:calorie_tracker/constants/app_theme.dart';
import 'package:flutter/material.dart';

class CustomAppBar extends StatelessWidget implements PreferredSizeWidget {
  final String title;
  final List<Widget>? actions;
  final bool showBottomLine;

  const CustomAppBar({
    super.key,
    required this.title,
    this.actions,
    this.showBottomLine = false,
  });

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;

    return AppBar(
      title: Text(
        title,
        style: TextStyle(
          fontWeight: FontWeight.bold,
          color: colors.textMain,
        ),
      ),
      backgroundColor: colors.cardBackground,
      elevation: 0,
      iconTheme: IconThemeData(color: colors.textMain),
      centerTitle: true,
      actions: actions,
      bottom: showBottomLine
          ? PreferredSize(
              preferredSize: const Size.fromHeight(1),
              child: Container(
                height: 1,
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [
                      Colors.transparent,
                      colors.activeBlue.withValues(alpha: 0.3),
                      Colors.transparent,
                    ],
                  ),
                ),
              ),
            )
          : null,
    );
  }

  @override
  Size get preferredSize =>
      Size.fromHeight(showBottomLine ? kToolbarHeight + 1 : kToolbarHeight);
}
