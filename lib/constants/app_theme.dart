import 'package:flutter/material.dart';

class AppColors {
  final Color background;
  final Color cardBackground;
  final Color navBarBackground;
  final Color activeBlue;
  final Color activeElements;
  final Color iconsColor;
  final Color textMain;
  final Color textLight;
  final Color textWhite;
  final Color successGreen;
  final Color divider;

  const AppColors({
    required this.background,
    required this.cardBackground,
    required this.navBarBackground,
    required this.activeBlue,
    required this.activeElements,
    required this.iconsColor,
    required this.textMain,
    required this.textLight,
    required this.textWhite,
    required this.successGreen,
    required this.divider,
  });

  static const light = AppColors(
    background: Color(0xffF9FAFB),
    cardBackground: Colors.white,
    navBarBackground: Color(0xffDDF0F9),
    activeBlue: Color(0xffAFDDFF),
    activeElements: Color(0xff008DD2),
    iconsColor: Color(0xff84CBEE),
    textMain: Color(0xff2B3952),
    textLight: Color(0xffB9BCC2),
    textWhite: Color(0xffFBFDFF),
    successGreen: Color(0xff0C9409),
    divider: Color(0xFFE0E0E0),
  );

  static const dark = AppColors(
    background: Color(0xFF121212),
    cardBackground: Color(0xFF1E1E1E),
    navBarBackground: Color(0xFF1A2A3A),
    activeBlue: Color(0xFF1A5276),
    activeElements: Color(0xFF29ABE2),
    iconsColor: Color(0xFF5DADE2),
    textMain: Color(0xFFE0E0E0),
    textLight: Color(0xFF9E9E9E),
    textWhite: Color(0xFFFFFFFF),
    successGreen: Color(0xFF4CAF50),
    divider: Color(0xFF333333),
  );
}

class AppColorsExtension extends ThemeExtension<AppColorsExtension> {
  final AppColors colors;

  const AppColorsExtension({required this.colors});

  @override
  AppColorsExtension copyWith({AppColors? colors}) {
    return AppColorsExtension(colors: colors ?? this.colors);
  }

  @override
  AppColorsExtension lerp(covariant ThemeExtension<AppColorsExtension>? other, double t) {
    return this;
  }
}

extension AppColorsX on BuildContext {
  AppColors get appColors =>
      Theme.of(this).extension<AppColorsExtension>()?.colors ?? AppColors.light;
}

ThemeData buildLightTheme() {
  const colors = AppColors.light;
  return ThemeData(
    brightness: Brightness.light,
    scaffoldBackgroundColor: colors.background,
    appBarTheme: AppBarTheme(
      backgroundColor: colors.background,
      foregroundColor: colors.textMain,
      elevation: 0,
    ),
    fontFamily: 'NotoSans',
    extensions: const [AppColorsExtension(colors: AppColors.light)],
  );
}

ThemeData buildDarkTheme() {
  const colors = AppColors.dark;
  return ThemeData(
    brightness: Brightness.dark,
    scaffoldBackgroundColor: colors.background,
    appBarTheme: AppBarTheme(
      backgroundColor: colors.background,
      foregroundColor: colors.textMain,
      elevation: 0,
    ),
    fontFamily: 'NotoSans',
    extensions: const [AppColorsExtension(colors: AppColors.dark)],
  );
}
