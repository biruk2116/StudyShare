import 'package:material_ui/material_ui.dart';

abstract final class AppColors {
  static const purple = Color(0xFF6425E8);
  static const navy = Color(0xFF17134F);
  static const lavender = Color(0xFFF6F3FF);
  static const border = Color(0xFFE5DDF8);
  static const hint = Color(0xFF6B5FA8);
  static const teal = Color(0xFF4FB8C9);
  static const error = Color(0xFFE5484D);
}

abstract final class AppSpace {
  static const fieldGap = 9.0;
  static const controlHeight = 44.0;
  static const buttonHeight = 44.0;
  static const radius = 13.0;
}

abstract final class AppTheme {
  static ThemeData get light => ThemeData(
    useMaterial3: true,
    scaffoldBackgroundColor: Colors.white,
    colorScheme: ColorScheme.fromSeed(
      seedColor: AppColors.purple,
      primary: AppColors.purple,
      surface: Colors.white,
      error: AppColors.error,
    ),
    fontFamily: 'Roboto',
    visualDensity: VisualDensity.standard,
    textTheme: const TextTheme(
      headlineMedium: TextStyle(
        fontSize: 22,
        fontWeight: FontWeight.w700,
        color: AppColors.navy,
      ),
      titleLarge: TextStyle(
        fontSize: 21,
        fontWeight: FontWeight.w700,
        color: AppColors.navy,
      ),
      titleMedium: TextStyle(
        fontSize: 15,
        fontWeight: FontWeight.w600,
        color: AppColors.navy,
      ),
      bodyLarge: TextStyle(fontSize: 14, color: AppColors.navy),
      bodyMedium: TextStyle(fontSize: 12, color: AppColors.navy),
    ),
    appBarTheme: const AppBarTheme(
      toolbarHeight: 52,
      titleTextStyle: TextStyle(
        fontSize: 17,
        fontWeight: FontWeight.w700,
        color: AppColors.navy,
      ),
      iconTheme: IconThemeData(size: 20, color: AppColors.navy),
    ),
    listTileTheme: const ListTileThemeData(
      dense: true,
      minLeadingWidth: 32,
      horizontalTitleGap: 10,
      minVerticalPadding: 6,
      contentPadding: EdgeInsets.symmetric(horizontal: 12),
    ),
    chipTheme: ChipThemeData(
      labelStyle: const TextStyle(fontSize: 12, color: AppColors.navy),
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 1),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
    ),
    dialogTheme: DialogThemeData(
      backgroundColor: Colors.white,
      insetPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      titleTextStyle: const TextStyle(
        fontSize: 17,
        fontWeight: FontWeight.w700,
        color: AppColors.navy,
      ),
      contentTextStyle: const TextStyle(
        fontSize: 13,
        color: AppColors.navy,
        height: 1.35,
      ),
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        minimumSize: const Size(64, 44),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 9),
        textStyle: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
      ),
    ),
    textButtonTheme: TextButtonThemeData(
      style: TextButton.styleFrom(
        minimumSize: const Size(48, 44),
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
        textStyle: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600),
        tapTargetSize: MaterialTapTargetSize.padded,
      ),
    ),
    inputDecorationTheme: InputDecorationTheme(
      isDense: true,
      filled: true,
      fillColor: const Color(0xF2FFFFFF),
      contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      hintStyle: const TextStyle(color: AppColors.hint, fontSize: 13),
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
