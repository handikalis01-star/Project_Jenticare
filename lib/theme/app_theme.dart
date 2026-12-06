import 'package:flutter/material.dart';

/// Palet dan tema global aplikasi agar tampilan konsisten di seluruh halaman.
class AppTheme {
  AppTheme._();

  static const Color benih = Color(0xFF15803D);
  static const Color hijauTerang = Color(0xFF22C55E);
  static const Color hijauGelap = Color(0xFF0F5132);
  static const Color merah = Color(0xFFDC2626);
  static const Color kuning = Color(0xFFD97706);

  static const Color _latarTerang = Color(0xFFF5F7F6);
  static const Color _kartuTerang = Color(0xFFFFFFFF);
  static const Color _garisTerang = Color(0xFFE4E9E6);

  static const Color _latarGelap = Color(0xFF0E1512);
  static const Color _kartuGelap = Color(0xFF161E1A);
  static const Color _garisGelap = Color(0xFF2A3730);

  static ThemeData get terang => _bangun(Brightness.light);
  static ThemeData get gelap => _bangun(Brightness.dark);

  static ThemeData _bangun(Brightness brightness) {
    final bool isGelap = brightness == Brightness.dark;
    final skema = ColorScheme.fromSeed(
      seedColor: benih,
      brightness: brightness,
    );

    final Color latar = isGelap ? _latarGelap : _latarTerang;
    final Color kartu = isGelap ? _kartuGelap : _kartuTerang;
    final Color garis = isGelap ? _garisGelap : _garisTerang;
    final Color isian = isGelap ? const Color(0xFF121A16) : Colors.white;

    final dasar = ThemeData(useMaterial3: true, colorScheme: skema);
    final teks = dasar.textTheme.apply(
      bodyColor: skema.onSurface,
      displayColor: skema.onSurface,
    );

    return dasar.copyWith(
      scaffoldBackgroundColor: latar,
      canvasColor: latar,
      textTheme: teks.copyWith(
        headlineSmall: teks.headlineSmall?.copyWith(
          fontWeight: FontWeight.w700,
          letterSpacing: -0.6,
        ),
        titleLarge: teks.titleLarge?.copyWith(
          fontWeight: FontWeight.w700,
          letterSpacing: -0.3,
        ),
        titleMedium: teks.titleMedium?.copyWith(fontWeight: FontWeight.w600),
        titleSmall: teks.titleSmall?.copyWith(fontWeight: FontWeight.w600),
        bodyMedium: teks.bodyMedium?.copyWith(height: 1.45),
        labelLarge: teks.labelLarge?.copyWith(fontWeight: FontWeight.w600),
      ),
      appBarTheme: AppBarTheme(
        backgroundColor: kartu,
        foregroundColor: skema.onSurface,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        scrolledUnderElevation: 0.5,
        centerTitle: false,
        titleTextStyle: teks.titleLarge?.copyWith(
          fontWeight: FontWeight.w700,
          fontSize: 20,
          color: skema.onSurface,
        ),
      ),
      cardTheme: CardThemeData(
        color: kartu,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        margin: EdgeInsets.zero,
        clipBehavior: Clip.antiAlias,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: BorderSide(color: garis),
        ),
      ),
      dividerTheme: DividerThemeData(color: garis, thickness: 1, space: 1),
      iconTheme: IconThemeData(color: skema.onSurfaceVariant),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: isian,
        isDense: false,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 16,
          vertical: 16,
        ),
        hintStyle: TextStyle(color: skema.onSurfaceVariant),
        labelStyle: TextStyle(color: skema.onSurfaceVariant),
        prefixIconColor: skema.onSurfaceVariant,
        suffixIconColor: skema.onSurfaceVariant,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: garis),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: garis),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: skema.primary, width: 1.6),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: skema.error),
        ),
        focusedErrorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: skema.error, width: 1.6),
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: skema.primary,
          foregroundColor: skema.onPrimary,
          minimumSize: const Size(0, 48),
          padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 14),
          textStyle: teks.labelLarge,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: skema.onSurface,
          minimumSize: const Size(0, 46),
          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
          side: BorderSide(color: garis),
          textStyle: teks.labelLarge,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: skema.primary,
          textStyle: teks.labelLarge,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(10),
          ),
        ),
      ),
      floatingActionButtonTheme: FloatingActionButtonThemeData(
        backgroundColor: skema.primary,
        foregroundColor: skema.onPrimary,
        elevation: 2,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: kartu,
        surfaceTintColor: Colors.transparent,
        indicatorColor: skema.primaryContainer,
        elevation: 0,
        height: 68,
        labelTextStyle: WidgetStateProperty.resolveWith(
          (states) => teks.labelMedium?.copyWith(
            fontWeight: states.contains(WidgetState.selected)
                ? FontWeight.w700
                : FontWeight.w500,
            color: states.contains(WidgetState.selected)
                ? skema.onSurface
                : skema.onSurfaceVariant,
          ),
        ),
      ),
      chipTheme: ChipThemeData(
        backgroundColor: isGelap
            ? const Color(0xFF1C2621)
            : const Color(0xFFF0F4F1),
        selectedColor: skema.primaryContainer,
        side: BorderSide(color: garis),
        labelStyle: teks.labelMedium,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(999)),
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: kartu,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      ),
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        backgroundColor: isGelap
            ? const Color(0xFF22302A)
            : const Color(0xFF1F2A24),
        contentTextStyle: const TextStyle(color: Colors.white),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
      tooltipTheme: TooltipThemeData(
        decoration: BoxDecoration(
          color: skema.inverseSurface,
          borderRadius: BorderRadius.circular(8),
        ),
        textStyle: TextStyle(color: skema.onInverseSurface, fontSize: 12),
      ),
      progressIndicatorTheme: ProgressIndicatorThemeData(
        linearTrackColor: garis,
        color: skema.primary,
      ),
    );
  }
}
