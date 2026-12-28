import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../device/wide_layout.dart';
import '../l10n/app_localizations.dart';
import '../navigation/page_transitions.dart';
import '../theme/app_theme.dart';
import '../theme/relic_colors.dart';
import 'relic_background.dart';
import 'relic_header.dart';
import 'relic_page.dart';
import 'relic_shapes.dart';
import 'wide_header.dart';

/// Panduan beberapa langkah selayar penuh: satu pertanyaan per langkah. Saat
/// berpindah langkah, isinya memudar sambil bergeser.
class RelicSteps extends StatefulWidget {
  const RelicSteps({
    super.key,
    required this.title,
    required this.step,
    required this.question,
    required this.subtitle,
    required this.slivers,
    required this.footer,
    required this.onBack,
    required this.onSkip,
    this.total = 3,
    this.skipLabel,
    this.onHome,
  });

  /// Logo di komputer. Kosong berarti langsung ke Hari Ini, sama seperti
  /// Lewati membuang pilihan yang belum disimpan.
  final VoidCallback? onHome;

  /// Lebar isinya di tampilan komputer, cukup untuk dua kolom.
  static const wideWidth = 940.0;

  /// Banyaknya langkah.
  final int total;

  /// Tulisan tombol di kanan atas. Kosong berarti "Lewati".
  final String? skipLabel;

  final String title;

  /// Dari 1 sampai [total].
  final int step;
  final String question;
  final String subtitle;
  final List<Widget> slivers;
  final Widget footer;

  /// Ke langkah sebelumnya, atau keluar kalau ini langkah pertama.
  final VoidCallback onBack;

  /// Keluar dari panduan.
  final VoidCallback onSkip;

  @override
  State<RelicSteps> createState() => _RelicStepsState();
}

class _RelicStepsState extends State<RelicSteps> {
  /// 1 maju, -1 mundur.
  var _direction = 1;

