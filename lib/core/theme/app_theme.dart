import 'package:material_ui/material_ui.dart';

abstract final class AppColors {
  // Core brand & ink colors (preserved for auth screens + refined palette)
  static const purple = Color(0xFF5B35E5);
  static const deepPurple = Color(0xFF4221B8);
  static const navy = Color(0xFF14123D);
  static const slate = Color(0xFF524E6E);
  static const muted = Color(0xFF7A7696);
  static const lavender = Color(0xFFF6F5FC);
  static const surfaceTint = Color(0xFFF1EEFD);
  static const card = Colors.white;
  static const border = Color(0xFFE6E2F4);
  static const hint = Color(0xFF6B5FA8);
  static const teal = Color(0xFF0D9488);
  static const error = Color(0xFFDC2626);
  static const errorBg = Color(0xFFFFE4E6);
  static const success = Color(0xFF15803D);
  static const successBg = Color(0xFFDCFCE7);
  static const warning = Color(0xFFB45309);
  static const warningBg = Color(0xFFFEF3C7);

  // File type semantic colors
  static const pdfFg = Color(0xFFE11D48);
  static const pdfBg = Color(0xFFFFF1F2);
  static const pptFg = Color(0xFFEA580C);
  static const pptBg = Color(0xFFFFF7ED);
  static const docFg = Color(0xFF2563EB);
  static const docBg = Color(0xFFEFF6FF);
  static const txtFg = Color(0xFF0D9488);
  static const txtBg = Color(0xFFF0FDFA);
}

abstract final class AppSpace {
  static const fieldGap = 9.0;
  static const controlHeight = 46.0;
  static const buttonHeight = 46.0;
  static const radius = 14.0;
  static const cardRadius = 16.0;
  static const pagePadding = 16.0;
}

abstract final class AppTypography {
  static const List<String> fontFallback = [
    'Plus Jakarta Sans',
    'Inter',
    'Roboto',
    'Segoe UI',
    'sans-serif',
  ];

  static TextStyle style({
    double fontSize = 14,
    FontWeight fontWeight = FontWeight.w400,
    Color color = AppColors.navy,
    double? height,
    double? letterSpacing,
  }) => TextStyle(
    fontFamilyFallback: fontFallback,
    fontSize: fontSize,
    fontWeight: fontWeight,
    color: color,
    height: height,
    letterSpacing: letterSpacing,
  );
}

abstract final class AppTheme {
  static ThemeData get light => ThemeData(
    useMaterial3: true,
    scaffoldBackgroundColor: AppColors.lavender,
    colorScheme: ColorScheme.fromSeed(
      seedColor: AppColors.purple,
      primary: AppColors.purple,
      secondary: AppColors.teal,
      surface: Colors.white,
      error: AppColors.error,
    ),
    fontFamily: 'Plus Jakarta Sans',
    visualDensity: VisualDensity.standard,
    textTheme: TextTheme(
      headlineLarge: AppTypography.style(
        fontSize: 26,
        fontWeight: FontWeight.w800,
        height: 1.15,
        letterSpacing: -0.5,
      ),
      headlineMedium: AppTypography.style(
        fontSize: 22,
        fontWeight: FontWeight.w800,
        height: 1.2,
        letterSpacing: -0.4,
      ),
      titleLarge: AppTypography.style(
        fontSize: 20,
        fontWeight: FontWeight.w700,
        height: 1.25,
        letterSpacing: -0.3,
      ),
      titleMedium: AppTypography.style(
        fontSize: 16,
        fontWeight: FontWeight.w700,
        height: 1.3,
        letterSpacing: -0.1,
      ),
      titleSmall: AppTypography.style(
        fontSize: 14,
        fontWeight: FontWeight.w600,
        height: 1.35,
      ),
      bodyLarge: AppTypography.style(
        fontSize: 14,
        fontWeight: FontWeight.w400,
        height: 1.45,
        color: AppColors.navy,
      ),
      bodyMedium: AppTypography.style(
        fontSize: 13,
        fontWeight: FontWeight.w400,
        height: 1.4,
        color: AppColors.slate,
      ),
      labelLarge: AppTypography.style(
        fontSize: 13,
        fontWeight: FontWeight.w600,
        height: 1.2,
      ),
      labelMedium: AppTypography.style(
        fontSize: 12,
        fontWeight: FontWeight.w600,
        height: 1.2,
        color: AppColors.slate,
      ),
      labelSmall: AppTypography.style(
        fontSize: 11,
        fontWeight: FontWeight.w600,
        height: 1.2,
        color: AppColors.muted,
      ),
    ),
    appBarTheme: AppBarTheme(
      toolbarHeight: 56,
      backgroundColor: AppColors.lavender,
      surfaceTintColor: Colors.transparent,
      elevation: 0,
      titleTextStyle: AppTypography.style(
        fontSize: 18,
        fontWeight: FontWeight.w700,
        letterSpacing: -0.2,
      ),
      iconTheme: const IconThemeData(size: 22, color: AppColors.navy),
    ),
    listTileTheme: const ListTileThemeData(
      minLeadingWidth: 32,
      horizontalTitleGap: 12,
      minVerticalPadding: 8,
      contentPadding: EdgeInsets.symmetric(horizontal: 14),
    ),
    chipTheme: ChipThemeData(
      labelStyle: AppTypography.style(
        fontSize: 12,
        fontWeight: FontWeight.w600,
        color: AppColors.navy,
      ),
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
    ),
    dialogTheme: DialogThemeData(
      backgroundColor: Colors.white,
      insetPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      titleTextStyle: AppTypography.style(
        fontSize: 18,
        fontWeight: FontWeight.w700,
      ),
      contentTextStyle: AppTypography.style(
        fontSize: 14,
        height: 1.45,
        color: AppColors.slate,
      ),
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        backgroundColor: AppColors.purple,
        foregroundColor: Colors.white,
        minimumSize: const Size(64, 46),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
        textStyle: AppTypography.style(
          fontSize: 14,
          fontWeight: FontWeight.w600,
          color: Colors.white,
        ),
      ),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        foregroundColor: AppColors.navy,
        minimumSize: const Size(64, 46),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
        side: const BorderSide(color: AppColors.border, width: 1.2),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
        textStyle: AppTypography.style(
          fontSize: 14,
          fontWeight: FontWeight.w600,
        ),
      ),
    ),
    textButtonTheme: TextButtonThemeData(
      style: TextButton.styleFrom(
        minimumSize: const Size(48, 44),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        textStyle: AppTypography.style(
          fontSize: 13,
          fontWeight: FontWeight.w600,
          color: AppColors.purple,
        ),
      ),
    ),
    inputDecorationTheme: InputDecorationTheme(
      isDense: true,
      filled: true,
      fillColor: Colors.white,
      contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      hintStyle: AppTypography.style(
        color: AppColors.muted,
        fontSize: 13.5,
      ),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(AppSpace.radius),
        borderSide: const BorderSide(color: AppColors.border, width: 1.2),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(AppSpace.radius),
        borderSide: const BorderSide(color: AppColors.border, width: 1.2),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(AppSpace.radius),
        borderSide: const BorderSide(color: AppColors.purple, width: 1.5),
      ),
      errorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(AppSpace.radius),
        borderSide: const BorderSide(color: AppColors.error, width: 1.3),
      ),
      focusedErrorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(AppSpace.radius),
        borderSide: const BorderSide(color: AppColors.error, width: 1.5),
      ),
    ),
    checkboxTheme: CheckboxThemeData(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(6)),
      side: const BorderSide(color: AppColors.border, width: 1.4),
    ),
  );
}
