import 'package:flutter/services.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:material_ui/material_ui.dart';

abstract final class AppColors {
  // Unified Academic Blue & White Palette
  static const primary = Color(0xFF2563EB);
  static const primaryDark = Color(0xFF1D4ED8);
  static const primarySoft = Color(0xFFEFF6FF);

  // Backward-compatible aliases used by auth screens
  static const purple = primary;
  static const deepPurple = primaryDark;
  static const navy = Color(0xFF0F172A);
  static const slate = Color(0xFF475569);
  static const muted = Color(0xFF64748B);
  static const lavender = Color(0xFFF8FAFC);
  static const surfaceTint = primarySoft;
  static const card = Colors.white;
  static const border = Color(0xFFE2E8F0);
  static const hint = Color(0xFF64748B);
  static const teal = Color(0xFF0D9488);
  static const error = Color(0xFFDC2626);
  static const errorBg = Color(0xFFFEE2E2);
  static const success = Color(0xFF15803D);
  static const successBg = Color(0xFFDCFCE7);
  static const warning = Color(0xFFB45309);
  static const warningBg = Color(0xFFFEF3C7);

  // Dark surfaces
  static const darkCanvas = Color(0xFF0B1120);
  static const darkCard = Color(0xFF131C31);
  static const darkSurfaceTint = Color(0xFF1E293B);
  static const darkBorder = Color(0xFF26334D);
  static const darkText = Color(0xFFF1F5F9);
  static const darkSubtext = Color(0xFF94A3B8);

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

class AppPalette {
  const AppPalette({
    required this.isDark,
    required this.canvas,
    required this.card,
    required this.surfaceTint,
    required this.border,
    required this.ink,
    required this.slate,
    required this.muted,
    required this.primary,
    required this.primaryDark,
    required this.primarySoft,
    required this.chipBg,
  });

  final bool isDark;
  final Color canvas;
  final Color card;
  final Color surfaceTint;
  final Color border;
  final Color ink;
  final Color slate;
  final Color muted;
  final Color primary;
  final Color primaryDark;
  final Color primarySoft;
  final Color chipBg;

  static AppPalette of(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    if (isDark) {
      return const AppPalette(
        isDark: true,
        canvas: AppColors.darkCanvas,
        card: AppColors.darkCard,
        surfaceTint: AppColors.darkSurfaceTint,
        border: AppColors.darkBorder,
        ink: AppColors.darkText,
        slate: Color(0xFFCBD5E1),
        muted: AppColors.darkSubtext,
        primary: Color(0xFF60A5FA),
        primaryDark: Color(0xFF3B82F6),
        primarySoft: Color(0xFF172554),
        chipBg: AppColors.darkSurfaceTint,
      );
    }
    return const AppPalette(
      isDark: false,
      canvas: AppColors.lavender,
      card: AppColors.card,
      surfaceTint: AppColors.surfaceTint,
      border: AppColors.border,
      ink: AppColors.navy,
      slate: AppColors.slate,
      muted: AppColors.muted,
      primary: AppColors.primary,
      primaryDark: AppColors.primaryDark,
      primarySoft: AppColors.primarySoft,
      chipBg: Color(0xFFF1F5F9),
    );
  }
}

abstract final class AppSpace {
  static const fieldGap = 10.0;
  static const controlHeight = 44.0;
  static const buttonHeight = 44.0;
  static const radius = 12.0;
  static const cardRadius = 14.0;
  static const pagePadding = 16.0;
}

abstract final class AppTypography {
  static const String fontFamily = 'Plus Jakarta Sans';

  static TextStyle style({
    double fontSize = 13.5,
    FontWeight fontWeight = FontWeight.w400,
    Color? color,
    double? height,
    double? letterSpacing,
  }) => TextStyle(
    fontFamily: fontFamily,
    fontSize: fontSize,
    fontWeight: fontWeight,
    color: color,
    height: height,
    letterSpacing: letterSpacing,
  );
}

abstract final class AppTheme {
  static ThemeData get light => _buildTheme(Brightness.light);
  static ThemeData get dark => _buildTheme(Brightness.dark);

