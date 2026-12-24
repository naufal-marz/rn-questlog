import 'package:flutter/material.dart';

/// Warna khusus Relik Kuno. Sumber: docs/rancangan-aplikasi/tema-ui.md.
///
/// Disimpan sebagai [ThemeExtension] supaya ikut berubah bertahap saat tema
/// berganti. Jangan menulis kode warna langsung di layar.
@immutable
class RelicColors extends ThemeExtension<RelicColors> {
  const RelicColors({
    required this.background,
    required this.panel,
    required this.text,
    required this.textSecondary,
    required this.gold,
    required this.goldTitle,
    required this.goldPale,
    required this.divider,
    required this.accent,
    required this.accentSoft,
    required this.glow,
    required this.danger,
    required this.header,
    required this.headerTitle,
  });

  final Color background;
  final Color panel;
  final Color text;
  final Color textSecondary;
  final Color gold;
  final Color goldTitle;
  final Color goldPale;
  final Color divider;
  final Color accent;
  final Color accentSoft;
  final Color glow;
  final Color danger;
  final Color header;
  final Color headerTitle;

  static const light = RelicColors(
    background: Color(0xFFF6F3EB),
    panel: Color(0xFFFFFEFA),
    text: Color(0xFF363B40),
    textSecondary: Color(0xFF6C6F75),
    gold: Color(0xFFB79C5E),
    goldTitle: Color(0xFF866A30),
    goldPale: Color(0xFFE6DBBF),
    divider: Color(0xFFE9E3D4),
    accent: Color(0xFF3A78A6),
    accentSoft: Color(0xFF7DBCDF),
    glow: Color(0xFFDCEDF6),
    danger: Color(0xFFB2493F),
    header: Color(0xFF457C9E),
    headerTitle: Color(0xFFFFFDF5),
  );

  static const dark = RelicColors(
    background: Color(0xFF2A312F),
    panel: Color(0xFF353D3A),
    text: Color(0xFFF0ECE1),
    textSecondary: Color(0xFFBBBCB1),
    gold: Color(0xFFAE945F),
    goldTitle: Color(0xFFDFC78F),
    goldPale: Color(0xFF5A594B),
    divider: Color(0xFF48514D),
    accent: Color(0xFF62CBAE),
    accentSoft: Color(0xFFA9EAD7),
    glow: Color(0xFF2B5148),
    danger: Color(0xFFF59A86),
    header: Color(0xFF2F6154),
    headerTitle: Color(0xFFF6F2E6),
  );

  @override
  RelicColors copyWith() => this;

  @override
  RelicColors lerp(RelicColors? other, double t) {
    if (other == null) return this;
    Color mix(Color a, Color b) => Color.lerp(a, b, t)!;
    return RelicColors(
      background: mix(background, other.background),
      panel: mix(panel, other.panel),
      text: mix(text, other.text),
      textSecondary: mix(textSecondary, other.textSecondary),
      gold: mix(gold, other.gold),
      goldTitle: mix(goldTitle, other.goldTitle),
      goldPale: mix(goldPale, other.goldPale),
      divider: mix(divider, other.divider),
      accent: mix(accent, other.accent),
      accentSoft: mix(accentSoft, other.accentSoft),
      glow: mix(glow, other.glow),
      danger: mix(danger, other.danger),
      header: mix(header, other.header),
      headerTitle: mix(headerTitle, other.headerTitle),
    );
  }
}

extension RelicColorsContext on BuildContext {
  RelicColors get relic => Theme.of(this).extension<RelicColors>()!;
}
