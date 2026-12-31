import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/device/device_preferences.dart';
import '../../core/l10n/app_localizations.dart';
import '../../core/theme/app_theme.dart';
import '../../core/theme/relic_colors.dart';
import '../../core/widgets/relic_background.dart';
import '../../core/widgets/relic_button.dart';
import '../../core/widgets/relic_header.dart';
import '../../core/widgets/relic_panel.dart';
import '../../core/widgets/relic_shapes.dart';
import 'reminder_parts.dart';
import 'reminder_plan.dart';
import 'reminder_service.dart';
import 'reminder_state.dart';

/// Layar 25 Izin Pengingat, sekali saja per HP.
class ReminderIntroScreen extends ConsumerStatefulWidget {
  const ReminderIntroScreen({super.key, this.next, this.preview = false});

  /// Halaman sesudahnya, kalau dibuka oleh perkenalan.
  final String? next;

  /// Dibuka lewat saklar uji: tidak ada catatan yang diubah.
  final bool preview;

  @override
  ConsumerState<ReminderIntroScreen> createState() =>
      _ReminderIntroScreenState();
}

class _ReminderIntroScreenState extends ConsumerState<ReminderIntroScreen> {
  var _asking = false;

  /// Ke halaman tempat ia dibuka. Sebelum Masuk, routernya yang membawa ke
  /// Masuk.
  void _leave() {
    if (!widget.preview) {
      finishReminderIntro(ref.read(devicePreferencesProvider));
    }
    if (widget.next case final next?) return context.go(next);
    context.canPop() ? context.pop() : context.go('/hari-ini');
  }

