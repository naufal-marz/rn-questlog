import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/l10n/app_localizations.dart';
import '../../core/navigation/page_transitions.dart';
import '../../core/sync/change_timer.dart';
import '../../core/theme/app_theme.dart';
import '../../core/theme/relic_colors.dart';
import '../../core/time/current_day.dart';
import '../../core/widgets/relic_button.dart';
import '../../core/widgets/relic_header.dart';
import '../../core/widgets/relic_page.dart';
import '../../core/widgets/relic_panel.dart';
import '../../core/widgets/relic_shapes.dart';
import '../kategori/category_repository.dart';
import 'hari_ini_screen.dart';
import 'task.dart';
import 'task_labels.dart';
import 'task_repository.dart';
import 'today_plan.dart';

/// Layar 05-3, memilih paling banyak tiga fokus. Nanti menjadi langkah ketiga
/// Rencanakan Hari Ini (langkah 8.6).
class PilihFokusScreen extends ConsumerStatefulWidget {
  const PilihFokusScreen({super.key});

  @override
  ConsumerState<PilihFokusScreen> createState() => _PilihFokusScreenState();
}

class _PilihFokusScreenState extends ConsumerState<PilihFokusScreen> {
  /// Urutan ketukannya menjadi nomor fokus. Kosong berarti belum diubah, jadi
  /// mengikuti fokus yang tersimpan.
  List<String>? _picked;
  var _saving = false;

  static List<Task> _choices(TodayPlan plan) => [
    ...plan.focus,
    ...plan.overdue,
    ...plan.others,
  ];

  /// Tanpa tugas yang sementara itu dihapus atau dipindah ke hari lain.
  List<String> _pickedIn(TodayPlan plan) {
    final available = {for (final task in _choices(plan)) task.id};
    return [
      for (final id in _picked ?? [for (final task in plan.focus) task.id])
        if (available.contains(id)) id,
    ];
  }

  void _toggle(TodayPlan plan, String id) {
    final picked = _pickedIn(plan);
    if (!picked.remove(id)) {
      if (picked.length >= maxFocus) return;
      picked.add(id);
    }
    setState(() => _picked = picked);
  }

  void _close() => context.canPop() ? context.pop() : context.go('/hari-ini');

  Future<void> _save() async {
    final plan = ref.read(todayPlanProvider).value;
    if (plan == null || _saving) return;
    setState(() => _saving = true);
    ChangeTimer.start();
    try {
      final repository = await ref.read(taskRepositoryProvider.future);
      await repository.setFocus(ref.read(currentDayProvider), _pickedIn(plan));
      if (mounted) _close();
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final c = context.relic;
    final hasChoices = switch (ref.watch(todayPlanProvider).value) {
      final plan? => _choices(plan).isNotEmpty,
      null => false,
    };

    return RelicPage(
      title: l10n.pickFocus,
      leading: RelicRoundButton(
        icon: Icons.chevron_left,
        tooltip: l10n.back,
        onPressed: _close,
      ),
      footer: _Footer(
        onBack: _close,
        onSave: hasChoices && !_saving ? _save : null,
      ),
      slivers: [
        TasksLoading(
          builder: (plan) {
            final picked = _pickedIn(plan);
            final choices = _choices(plan);
            return SliverMainAxisGroup(
              slivers: [
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.only(top: 6, bottom: 20),
                    child: Column(
                      children: [
                        Text(
                          l10n.focusQuestion,
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontFamily: titleFont,
                            color: c.goldTitle,
                            fontSize: 18.5,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          l10n.focusSubtitle,
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            color: c.textSecondary,
                            fontSize: 14,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                RelicPanelSliver(
                  sliver: SliverPadding(
                    padding: const EdgeInsets.only(top: 6, right: 8),
                    sliver: SliverMainAxisGroup(
                      slivers: [
                        SliverToBoxAdapter(
                          child: RelicSectionTitle(
                            l10n.todayTasksTitle,
                            info: l10n.focusPicked(picked.length, maxFocus),
                          ),
                        ),
                        const SliverPadding(padding: EdgeInsets.only(top: 6)),
                        if (choices.isEmpty)
                          SliverToBoxAdapter(
                            child: Padding(
                              padding: const EdgeInsets.symmetric(vertical: 28),
                              child: Text(
                                l10n.noTasksToday,
                                textAlign: TextAlign.center,
                                style: TextStyle(
                                  color: c.textSecondary,
                                  fontSize: 15,
                                ),
                              ),
                            ),
                          ),
                        SliverList.builder(
                          itemCount: choices.length,
                          itemBuilder: (_, index) {
                            final task = choices[index];
                            final number = picked.indexOf(task.id) + 1;
                            final available =
                                number > 0 || picked.length < maxFocus;
                            return _Choice(
                              key: ValueKey(task.id),
                              task: task,
                              number: number,
                              onTap: available
                                  ? () => _toggle(plan, task.id)
                                  : null,
                            );
                          },
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            );
          },
        ),
      ],
    );
  }
}

/// Satu tugas yang bisa dipilih, dengan nomor fokusnya di kanan.
class _Choice extends ConsumerWidget {
  const _Choice({
    super.key,
    required this.task,
    required this.number,
    required this.onTap,
  });

  final Task task;

  /// 0 kalau belum dipilih.
  final int number;

  /// Kosong kalau sudah ada tiga fokus lain.
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final c = context.relic;
    final picked = number > 0;
    final info = taskInfo(
      task,
      today: ref.watch(currentDayProvider),
      categories: ref.watch(categoriesProvider).value ?? const [],
      l10n: l10n,
    );
    final shape = cutCorners(
      10,
      color: picked ? c.accent : c.goldPale,
      width: picked ? 1.6 : 1.1,
    );

    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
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
            color: picked ? Color.lerp(c.panel, c.glow, 0.5) : c.panel,
            shape: shape,
            clipBehavior: Clip.antiAlias,
            child: InkWell(
              onTap: onTap,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(14, 6, 8, 6),
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            task.title,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              color: task.isDone ? c.textSecondary : c.text,
                              fontSize: 15.5,
                              height: 1.25,
                              fontWeight: FontWeight.w700,
                              decoration: task.isDone
                                  ? TextDecoration.lineThrough
                                  : null,
                            ),
                          ),
                          Text(
                            info,
                            style: TextStyle(
                              color: c.textSecondary,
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

class _Footer extends StatelessWidget {
  const _Footer({required this.onBack, required this.onSave});

  final VoidCallback onBack;
  final VoidCallback? onSave;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return ColoredBox(
      color: context.relic.background,
      child: MovingPart(
        child: SafeArea(
          top: false,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 8, 20, 12),
            child: Center(
              heightFactor: 1,
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: RelicPage.maxWidth),
                child: Row(
                  children: [
                    Expanded(
                      flex: 2,
                      child: RelicButton(
                        label: l10n.back,
                        primary: false,
                        onPressed: onBack,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      flex: 3,
                      child: RelicButton(
                        label: l10n.startToday,
                        onPressed: onSave,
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
