import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../core/device/phone_design.dart';
import '../../core/l10n/app_localizations.dart';
import '../../core/theme/relic_colors.dart';
import '../../core/time/current_day.dart';
import '../../core/time/dates.dart';
import '../../core/widgets/relic_shapes.dart';
import '../petunjuk/hint.dart';
import '../petunjuk/hint_anchor.dart';
import 'viewed_week.dart';

/// Tujuh hari dalam satu minggu. Digeser ke kiri atau kanan untuk pindah
/// minggu. Di web ada tombol panah, karena mouse tidak menggeser.
class WeekStrip extends ConsumerStatefulWidget {
  const WeekStrip({super.key});

  @override
  ConsumerState<WeekStrip> createState() => _WeekStripState();
}

class _WeekStripState extends ConsumerState<WeekStrip> {
  /// Halaman untuk minggu ini. Sekitar sepuluh tahun ke dua arah.
  static const _middle = 520;

  late final _pages = PageController(
    initialPage: _middle + ref.read(viewedWeekProvider.notifier).offset,
  );

  @override
  void dispose() {
    _pages.dispose();
    super.dispose();
  }

  void _go(int offset) {
    final page = _middle + offset;
    if (!_pages.hasClients || _pages.page?.round() == page) return;
    final near = (_pages.page! - page).abs() < 6;
    if (near && !MediaQuery.disableAnimationsOf(context)) {
      _pages.animateToPage(
        page,
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeInOut,
      );
    } else {
      _pages.jumpToPage(page);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final today = ref.watch(currentDayProvider);
    final week = ref.read(viewedWeekProvider.notifier);
    // "Ke minggu ini" menggeser harinya juga.
    ref.listen(viewedWeekProvider, (_, _) => _go(week.offset));
    final scale = MediaQuery.textScalerOf(context).clamp(maxScaleFactor: 1.5);

    final strip = SizedBox(
      height: scale.scale(16) + 46,
      child: PageView.builder(
        controller: _pages,
        itemCount: _middle * 2 + 1,
        onPageChanged: (page) => week.show(page - _middle),
        itemBuilder: (_, page) => WeekDays(
          monday: addDays(mondayOf(today), (page - _middle) * 7),
          today: today,
        ),
      ),
    );
    return MediaQuery.withClampedTextScaling(
      maxScaleFactor: 1.5,
      child: phoneDesign
          ? strip
          : Row(
              children: [
                IconButton(
                  tooltip: l10n.previousWeek,
                  onPressed: () => _go(week.offset - 1),
                  icon: const Icon(Icons.chevron_left),
                ),
                Expanded(child: strip),
                IconButton(
                  tooltip: l10n.followingWeek,
                  onPressed: () => _go(week.offset + 1),
                  icon: const Icon(Icons.chevron_right),
                ),
              ],
            ),
    );
  }
}

/// Senin sampai Minggu dengan tanggalnya. Hari di [done] bercentang kecil.
class WeekDays extends StatelessWidget {
  const WeekDays({
    super.key,
    required this.monday,
    required this.today,
    this.done = const {},
    this.doneLabel = '',
  });

  final DateTime monday;
  final DateTime today;
  final Set<DateTime> done;

  /// Arti centangnya, untuk pembaca layar.
  final String doneLabel;

