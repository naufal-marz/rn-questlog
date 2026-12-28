import 'package:flutter/material.dart';

import '../../core/theme/relic_colors.dart';
import '../../core/widgets/relic_shapes.dart';

/// Satu tugas atau questline yang bisa dipilih, dengan nomor fokusnya di kanan.
class ChoiceCard extends StatelessWidget {
  const ChoiceCard({
    super.key,
    required this.title,
    this.isDone = false,
    required this.info,
    required this.number,
    required this.onTap,
    this.icon,
    this.urgent = false,
    this.fill,
    this.gap = 8,
    this.minHeight = 0,
  });

  final double minHeight;

  /// Di kiri namanya, misalnya ikon questline.
  final Widget? icon;

  /// Keterangannya merah: ada yang terlambat.
  final bool urgent;

  /// Latar saat terpilih, kalau bukan yang biasa.
  final Color? fill;

  /// Jarak ke kartu di bawahnya.
  final double gap;

  final String title;
  final bool isDone;

  /// Keterangan di bawah namanya.
  final String info;

  /// 0 kalau belum dipilih.
  final int number;

  /// Kosong kalau sudah ada tiga fokus lain.
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.relic;
    final picked = number > 0;
    final shape = cutCorners(
      10,
      color: picked ? c.accent : c.goldPale,
      width: picked ? 1.7 : 1.1,
    );

    return Padding(
      padding: EdgeInsets.only(bottom: gap),
      child: Semantics(
        container: true,
        button: true,
        selected: picked,
        enabled: onTap != null,
        value: picked ? '$number' : null,
        child: AnimatedOpacity(
          opacity: onTap == null ? 0.5 : 1,
          duration: MediaQuery.disableAnimationsOf(context)
              ? Duration.zero
              : const Duration(milliseconds: 180),
          child: Material(
            color: picked ? fill ?? Color.lerp(c.panel, c.glow, 0.5) : c.panel,
            shape: shape,
            clipBehavior: Clip.antiAlias,
            child: InkWell(
              onTap: onTap,
              child: Container(
                constraints: BoxConstraints(minHeight: minHeight),
                padding: const EdgeInsets.fromLTRB(14, 6, 8, 6),
                child: Row(
                  children: [
                    if (icon case final icon?) ...[
                      icon,
                      const SizedBox(width: 10),
                    ],
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            title,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              color: isDone ? c.textSecondary : c.text,
                              fontSize: 15.5,
                              height: 1.25,
                              fontWeight: FontWeight.w700,
                              decoration: isDone
                                  ? TextDecoration.lineThrough
                                  : null,
                            ),
                          ),
                          Text(
                            info,
                            style: TextStyle(
                              color: urgent ? c.danger : c.textSecondary,
                              fontSize: 13,
                              height: 1.25,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 8),
                    ExcludeSemantics(
                      child: CustomPaint(
                        painter: _NumberPainter(c, picked: picked),
                        child: SizedBox.square(
                          dimension: 36,
                          child: Center(
                            child: picked
                                ? Text(
                                    '$number',
                                    textScaler: TextScaler.noScaling,
                                    style: TextStyle(
                                      color: c.panel,
                                      fontSize: 15,
                                      fontWeight: FontWeight.w700,
                                    ),
                                  )
                                : null,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _NumberPainter extends CustomPainter {
  _NumberPainter(this.colors, {required this.picked});

  final RelicColors colors;
  final bool picked;

  @override
  void paint(Canvas canvas, Size size) {
    final c = colors;
    final center = size.center(Offset.zero);
    final box = octagon(center, picked ? 14 : 12.5);
    if (picked) {
      canvas.drawPath(octagon(center, 17), Paint()..color = c.glow);
    }
    canvas
      ..drawPath(box, Paint()..color = picked ? c.accent : c.panel)
      ..drawPath(
        box,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = picked ? 1.5 : 1.3
          ..color = c.gold,
      );
  }

  @override
  bool shouldRepaint(_NumberPainter old) =>
      old.picked != picked || old.colors != colors;
}
