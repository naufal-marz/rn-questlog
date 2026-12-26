import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/device/device_preferences.dart';
import '../../core/device/wide_layout.dart';
import '../../core/l10n/app_localizations.dart';
import '../../core/sync/sync_service.dart';
import '../../core/theme/relic_colors.dart';
import '../../core/time/current_day.dart';
import '../../core/widgets/fold.dart';
import '../../core/widgets/relic_button.dart';
import '../../core/widgets/relic_medallion.dart';
import '../../core/widgets/relic_panel.dart';
import '../../core/widgets/relic_shapes.dart';
import '../../game/habit_history.dart';
import 'habit.dart';
import 'habit_buttons.dart';
import 'habit_detail.dart';
import 'habit_labels.dart';
import 'habit_repository.dart';
import 'habit_row.dart';
import 'habit_sheet.dart';

/// Nama bagiannya di daftar yang diciutkan, tidak ikut bahasa.
const _section = 'habits';

/// "1 dari 2". Kosong kalau hari ini tidak ada yang dihitung, misalnya hanya
/// ada Godaan.
String? _countLabel(
  AppLocalizations l10n,
  List<HabitHistory> habits,
  DateTime today,
) {
  final (:kept, :due) = habitsOn(habits, today);
  return due == 0 ? null : l10n.habitsCount(kept, due);
}

/// Judul "Habit hari ini" yang bisa diketuk untuk menciutkan isinya.
class _Heading extends ConsumerWidget {
  const _Heading({required this.info, required this.collapsed});

  final String? info;
  final bool collapsed;

  @override
  Widget build(BuildContext context, WidgetRef ref) => Semantics(
    button: true,
    expanded: !collapsed,
    child: InkWell(
      onTap: () =>
          ref.read(collapsedSectionsProvider.notifier).toggle(_section),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16),
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 30),
          child: Align(
            alignment: Alignment.bottomCenter,
            heightFactor: 1,
            child: RelicSectionTitle(
              AppLocalizations.of(context).habitsTodayTitle,
              info: info,
              collapsed: collapsed,
            ),
          ),
        ),
      ),
    ),
  );
}

/// Bagian "Habit hari ini" di bingkai tugas versi HP. Tidak tampil kalau
/// [habits] kosong.
class HabitsTodaySection extends ConsumerWidget {
  const HabitsTodaySection(this.habits, {super.key});