  static ThemeData _buildTheme(Brightness brightness) {
    final isDark = brightness == Brightness.dark;
    final canvas = isDark ? AppColors.darkCanvas : AppColors.lavender;
    final card = isDark ? AppColors.darkCard : AppColors.card;
    final border = isDark ? AppColors.darkBorder : AppColors.border;
    final ink = isDark ? AppColors.darkText : AppColors.navy;
    final slate = isDark ? const Color(0xFFCBD5E1) : AppColors.slate;
    final muted = isDark ? AppColors.darkSubtext : AppColors.muted;
    final primary = isDark ? const Color(0xFF3B82F6) : AppColors.primary;

    return ThemeData(
      useMaterial3: true,
      brightness: brightness,
      scaffoldBackgroundColor: canvas,
      colorScheme: ColorScheme.fromSeed(
        seedColor: AppColors.primary,
        brightness: brightness,
        primary: primary,
        secondary: AppColors.teal,
        surface: card,
        error: AppColors.error,
      ),
      fontFamily: AppTypography.fontFamily,
      visualDensity: VisualDensity.standard,
      textTheme: TextTheme(
        headlineLarge: AppTypography.style(
          fontSize: 22,
          fontWeight: FontWeight.w800,
          height: 1.2,
          letterSpacing: -0.4,
          color: ink,
        ),
        headlineMedium: AppTypography.style(
          fontSize: 20,
          fontWeight: FontWeight.w700,
          height: 1.22,
          letterSpacing: -0.3,
          color: ink,
        ),
        titleLarge: AppTypography.style(
          fontSize: 18,
          fontWeight: FontWeight.w700,
          height: 1.25,
          letterSpacing: -0.2,
          color: ink,
        ),
        titleMedium: AppTypography.style(
          fontSize: 15,
          fontWeight: FontWeight.w700,
          height: 1.3,
          color: ink,
        ),
        titleSmall: AppTypography.style(
          fontSize: 13.5,
          fontWeight: FontWeight.w600,
          height: 1.35,
          color: ink,
        ),
        bodyLarge: AppTypography.style(
          fontSize: 14,
          fontWeight: FontWeight.w400,
          height: 1.45,
          color: ink,
        ),
        bodyMedium: AppTypography.style(
          fontSize: 13,
          fontWeight: FontWeight.w400,
          height: 1.4,
          color: slate,
        ),
        labelLarge: AppTypography.style(
          fontSize: 13,
          fontWeight: FontWeight.w600,
          height: 1.2,
          color: ink,
        ),
        labelMedium: AppTypography.style(
          fontSize: 12,
          fontWeight: FontWeight.w600,
          height: 1.2,
          color: slate,
        ),
        labelSmall: AppTypography.style(
          fontSize: 11,
          fontWeight: FontWeight.w600,
          height: 1.2,
          color: muted,
        ),
      ),
      appBarTheme: AppBarTheme(
        toolbarHeight: 54,
        backgroundColor: canvas,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        titleTextStyle: AppTypography.style(
          fontSize: 17,
          fontWeight: FontWeight.w700,
          letterSpacing: -0.2,
          color: ink,
        ),
        iconTheme: IconThemeData(size: 21, color: ink),
      ),
      listTileTheme: const ListTileThemeData(
        minLeadingWidth: 28,
        horizontalTitleGap: 12,
        minVerticalPadding: 8,
        contentPadding: EdgeInsets.symmetric(horizontal: 14),
      ),
      chipTheme: ChipThemeData(
        labelStyle: AppTypography.style(
          fontSize: 12,
          fontWeight: FontWeight.w600,
          color: ink,
        ),
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: card,
        insetPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
        titleTextStyle: AppTypography.style(
          fontSize: 17,
          fontWeight: FontWeight.w700,
          color: ink,
        ),
        contentTextStyle: AppTypography.style(
          fontSize: 13.5,
          height: 1.45,
          color: slate,
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: primary,
          foregroundColor: Colors.white,
          minimumSize: const Size(64, 44),
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppSpace.radius),
          ),
          textStyle: AppTypography.style(
            fontSize: 13.5,
            fontWeight: FontWeight.w600,
            color: Colors.white,
          ),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: ink,
          minimumSize: const Size(64, 44),
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
          side: BorderSide(color: border, width: 1.2),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppSpace.radius),
          ),
          textStyle: AppTypography.style(
            fontSize: 13.5,
            fontWeight: FontWeight.w600,
            color: ink,
          ),
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          minimumSize: const Size(44, 40),
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
          textStyle: AppTypography.style(
            fontSize: 13,
            fontWeight: FontWeight.w600,
            color: primary,
          ),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        isDense: true,
        filled: true,
        fillColor: card,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 13,
          vertical: 11,
        ),
        hintStyle: AppTypography.style(color: muted, fontSize: 13),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppSpace.radius),
          borderSide: BorderSide(color: border, width: 1.2),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppSpace.radius),
          borderSide: BorderSide(color: border, width: 1.2),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppSpace.radius),
          borderSide: BorderSide(color: primary, width: 1.5),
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
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(5)),
        side: BorderSide(color: border, width: 1.4),
      ),
    );
  }
}

class ThemeController extends ChangeNotifier {
  ThemeController({FlutterSecureStorage? storage})
    : _storage = storage ?? const FlutterSecureStorage();

  final FlutterSecureStorage _storage;
  static const _key = 'studyshare.theme_mode';
  ThemeMode _mode = ThemeMode.light;

  ThemeMode get mode => _mode;

  Future<void> load() async {
    try {
      final raw = await _storage.read(key: _key);
      if (raw != null) {
        _mode = ThemeMode.values.firstWhere(
          (m) => m.name == raw,
          orElse: () => ThemeMode.light,
        );
        notifyListeners();
      }
    } on MissingPluginException {
      // Ignore in headless tests.
    } on PlatformException {
      // Ignore when platform storage is unavailable.
    }
  }

  Future<void> setMode(ThemeMode mode) async {
    if (_mode == mode) return;
    _mode = mode;
    notifyListeners();
    try {
      await _storage.write(key: _key, value: mode.name);
    } on MissingPluginException {
      // Ignore in headless tests.
    } on PlatformException {
      // Ignore when platform storage is unavailable.
    }
  }
}
