import 'package:flutter/material.dart';

import 'relic_colors.dart';

/// Huruf judul: judul layar, nama bagian, nama class, dan angka level.
const titleFont = 'Cinzel';

/// Huruf untuk semua teks lain.
const bodyFont = 'RobotoCondensed';

ThemeData buildAppTheme(Brightness brightness) {
  final c = brightness == Brightness.light
      ? RelicColors.light
      : RelicColors.dark;

  final scheme =
      ColorScheme.fromSeed(
        seedColor: c.accent,
        brightness: brightness,
      ).copyWith(
        primary: c.accent,
        onPrimary: c.panel,
        surface: c.panel,
        onSurface: c.text,
        onSurfaceVariant: c.textSecondary,
        outline: c.gold,
        outlineVariant: c.divider,
        error: c.danger,
      );

  final base = ThemeData(
    colorScheme: scheme,
    fontFamily: bodyFont,
    scaffoldBackgroundColor: c.background,
    extensions: [c],
  );

  // Sudut terpotong, mengikuti bentuk tombol di mockup.
  final buttonShape = BeveledRectangleBorder(
    borderRadius: BorderRadius.circular(10),
    side: BorderSide(color: c.gold),
  );
  const buttonText = TextStyle(
    fontFamily: bodyFont,
    fontSize: 16,
    fontWeight: FontWeight.w700,
  );

  return base.copyWith(
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        backgroundColor: c.button,
        foregroundColor: c.onButton,
        minimumSize: const Size(64, 50),
        shape: buttonShape,
        textStyle: buttonText,
      ),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        minimumSize: const Size(64, 50),
        shape: buttonShape,
        textStyle: buttonText,
      ),
    ),
    dialogTheme: DialogThemeData(
      backgroundColor: c.panel,
      barrierColor: c.barrier,
      elevation: 0,
      shape: BeveledRectangleBorder(
        borderRadius: BorderRadius.circular(14),
        side: BorderSide(color: c.gold, width: 1.6),
      ),
    ),
    bottomSheetTheme: BottomSheetThemeData(
      backgroundColor: c.panel,
      modalBarrierColor: c.barrier,
      elevation: 0,
    ),
    datePickerTheme: DatePickerThemeData(
      backgroundColor: c.panel,
      headerBackgroundColor: c.header,
      headerForegroundColor: c.headerTitle,
      dividerColor: c.gold,
      elevation: 0,
      shape: BeveledRectangleBorder(
        borderRadius: BorderRadius.circular(14),
        side: BorderSide(color: c.gold, width: 1.6),
      ),
      dayShape: WidgetStatePropertyAll(
        BeveledRectangleBorder(borderRadius: BorderRadius.circular(8)),
      ),
    ),
    // Melayang, supaya tombol tambah tidak ikut naik saat pesan muncul.
    snackBarTheme: SnackBarThemeData(
      behavior: SnackBarBehavior.floating,
      backgroundColor: c.text,
      contentTextStyle: TextStyle(fontFamily: bodyFont, color: c.background),
      elevation: 0,
    ),
  );
}
