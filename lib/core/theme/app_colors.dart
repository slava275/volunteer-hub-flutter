import 'package:flutter/material.dart';

class AppColors {
  AppColors._();

  static const Color background = Color(0xFFF2FAFB);
  static const Color sideMenu = Color(0xFFEEF7F8);
  static const Color surface = Colors.white;

  static const Color darkBackground = Color(0xFF0F1618);
  static const Color darkSideMenu = Color(0xFF151F22);
  static const Color darkSurface = Color(0xFF1B272A);
  static const Color darkFieldFill = Color(0xFF233236);

  static const Color primary = Color(0xFF004F58);
  static const Color primaryLight = Color(0xFF006874);
  static const Color tonal = Color(0xFFCDE7EC);
  static const Color fieldFill = Color(0xFFE8F4F5);

  static const Color textPrimary = Color(0xFF161D1E);
  static const Color textSecondary = Color(0xFF3F484A);
  static const Color textMuted = Color(0xFF6F797B);

  static const Color darkTextPrimary = Color(0xFFE6F0F2);
  static const Color darkTextSecondary = Color(0xFFB3C3C6);

  static const Color error = Color(0xFFBA1A1A);
  static const Color errorContainer = Color(0xFFFFDAD6);
  static const Color errorField = Color(0xFFFFEDEA);

  static const Color chipCyan = Color(0xFFA2EEFF);
  static const Color chipGrey = Color(0xFFE3E9EA);
  static const Color success = Color(0xFFB7F0C4);
  static const Color successText = Color(0xFF0B5A2A);
  static const Color warning = Color(0xFF9A6F00);

  static bool isDark(BuildContext context) =>
      Theme.of(context).brightness == Brightness.dark;

  static Color backgroundOf(BuildContext context) =>
      isDark(context) ? darkBackground : background;

  static Color sideMenuOf(BuildContext context) =>
      isDark(context) ? darkSideMenu : sideMenu;

  static Color surfaceOf(BuildContext context) =>
      isDark(context) ? darkSurface : surface;

  static Color fieldFillOf(BuildContext context) =>
      isDark(context) ? darkFieldFill : fieldFill;

  static Color textPrimaryOf(BuildContext context) =>
      isDark(context) ? darkTextPrimary : textPrimary;

  static Color textSecondaryOf(BuildContext context) =>
      isDark(context) ? darkTextSecondary : textSecondary;
}
