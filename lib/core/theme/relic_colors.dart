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
    required this.motif,
    required this.chipBorder,
    required this.button,
    required this.onButton,
    required this.dangerSoft,
    required this.headerSubtitle,
    required this.headerGold,
    required this.barrier,
    required this.priorityHigh,
    required this.priorityMedium,
    required this.mutedPanel,
    required this.mutedLine,
    required this.flame,
    required this.softNumber,
    required this.softGold,
    required this.softRing,
    required this.missedText,
    required this.missedMark,
    required this.missedLine,
    required this.focusFill,
    required this.dueDot,
    required this.dueGlow,
    required this.darkness,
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

  /// Motif pusaran di latar.
  final Color motif;
  final Color chipBorder;

  /// Tombol besar. Di tema gelap lebih redup daripada [accent].
  final Color button;
  final Color onButton;
  final Color dangerSoft;
  final Color headerSubtitle;
  final Color headerGold;

  /// Peredup di belakang lembar bawah dan popup.
  final Color barrier;

  /// Garis kotak centang menurut prioritas tugasnya.
  final Color priorityHigh;
  final Color priorityMedium;

  /// Latar dan garis abu-abu bagian Selesai.
  final Color mutedPanel;
  final Color mutedLine;

  /// Warna lembut di baris level, supaya tugasnya lebih menonjol.
  final Color flame;
  final Color softNumber;
  final Color softGold;
  final Color softRing;

  /// Tugas Terlewat: tulisannya, ikon dan keterangan redupnya, dan bingkainya.
  final Color missedText;
  final Color missedMark;
  final Color missedLine;

  /// Latar pucat panel Fokus Minggu dan kartu yang terpilih.
  final Color focusFill;

  /// Titik kuning di judul "Tenggat minggu ini".
  final Color dueDot;
  final Color dueGlow;

  /// 0 di tema terang, 1 di tema gelap. Dipakai untuk mencampur gambar header.
  final double darkness;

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
    motif: Color(0xFFEEEADF),
    chipBorder: Color(0xFFCDBB8E),
    button: Color(0xFF3A78A6),
    onButton: Color(0xFFFFFEFA),
    dangerSoft: Color(0xFFF7E3DF),
    headerSubtitle: Color(0xFFFBE9BF),
    headerGold: Color(0xFFE9CE8C),
    barrier: Color(0x941C3444),
    priorityHigh: Color(0xFFDB857C),
    priorityMedium: Color(0xFFE0A045),
    mutedPanel: Color(0xFFE7E8E8),
    mutedLine: Color(0xFFD3D5D6),
    flame: Color(0xFFD98C80),
    softNumber: Color(0xFF74797C),
    softGold: Color(0xFFA48C56),
    softRing: Color(0xFFCDBB90),
    missedText: Color(0xFF9A3A33),
    missedMark: Color(0xFFBC827B),
    missedLine: Color(0xFFCF9F98),
    focusFill: Color(0xFFEDF5FA),
    dueDot: Color(0xFFE0A02F),
    dueGlow: Color(0xFFFBE7BF),
    darkness: 0,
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
    motif: Color(0xFF323A37),
    chipBorder: Color(0xFF7D7050),
    button: Color(0xFF4DAE94),
    onButton: Color(0xFF17201D),
    dangerSoft: Color(0xFF513630),
    headerSubtitle: Color(0xFFFBE9BF),
    headerGold: Color(0xFFE0C78E),
    barrier: Color(0x940E1513),
    priorityHigh: Color(0xFFE8958A),
    priorityMedium: Color(0xFFE0A045),
    mutedPanel: Color(0xFF313534),
    mutedLine: Color(0xFF474C4B),
    flame: Color(0xFFDDA093),
    softNumber: Color(0xFFB4B8B2),
    softGold: Color(0xFFC9B587),
    softRing: Color(0xFF8C7C56),
    missedText: Color(0xFFDC7263),
    missedMark: Color(0xFFB8746B),
    missedLine: Color(0xFF8E564E),
    focusFill: Color(0xFF2F4A43),
    dueDot: Color(0xFFE9B94F),
    dueGlow: Color(0xFF57482A),
    darkness: 1,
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
      motif: mix(motif, other.motif),
      chipBorder: mix(chipBorder, other.chipBorder),
      button: mix(button, other.button),
      onButton: mix(onButton, other.onButton),
      dangerSoft: mix(dangerSoft, other.dangerSoft),
      headerSubtitle: mix(headerSubtitle, other.headerSubtitle),
      headerGold: mix(headerGold, other.headerGold),
      barrier: mix(barrier, other.barrier),
      priorityHigh: mix(priorityHigh, other.priorityHigh),
      priorityMedium: mix(priorityMedium, other.priorityMedium),
      mutedPanel: mix(mutedPanel, other.mutedPanel),
      mutedLine: mix(mutedLine, other.mutedLine),
      flame: mix(flame, other.flame),
      softNumber: mix(softNumber, other.softNumber),
      softGold: mix(softGold, other.softGold),
      softRing: mix(softRing, other.softRing),
      missedText: mix(missedText, other.missedText),
      missedMark: mix(missedMark, other.missedMark),
      missedLine: mix(missedLine, other.missedLine),
      focusFill: mix(focusFill, other.focusFill),
      dueDot: mix(dueDot, other.dueDot),
      dueGlow: mix(dueGlow, other.dueGlow),
      darkness: darkness + (other.darkness - darkness) * t,
    );
  }
}

extension RelicColorsContext on BuildContext {
  RelicColors get relic => Theme.of(this).extension<RelicColors>()!;
}