  Future<void> _enable() async {
    if (_asking) return;
    setState(() => _asking = true);
    final granted =
        await ref.read(reminderServiceProvider)?.requestPermission() ?? false;
    if (!mounted) return;
    // Ditolak: pengingatnya tetap mati, tanpa mengomel.
    if (granted && !widget.preview) {
      ref.read(reminderSettingsProvider.notifier).enableAll();
    }
    _leave();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final c = context.relic;
    final settings = ref.watch(reminderSettingsProvider);
    final note = TextStyle(
      color: c.textSecondary,
      fontSize: 14.5,
      height: 1.45,
    );
    String when(ReminderKind kind) {
      final time = reminderClock(context, settings[kind]!);
      return kind == ReminderKind.review
          ? l10n.reminderSundayAt(time)
          : l10n.reminderDailyAt(time);
    }

    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _leave();
      },
      child: Scaffold(
        body: Stack(
          children: [
            const Positioned.fill(child: RelicBackground()),
            Column(
              children: [
                RelicHeader(title: l10n.reminderPageTitle),
                Expanded(
                  child: SafeArea(
                    top: false,
                    child: SingleChildScrollView(
                      padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
                      child: Center(
                        child: ConstrainedBox(
                          constraints: const BoxConstraints(maxWidth: 420),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              RelicPanel(
                                padding: const EdgeInsets.fromLTRB(
                                  24,
                                  24,
                                  24,
                                  14,
                                ),
                                child: Column(
                                  children: [
                                    ExcludeSemantics(
                                      child: CustomPaint(
                                        size: const Size.square(122),
                                        painter: _BellPainter(c),
                                      ),
                                    ),
                                    const SizedBox(height: 22),
                                    Semantics(
                                      header: true,
                                      child: Text(
                                        l10n.reminderAsk,
                                        textAlign: TextAlign.center,
                                        style: TextStyle(
                                          fontFamily: titleFont,
                                          color: c.goldTitle,
                                          fontSize: 24,
                                          fontWeight: FontWeight.w700,
                                        ),
                                      ),
                                    ),
                                    const SizedBox(height: 8),
                                    Text(
                                      '${l10n.reminderWhy1}\n${l10n.reminderWhy2}',
                                      textAlign: TextAlign.center,
                                      style: TextStyle(
                                        color: c.text,
                                        fontSize: 15.5,
                                        height: 1.35,
                                      ),
                                    ),
                                    const SizedBox(height: 14),
                                    Divider(
                                      height: 1,
                                      indent: 20,
                                      endIndent: 20,
                                      color: c.goldPale,
                                    ),
                                    const SizedBox(height: 10),
                                    for (final kind in ReminderKind.values) ...[
                                      if (kind.index > 0)
                                        Divider(
                                          height: 1,
                                          indent: 50,
                                          color: c.divider,
                                        ),
                                      _Row(kind: kind, when: when(kind)),
                                    ],
                                  ],
                                ),
                              ),
                              const SizedBox(height: 20),
                              Text(
                                '${l10n.reminderQuiet}\n${l10n.reminderChangeLater}',
                                textAlign: TextAlign.center,
                                style: note,
                              ),
                              const SizedBox(height: 22),
                              Padding(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 22,
                                ),
                                child: RelicButton(
                                  label: l10n.reminderEnable,
                                  onPressed: _asking ? null : _enable,
                                ),
                              ),
                              const SizedBox(height: 12),
                              Center(
                                child: TextButton(
                                  onPressed: _asking ? null : _leave,
                                  style: TextButton.styleFrom(
                                    minimumSize: const Size(96, 48),
                                  ),
                                  child: Text(
                                    l10n.reminderNotNow,
                                    style: TextStyle(
                                      color: c.textSecondary,
                                      fontSize: 15,
                                      fontWeight: FontWeight.w600,
                                      decoration: TextDecoration.underline,
                                      decorationColor: c.textSecondary,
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
              ],
            ),
          ],
        ),
      ),
    );
  }
}

/// Satu pengingat: lambang, nama, lalu jamnya di kanan.
class _Row extends StatelessWidget {
  const _Row({required this.kind, required this.when});

  final ReminderKind kind;
  final String when;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final c = context.relic;
    return MergeSemantics(
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: 47),
        child: Row(
          children: [
            ReminderIcon(kind, radius: 15),
            const SizedBox(width: 12),
            // Berdampingan kalau muat. Kalau tidak, jamnya turun.
            Expanded(
              child: Wrap(
                alignment: WrapAlignment.spaceBetween,
                crossAxisAlignment: WrapCrossAlignment.center,
                spacing: 8,
                children: [
                  Text(
                    reminderName(kind, l10n),
                    style: TextStyle(
                      color: c.text,
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  Text(
                    when,
                    style: TextStyle(color: c.textSecondary, fontSize: 14.5),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Lonceng di dalam segi delapan.
class _BellPainter extends CustomPainter {
  _BellPainter(this.colors);

  final RelicColors colors;

  @override
  void paint(Canvas canvas, Size size) {
    final center = size.center(Offset.zero);
    Paint line(Color color, double width) => Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = width
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round
      ..color = color;
    canvas
      ..drawPath(octagon(center, 60), Paint()..color = colors.glow)
      ..drawPath(octagon(center, 54), Paint()..color = colors.panel)
      ..drawPath(octagon(center, 54), line(colors.gold, 1.7))
      ..drawPath(octagon(center, 47), line(colors.goldPale, 1));
    // Digambar di kotak 24 x 24, diperbesar jadi 50.
    const scale = 50 / 24;
    canvas
      ..translate(center.dx - 25, center.dy - 25)
      ..scale(scale);
    final bell = Path()
      ..moveTo(6, 16)
      ..lineTo(6, 11)
      ..arcToPoint(const Offset(18, 11), radius: const Radius.circular(6))
      ..lineTo(18, 16)
      ..lineTo(20, 18.5)
      ..lineTo(4, 18.5)
      ..close()
      ..moveTo(10, 21.5)
      ..arcToPoint(
        const Offset(14, 21.5),
        radius: const Radius.circular(2.2),
        clockwise: false,
      )
      ..moveTo(12, 5)
      ..lineTo(12, 3);
    canvas.drawPath(bell, line(colors.accent, 1.4));
  }

  @override
  bool shouldRepaint(_BellPainter old) => old.colors != colors;
}