  @override
  Widget build(BuildContext context) {
    final c = context.relic;
    final l10n = AppLocalizations.of(context);
    return Row(
      children: [
        for (var i = 0; i < 7; i++)
          Expanded(
            child: Builder(
              builder: (_) {
                final day = addDays(monday, i);
                final now = day == today;
                final dim = day.isBefore(today);
                return Semantics(
                  label: [
                    DateFormat.MMMMEEEEd(l10n.localeName).format(day),
                    if (done.contains(day)) doneLabel,
                  ].join(', '),
                  excludeSemantics: true,
                  selected: now,
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        DateFormat.E(l10n.localeName).format(day),
                        maxLines: 1,
                        style: TextStyle(
                          color: now ? c.accent : c.textSecondary,
                          fontSize: 12.5,
                          height: 1.2,
                          fontWeight: now ? FontWeight.w700 : FontWeight.w400,
                        ),
                      ),
                      const SizedBox(height: 1),
                      CustomPaint(
                        painter: now ? _TodayPainter(c) : null,
                        child: SizedBox.square(
                          dimension: 40,
                          child: Stack(
                            alignment: Alignment.center,
                            children: [
                              Text(
                                '${day.day}',
                                style: TextStyle(
                                  color: now
                                      ? c.onButton
                                      : dim
                                      ? c.textSecondary
                                      : c.text,
                                  fontSize: 17,
                                  height: 1.1,
                                  fontWeight: now
                                      ? FontWeight.w700
                                      : FontWeight.w500,
                                ),
                              ),
                              if (done.contains(day))
                                Positioned(
                                  right: 1,
                                  bottom: 3,
                                  child: DecoratedBox(
                                    decoration: BoxDecoration(
                                      color: c.accent,
                                      shape: BoxShape.circle,
                                      border: Border.all(color: c.background),
                                    ),
                                    child: Icon(
                                      Icons.check,
                                      size: 11,
                                      color: c.panel,
                                    ),
                                  ),
                                ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                );
              },
            ),
          ),
      ],
    );
  }
}

class _TodayPainter extends CustomPainter {
  _TodayPainter(this.colors);

  final RelicColors colors;

  @override
  void paint(Canvas canvas, Size size) {
    final center = size.center(Offset.zero);
    final box = octagon(center, 17);
    canvas
      ..drawPath(octagon(center, 20), Paint()..color = colors.glow)
      ..drawPath(box, Paint()..color = colors.button)
      ..drawPath(
        box,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.5
          ..color = colors.gold,
      );
  }

  @override
  bool shouldRepaint(_TodayPainter old) => old.colors != colors;
}

/// Pilihan `Minggu | Questline`.
class WeeklyTabs extends ConsumerWidget {
  const WeeklyTabs({super.key});

  /// Bagian Questline disorot petunjuknya saat pertama kali dipilih.
  Widget _anchored(WeeklyTab tab, WeeklyTab current, Widget child) =>
      tab != WeeklyTab.questline
      ? child
      : HintAnchor(
          Hint.questline,
          enabled: current == WeeklyTab.questline,
          child: child,
        );

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final c = context.relic;
    final l10n = AppLocalizations.of(context);
    final current = ref.watch(weeklyTabProvider);
    final time = MediaQuery.disableAnimationsOf(context)
        ? Duration.zero
        : const Duration(milliseconds: 250);

    return DecoratedBox(
      decoration: ShapeDecoration(
        color: c.panel,
        shape: cutCorners(11, color: c.gold, width: 1.4),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 4),
        child: Row(
          children: [
            for (final (tab, label) in [
              (WeeklyTab.week, l10n.tabWeek),
              (WeeklyTab.questline, l10n.tabQuestline),
            ])
              Expanded(
                child: Semantics(
                  button: true,
                  selected: tab == current,
                  child: GestureDetector(
                    behavior: HitTestBehavior.opaque,
                    onTap: () => ref.read(weeklyTabProvider.notifier).show(tab),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(vertical: 4),
                      child: _anchored(
                        tab,
                        current,
                        AnimatedContainer(
                          duration: time,
                          curve: Curves.easeInOut,
                          constraints: const BoxConstraints(minHeight: 36),
                          alignment: Alignment.center,
                          decoration: ShapeDecoration(
                            color: tab == current
                                ? c.button
                                : c.button.withValues(alpha: 0),
                            shape: cutCorners(
                              8,
                              color: tab == current
                                  ? c.gold
                                  : c.gold.withValues(alpha: 0),
                              width: 1.2,
                            ),
                          ),
                          child: Text(
                            label,
                            style: TextStyle(
                              color: tab == current
                                  ? c.onButton
                                  : c.textSecondary,
                              fontSize: 15,
                              fontWeight: tab == current
                                  ? FontWeight.w700
                                  : FontWeight.w500,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