  /// Yang tampil hari ini, dari [habitsShownOn].
  final List<HabitHistory> habits;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final collapsed = ref.watch(collapsedSectionsProvider).contains(_section);
    return Fold(
      visible: habits.isNotEmpty,
      child: Column(
        children: [
          _Heading(
            info: _countLabel(
              AppLocalizations.of(context),
              habits,
              ref.watch(currentDayProvider),
            ),
            collapsed: collapsed,
          ),
          Fold(
            visible: !collapsed,
            child: Column(
              children: [
                for (final (i, history) in habits.indexed) ...[
                  if (i > 0)
                    Divider(
                      height: 1,
                      indent: 20,
                      endIndent: 16,
                      color: context.relic.divider,
                    ),
                  _TodayRow(
                    history,
                    key: ValueKey(history.habit.id),
                    scale: 0.68,
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// Bingkai "Habit hari ini" di kolom kanan versi komputer, setinggi [height].
/// Habit yang tidak muat digulir di dalam bingkainya.
class HabitsTodayPanel extends ConsumerWidget {
  const HabitsTodayPanel({super.key, required this.height});

  final double height;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final today = ref.watch(currentDayProvider);
    final loaded = switch (ref.watch(syncStateProvider)) {
      AsyncData(:final value) => value.loaded,
      _ => false,
    };
    final all = ref.watch(habitsProvider).value;
    final habits = habitsShownOn(all ?? const [], today);
    final collapsed = ref.watch(collapsedSectionsProvider).contains(_section);

    // Daftar kosong baru bisa dipercaya setelah data akunnya terunduh.
    if (all == null || all.isEmpty && !loaded) return SizedBox(height: height);
    if (all.isEmpty) {
      return SizedBox(
        height: height,
        child: RelicPanel(
          padding: const EdgeInsets.fromLTRB(16, 14, 16, 16),
          child: Column(
            children: [
              RelicSectionTitle(l10n.habitsTodayTitle),
              const Expanded(child: _NoHabitsYet()),
            ],
          ),
        ),
      );
    }
    return SizedBox(
      height: height,
      child: RelicPanel(
        padding: const EdgeInsets.fromLTRB(0, 8, 0, 12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _Heading(
              info: _countLabel(l10n, habits, today),
              collapsed: collapsed,
            ),
            Expanded(
              child: AnimatedOpacity(
                opacity: collapsed ? 0 : 1,
                duration: MediaQuery.disableAnimationsOf(context)
                    ? Duration.zero
                    : foldTime,
                curve: Curves.easeInOut,
                child: IgnorePointer(
                  ignoring: collapsed,
                  child: ExcludeSemantics(
                    excluding: collapsed,
                    child: habits.isEmpty
                        ? Center(
                            child: Text(
                              l10n.habitsNoneToday,
                              style: TextStyle(
                                color: context.relic.textSecondary,
                                fontSize: 14.5,
                              ),
                            ),
                          )
                        : _Rows(habits),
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

/// Barisnya melebar mengisi bingkai kalau habitnya sedikit.
class _Rows extends StatelessWidget {
  const _Rows(this.habits);

  final List<HabitHistory> habits;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, box) => SingleChildScrollView(
      primary: false,
      child: Column(
        children: [
          for (final (i, history) in habits.indexed) ...[
            if (i > 0)
              Divider(
                height: 1,
                indent: 20,
                endIndent: 16,
                color: context.relic.divider,
              ),
            _TodayRow(
              history,
              key: ValueKey(history.habit.id),
              scale: 0.82,
              minHeight: math.min(86, box.maxHeight / habits.length - 1),
            ),
          ],
        ],
      ),
    ),
  );
}

/// Nama habit di kiri, tombolnya di kanan. Namanya ditekan untuk membuka
/// detailnya.
class _TodayRow extends StatelessWidget {
  const _TodayRow(
    this.history, {
    super.key,
    required this.scale,
    this.minHeight = 0,
  });

  final HabitHistory history;
  final double scale;
  final double minHeight;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final c = context.relic;
    final habit = history.habit;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 8),
      child: OpenedHabitFrame(
        id: habit.id,
        child: ConstrainedBox(
          constraints: BoxConstraints(minHeight: math.max(0, minHeight)),
          child: Row(
            children: [
              Expanded(
                child: MergeSemantics(
                  child: Semantics(
                    button: true,
                    child: InkWell(
                      onTap: () => openHabitDetail(context, habit.id),
                      child: ConstrainedBox(
                        constraints: const BoxConstraints(minHeight: 52),
                        child: Padding(
                          padding: const EdgeInsets.fromLTRB(12, 5, 8, 5),
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                habit.name,
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  color: c.text,
                                  fontSize: 15.5,
                                  height: 1.25,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                              Text(
                                habit.type == HabitType.temptation
                                    ? l10n.habitCleanInfo(
                                        habit.type.label(l10n),
                                        history.streak,
                                      )
                                    : l10n.habitStreakInfo(
                                        habit.type.label(l10n),
                                        history.streak,
                                      ),
                                style: TextStyle(
                                  color: c.textSecondary,
                                  fontSize: 13,
                                  height: 1.25,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
              HabitButtons(
                history: history,
                day: history.today,
                scale: scale,
                onMarked: (mark) => encourageAfter(context, history, mark),
              ),
              const SizedBox(width: 4),
            ],
          ),
        ),
      ),
    );
  }
}

class _NoHabitsYet extends StatelessWidget {
  const _NoHabitsYet();

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final c = context.relic;
    return Center(
      child: SingleChildScrollView(
        primary: false,
        child: Column(
          children: [
            RelicMedallion(icon: Icons.autorenew, size: 62, color: c.accent),
            const SizedBox(height: 12),
            Text(
              l10n.noHabits,
              style: TextStyle(
                color: c.text,
                fontSize: 17,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 2),
            Text(
              l10n.startSmall,
              textAlign: TextAlign.center,
              style: TextStyle(color: c.textSecondary, fontSize: 14),
            ),
            const SizedBox(height: 14),
            SizedBox(
              width: 220,
              child: RelicButton(
                label: l10n.addHabit,
                primary: false,
                onPressed: () => showHabitSheet(context),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Ikrar kemarin yang belum diisi, di langkah pertama Rencanakan Hari Ini.
/// Pilihannya baru disimpan bersama langkahnya.
class UnfilledVows extends StatelessWidget {
  const UnfilledVows({
    super.key,
    required this.vows,
    required this.marks,
    required this.onChanged,
  });

  final List<HabitHistory> vows;

  /// Pilihan sementara, menurut ID habitnya.
  final Map<String, HabitMark> marks;
  final void Function(String id, HabitMark? mark) onChanged;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final c = context.relic;
    return RelicPanel(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const SizedBox(height: 4),
          RelicSectionTitle(l10n.vowsUnfilled, info: '${vows.length}'),
          for (final (i, history) in vows.indexed) ...[
            if (i > 0) Divider(height: 1, color: c.divider),
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 6),
              child: Row(
                children: [
                  if (wideLayout(context)) ...[
                    RelicMedallion(
                      icon: habitIcon(history.habit.icon),
                      size: 44,
                      color: c.accent,
                    ),
                    const SizedBox(width: 12),
                  ],
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          history.habit.name,
                          style: TextStyle(
                            color: c.text,
                            fontSize: 15.5,
                            height: 1.25,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        Text(
                          l10n.vowYesterday,
                          style: TextStyle(
                            color: c.textSecondary,
                            fontSize: 13,
                            height: 1.25,
                          ),
                        ),
                      ],
                    ),
                  ),
                  HabitPlates(
                    habit: history.habit,
                    mark: marks[history.habit.id],
                    onChanged: (mark) => onChanged(history.habit.id, mark),
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }
}

/// Pengingat habit di langkah terakhir Rencanakan Hari Ini. Tidak bisa
/// ditekan. Tidak tampil kalau hari ini tidak ada yang perlu dijalankan.
class HabitReminder extends ConsumerWidget {
  const HabitReminder({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final today = ref.watch(currentDayProvider);
    final names = [
      for (final history in habitsShownOn(
        ref.watch(habitsProvider).value ?? const [],
        today,
      ))
        if (history.habit.type != HabitType.temptation) history.habit.name,
    ];
    if (names.isEmpty) return const SizedBox.shrink();
    final c = context.relic;
    return Padding(
      padding: const EdgeInsets.only(top: 22),
      child: RelicPanel(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            RelicSectionTitle(
              AppLocalizations.of(context).dontForgetHabits,
              info: '${names.length}',
            ),
            const SizedBox(height: 10),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final name in names)
                  DecoratedBox(
                    decoration: ShapeDecoration(
                      color: c.panel,
                      shape: cutCorners(8, color: c.chipBorder, width: 1.3),
                    ),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 7,
                      ),
                      child: Text(
                        name,
                        style: TextStyle(
                          color: c.text,
                          fontSize: 13.5,
                          fontWeight: FontWeight.w500,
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