  @override
  void didUpdateWidget(RelicSteps old) {
    super.didUpdateWidget(old);
    if (old.step != widget.step) {
      _direction = widget.step > old.step ? 1 : -1;
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final wide = wideLayout(context);
    final maxWidth = wide ? RelicSteps.wideWidth : RelicPage.maxWidth;
    final side = (MediaQuery.sizeOf(context).width - maxWidth) / 2;
    final skip = HeaderButton(
      label: widget.skipLabel ?? l10n.skip,
      height: wide ? 38 : 32,
      onPressed: widget.onSkip,
    );
    final key = ValueKey(widget.step);

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light,
      child: Scaffold(
        bottomNavigationBar: widget.footer,
        body: ShrinkOnScroll(
          page: widget.step,
          builder: (context, shrink) => Stack(
            children: [
              const Positioned.fill(child: RelicBackground()),
              Positioned.fill(
                child: MovingPart(
                  child: AnimatedSwitcher(
                    duration: MediaQuery.disableAnimationsOf(context)
                        ? Duration.zero
                        : const Duration(milliseconds: 300),
                    switchInCurve: Curves.easeInOut,
                    switchOutCurve: Curves.easeInOut,
                    transitionBuilder: (child, animation) => AnimatedBuilder(
                      animation: animation,
                      builder: (_, child) {
                        final away = 36.0 * _direction * (1 - animation.value);
                        return Opacity(
                          opacity: animation.value,
                          child: Transform.translate(
                            // Isi lama pergi ke arah yang berlawanan.
                            offset: Offset(child!.key == key ? away : -away, 0),
                            child: child,
                          ),
                        );
                      },
                      child: child,
                    ),
                    child: CustomScrollView(
                      key: key,
                      primary: false,
                      slivers: [
                        SliverPadding(
                          padding: EdgeInsets.fromLTRB(
                            side > 16 ? side : 16,
                            RelicHeader.heightOf(context) + 2,
                            side > 16 ? side : 16,
                            24,
                          ),
                          sliver: SliverMainAxisGroup(
                            slivers: [
                              SliverToBoxAdapter(
                                child: _Question(
                                  step: widget.step,
                                  total: widget.total,
                                  question: widget.question,
                                  subtitle: widget.subtitle,
                                ),
                              ),
                              ...widget.slivers,
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              Positioned(
                top: 0,
                left: 0,
                right: 0,
                child: wide
                    ? WideHeader(
                        title: widget.title,
                        actions: [skip],
                        onHome: widget.onHome,
                      )
                    : ValueListenableBuilder(
                        valueListenable: shrink,
                        builder: (_, value, _) => RelicHeader(
                          title: widget.title,
                          titleSize: 18.5,
                          shrink: value,
                          leading: RelicRoundButton(
                            icon: Icons.chevron_left,
                            tooltip: l10n.back,
                            onPressed: widget.onBack,
                          ),
                          trailing: skip,
                        ),
                      ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Question extends StatelessWidget {
  const _Question({
    required this.step,
    required this.total,
    required this.question,
    required this.subtitle,
  });

  final int step;
  final int total;
  final String question;
  final String subtitle;

  @override
  Widget build(BuildContext context) {
    final c = context.relic;
    return Padding(
      padding: const EdgeInsets.only(bottom: 18),
      child: Column(
        children: [
          // Kalau hanya satu halaman, tidak ada langkah yang perlu ditunjukkan.
          if (total > 1)
            Semantics(
              label: AppLocalizations.of(context).stepOf(step, total),
              child: CustomPaint(
                size: Size(38 + 66.0 * (total - 1), 40),
                painter: _StepsPainter(c, step, total),
              ),
            ),
          const SizedBox(height: 8),
          Semantics(
            header: true,
            child: Text(
              question,
              textAlign: TextAlign.center,
              style: TextStyle(
                fontFamily: titleFont,
                color: c.goldTitle,
                fontSize: wideLayout(context) ? 25 : 18.5,
                height: 1.25,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
          const SizedBox(height: 4),
          Text(
            subtitle,
            textAlign: TextAlign.center,
            style: TextStyle(color: c.textSecondary, fontSize: 14),
          ),
        ],
      ),
    );
  }
}

/// Segi delapan yang disambung garis: yang sudah lewat bercentang, yang
/// sekarang lebih besar.
class _StepsPainter extends CustomPainter {
  _StepsPainter(this.colors, this.step, this.total);

  final RelicColors colors;
  final int step;
  final int total;

  @override
  void paint(Canvas canvas, Size size) {
    final c = colors;
    final y = size.height / 2;
    Offset at(int number) => Offset(19 + 66.0 * (number - 1), y);
    Paint stroke(Color color, double width) => Paint()
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round
      ..strokeWidth = width
      ..color = color;

    canvas.drawLine(at(1), at(total), stroke(c.goldPale, 3));
    if (step > 1) {
      canvas
        ..drawLine(at(1), at(step), stroke(c.glow, 7))
        ..drawLine(at(1), at(step), stroke(c.accent, 2.4));
    }
    for (var n = 1; n <= total; n++) {
      final center = at(n);
      final now = n == step;
      final lit = n <= step;
      final box = octagon(center, now ? 13.5 : 11);
      canvas
        ..drawPath(
          octagon(center, now ? 17 : 14),
          Paint()..color = lit ? c.glow : c.background,
        )
        ..drawPath(box, Paint()..color = lit ? c.accent : c.panel)
        ..drawPath(box, stroke(c.gold, 1.4));
      if (n < step) {
        canvas.drawPath(
          Path()
            ..moveTo(center.dx - 4.5, y)
            ..relativeLineTo(3.3, 3.3)
            ..relativeLineTo(6, -7),
          stroke(c.panel, 2),
        );
      } else {
        final text = TextPainter(
          textDirection: TextDirection.ltr,
          text: TextSpan(
            text: '$n',
            style: TextStyle(
              fontFamily: bodyFont,
              color: now ? c.panel : c.textSecondary,
              fontSize: now ? 13.5 : 12,
              fontWeight: FontWeight.w700,
            ),
          ),
        )..layout();
        text.paint(canvas, center - Offset(text.width / 2, text.height / 2));
        text.dispose();
      }
    }
  }

  @override
  bool shouldRepaint(_StepsPainter old) =>
      old.step != step || old.total != total || old.colors != colors;
}
