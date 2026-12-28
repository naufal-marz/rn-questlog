import 'package:flutter/material.dart';

final _token = RegExp(r'[A-Za-z]|-?(?:\d+(?:\.\d+)?|\.\d+)');

/// Membaca garis SVG (atribut `d`) menjadi [Path]. Hanya perintah yang dipakai
/// ikon app ini: M, L, H, V, C, S, A, dan Z, besar maupun kecil.
Path svgPath(String data) {
  final tokens = [for (final match in _token.allMatches(data)) match[0]!];
  final path = Path();
  var i = 0;
  var command = '';
  var now = Offset.zero;
  var start = Offset.zero;
  // Titik kendali terakhir, untuk perintah S.
  Offset? control;
  double number() => double.parse(tokens[i++]);

  while (i < tokens.length) {
    if (RegExp('[A-Za-z]').hasMatch(tokens[i])) command = tokens[i++];
    final relative = command == command.toLowerCase();
    Offset point() {
      final p = Offset(number(), number());
      return relative ? now + p : p;
    }

    Offset? next;
    switch (command.toUpperCase()) {
      case 'M':
        now = start = point();
        path.moveTo(now.dx, now.dy);
        // Pasangan angka sesudahnya berarti garis.
        command = relative ? 'l' : 'L';
      case 'L':
        now = point();
        path.lineTo(now.dx, now.dy);
      case 'H':
        final x = number();
        now = Offset(relative ? now.dx + x : x, now.dy);
        path.lineTo(now.dx, now.dy);
      case 'V':
        final y = number();
        now = Offset(now.dx, relative ? now.dy + y : y);
        path.lineTo(now.dx, now.dy);
      case 'C':
        final a = point(), b = point(), end = point();
        path.cubicTo(a.dx, a.dy, b.dx, b.dy, end.dx, end.dy);
        next = b;
        now = end;
      case 'S':
        final a = control == null ? now : now * 2 - control;
        final b = point(), end = point();
        path.cubicTo(a.dx, a.dy, b.dx, b.dy, end.dx, end.dy);
        next = b;
        now = end;
      case 'A':
        final radius = Radius.elliptical(number(), number());
        final rotation = number();
        final large = number() == 1;
        final clockwise = number() == 1;
        now = point();
        path.arcToPoint(
          now,
          radius: radius,
          rotation: rotation,
          largeArc: large,
          clockwise: clockwise,
        );
      case 'Z':
        path.close();
        now = start;
      default:
        throw FormatException('Perintah SVG tidak dikenal: $command');
    }
    control = next;
  }
  return path;
}
