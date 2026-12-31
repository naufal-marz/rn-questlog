import 'dart:math' as math;

import 'package:flutter/material.dart';

import 'egg_rules.dart';

/// Lama balon terbang, menunggu diketuk, lalu pergi (detik).
const balloonFlight = 6.0;
const balloonWait = 10.0;
const balloonLeave = 3.0;

/// Lama animasi siluet (detik).
const silhouetteTime = 5.0;

/// Titik-titik jalur balon, dari gambar: lebar 390 (HP) atau 1280 (web).
/// Titik terakhir adalah tempat berhentinya.
enum BalloonRoute {
  today(
    [
      Offset(412, -26),
      Offset(354, 66),
      Offset(326, 140),
      Offset(262, 212),
      Offset(222, 150),
      Offset(272, 84),
      Offset(306, 34),
    ],
    [
      Offset(1318, -34),
      Offset(1190, 52),
      Offset(1010, 120),
      Offset(884, 206),
      Offset(742, 176),
      Offset(672, 92),
      Offset(640, 37),
    ],
  ),
  weekly(
    [
      Offset(412, -26),
      Offset(354, 66),
      Offset(330, 150),
      Offset(285, 205),
      Offset(225, 262),
      Offset(215, 190),
      Offset(262, 90),
      Offset(306, 34),
    ],
    [
      Offset(1318, -34),
      Offset(1180, 60),
      Offset(1050, 170),
      Offset(930, 244),
      Offset(800, 200),
      Offset(745, 110),
      Offset(740, 37),
    ],
  ),
  questline(
    [
      Offset(412, -26),
      Offset(354, 66),
      Offset(335, 145),
      Offset(290, 190),
      Offset(225, 240),
      Offset(215, 180),
      Offset(262, 90),
      Offset(306, 34),
    ],
    [
      Offset(1318, -34),
      Offset(1200, 60),
      Offset(1090, 136),
      Offset(950, 225),
      Offset(835, 150),
      Offset(800, 37),
    ],
  ),
  habit(
    [
      Offset(412, -26),
      Offset(360, 70),
      Offset(335, 150),
      Offset(280, 208),
      Offset(220, 262),
      Offset(210, 200),
      Offset(262, 90),
      Offset(322, 36),
    ],
    [
      Offset(1318, -34),
      Offset(1190, 50),
      Offset(1120, 150),
      Offset(960, 238),
      Offset(800, 190),
      Offset(690, 110),
      Offset(640, 37),
    ],
  );

  const BalloonRoute(this.phone, this.wide);

  final List<Offset> phone;
  final List<Offset> wide;

  /// Titik di layar selebar [width]. [top] adalah tinggi baris status, yang di
  /// gambar HP setinggi 44.
  List<Offset> fit({
    required bool isWide,
    required double width,
    required double top,
  }) => [
    for (final p in isWide ? wide : phone)
      Offset(
        p.dx * width / (isWide ? 1280 : 390),
        isWide ? p.dy + top : p.dy + top - 44,
      ),
  ];
}

/// Titik pada kurva halus (Catmull-Rom) yang melewati semua [points].
Offset pathPoint(List<Offset> points, double u) {
  final spans = points.length - 1;
  final at = u.clamp(0.0, 1.0) * spans;
  final i = math.min(at.floor(), spans - 1);
  final t = at - i;
  Offset p(int index) => points[index.clamp(0, spans)];
  final p0 = p(i - 1), p1 = p(i), p2 = p(i + 1), p3 = p(i + 2);
  return (p1 * 2 +
          (p2 - p0) * t +
          (p0 * 2 - p1 * 5 + p2 * 4 - p3) * (t * t) +
          (p1 * 3 - p0 - p2 * 3 + p3) * (t * t * t)) *
      0.5;
}

/// Easter egg yang sedang tampil. Diperbarui tiap bingkai oleh [EggHost].
class EggScene extends ChangeNotifier {
  EggScene({
    required this.egg,
    required this.tab,
    required this.scale,
    this.points = const [],
  });

  final Egg egg;

  /// Tab tempatnya tampil.
  final int tab;
  final double scale;

  /// Jalur balon.
  List<Offset> points;

  /// Tempat siluet: tengah bawahnya, tepat di tepi menu.
  Offset base = Offset.zero;

  /// Batas bawah tempat berhenti balon, saat headernya mengecil.
  double lowest = double.infinity;

  /// Detik sejak mulai.
  double time = 0;

  /// 1 tampil penuh, menurun saat harus pergi.
  double fade = 1;

  /// Waktu balon diketuk.
  double? tappedAt;

  bool get done => switch (egg) {
    Egg.balloon =>
      tappedAt == null && time >= balloonFlight + balloonWait + balloonLeave,
    Egg.silhouette => time >= silhouetteTime,
  };

  /// Letak dan kemiringan (derajat) balon sekarang.
  ({Offset at, double angle}) get balloon {
    final t = (time / balloonFlight).clamp(0.0, 1.0);
    final u = 1 - math.pow(1 - t, 1.5).toDouble();
    var at = pathPoint(points, u);
    if (at.dy > lowest && t >= 1) at = Offset(at.dx, lowest);
    at += Offset(0, 2.4 * math.sin(2.6 * time));
    final ahead = pathPoint(points, u + 0.02) - pathPoint(points, u);
    final lean = ahead.distance == 0 ? 0.0 : ahead.dx / ahead.distance;
    var angle = 8 + 5 * math.sin(1.9 * time) + 9 * lean * (1 - t);
    // Dibiarkan: melayang pergi ke atas.
    final away = ((time - balloonFlight - balloonWait) / balloonLeave).clamp(
      0.0,
      1.0,
    );
    if (tappedAt == null && away > 0) {
      at += Offset(30 * away, -140 * away * away);
      angle += 6 * away;
    }
    return (at: at, angle: angle);
  }

  /// Tengah balon beserta petanya.
  Offset get balloonCentre => balloon.at + Offset(0, 11 * scale);

  /// Apakah ketukan di [point] mengenai balon.
  bool hits(Offset point) =>
      egg == Egg.balloon &&
      tappedAt == null &&
      fade == 1 &&
      (point - balloonCentre).distance <= math.max(24, 24 * scale);

  void tap() {
    if (egg != Egg.balloon || tappedAt != null || fade < 1) return;
    tappedAt = time;
    notifyListeners();
  }

  /// Siluet yang disentuh langsung bersembunyi.
  void hide() {
    if (egg == Egg.silhouette && time < 4.35) time = 4.35;
    notifyListeners();
  }

  void update() => notifyListeners();
}
