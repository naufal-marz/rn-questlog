import 'dart:math' as math;

import 'package:flutter/material.dart';

/// Kotak bersudut potong, bentuk dasar tombol dan bingkai Relik Kuno.
BeveledRectangleBorder cutCorners(
  double cut, {
  Color? color,
  double width = 1,
}) => BeveledRectangleBorder(
  borderRadius: BorderRadius.circular(cut),
  side: color == null
      ? BorderSide.none
      : BorderSide(color: color, width: width),
);

/// Ukiran gulungan emas di sudut panel dan lembar bawah.
///
/// [corner] adalah ujung luarnya. [flipX] dan [flipY] membaliknya untuk sudut
/// kanan dan bawah.
void paintScroll(
  Canvas canvas,
  Offset corner,
  Color color, {
  bool flipX = false,
  bool flipY = false,
}) {
  const scale = 0.62;
  final line = Paint()
    ..style = PaintingStyle.stroke
    ..strokeCap = StrokeCap.round
    ..strokeWidth = 2.4
    ..color = color;

  canvas
    ..save()
    ..translate(corner.dx, corner.dy)
    ..scale(flipX ? -scale : scale, flipY ? -scale : scale)
    ..drawPath(_scroll, line)
    ..drawCircle(const Offset(9, 9), 8, line)
    ..drawCircle(const Offset(9, 9), 2.6, Paint()..color = color)
    ..restore();
}

final _scroll = Path()
  ..moveTo(9, 1)
  ..lineTo(34, 1)
  ..quadraticBezierTo(42, 1, 42, 8)
  ..quadraticBezierTo(42, 14, 36, 14)
  ..quadraticBezierTo(31, 14, 31, 9.5)
  ..moveTo(1, 9)
  ..lineTo(1, 34)
  ..quadraticBezierTo(1, 42, 8, 42)
  ..quadraticBezierTo(14, 42, 14, 36)
  ..quadraticBezierTo(14, 31, 9.5, 31);

/// Segi delapan dengan sisi datar di atas. [radius] diukur sampai sudutnya.
Path octagon(Offset center, double radius) => Path()
  ..addPolygon([
    for (var i = 0; i < 8; i++)
      center + Offset.fromDirection(math.pi / 8 + i * math.pi / 4, radius),
  ], true);
