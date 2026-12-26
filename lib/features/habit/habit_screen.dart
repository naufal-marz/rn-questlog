import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../core/device/phone_design.dart';
import '../../core/device/wide_layout.dart';
import '../../core/l10n/app_localizations.dart';
import '../../core/sync/sync_service.dart';
import '../../core/theme/relic_colors.dart';
import '../../core/time/current_day.dart';
import '../../core/widgets/dashed_box.dart';
import '../../core/widgets/loading/loading_area.dart';
import '../../core/widgets/relic_medallion.dart';
import '../../core/widgets/relic_page.dart';
import '../../core/widgets/relic_panel.dart';
import '../../game/habit_history.dart';
import '../kategori/category_repository.dart';
import 'habit.dart';
import 'habit_labels.dart';
import 'habit_repository.dart';
import 'habit_row.dart';
import 'habit_sheet.dart';
import 'habit_summary.dart';

/// Layar 14 Habit. Di komputer terbagi tiga: menu, daftar habit, dan
/// Ringkasan. Panel Tambah dan Detail menutupi Ringkasan saja.
class HabitScreen extends ConsumerWidget {
  const HabitScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final today = ref.watch(currentDayProvider);
    final wide = wideLayout(context);
    final loaded = switch (ref.watch(syncStateProvider)) {
      AsyncData(:final value) => value,
      _ => null,
    };
    final state = ref.watch(habitsProvider);
    final habits = state.value;
    // Daftar kosong baru bisa dipercaya setelah data akunnya terunduh.
    final ready =
        habits != null && ((loaded?.loaded ?? false) || habits.isNotEmpty);

    return RelicPage(
      tab: 2,
      shrinks: phoneDesign,
      title: l10n.tabHabit,
      subtitle: DateFormat('EEEE, d MMMM', l10n.localeName).format(today),
      wide: WidePage(
        maxWidth: 860,
        aside: !ready
            ? const SizedBox.shrink()
            : habits.isEmpty
            ? const _Examples()
            : HabitOverview(habits, today: today),
      ),
      slivers: [
        LoadingArea(
          ready: ready,
          failed: state is AsyncError,
          progress: loaded?.progress,
          onRetry: () async {
            if (ref.read(syncServiceProvider) case AsyncData(:final value)) {
              ref.invalidate(habitRepositoryProvider);
              await value.refresh();
            } else {
              ref.invalidate(syncServiceProvider);
            }
          },
          sliver: (_) => SliverToBoxAdapter(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (habits!.isEmpty) ...[
                  _NoHabits(wide: wide),
                  if (!wide) const SizedBox(height: 20),
                  if (!wide) const _Examples(),
                ] else ...[
                  if (!wide) ...[
                    HabitSummary(habits, today: today),
                    const SizedBox(height: 14),
                  ],
                  for (final type in HabitType.values)
                    _Section(
                      type: type,
                      habits: [
                        for (final history in habits)
                          if (history.habit.type == type) history,
                      ],
                    ),
                ],
              ],
            ),
          ),
        ),
      ],
    );
  }
}

/// Satu bingkai untuk tiap tipe. Tidak tampil kalau belum ada habitnya.
class _Section extends StatelessWidget {
  const _Section({required this.type, required this.habits});

  final HabitType type;
  final List<HabitHistory> habits;

  @override
  Widget build(BuildContext context) {
    if (habits.isEmpty) return const SizedBox.shrink();
    final l10n = AppLocalizations.of(context);
    return Padding(
      padding: const EdgeInsets.only(bottom: 18),
      child: RelicPanel(
        padding: const EdgeInsets.fromLTRB(10, 12, 10, 8),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 8),
              child: RelicSectionTitle(type.label(l10n), info: type.hint(l10n)),
            ),
            const SizedBox(height: 2),
            for (final (i, history) in habits.indexed) ...[
              if (i > 0)
                Divider(
                  height: 5,
                  indent: 60,
                  endIndent: 66,
                  color: context.relic.divider,
                ),
              HabitRow(history, key: ValueKey(history.habit.id)),
            ],
          ],
        ),
      ),
    );
  }
}

class _NoHabits extends StatelessWidget {
  const _NoHabits({required this.wide});

  final bool wide;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final c = context.relic;
    return DashedBox(
      color: c.chipBorder,
      child: ConstrainedBox(
        constraints: BoxConstraints(minHeight: wide ? 420 : 0),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 20, 20, 22),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                l10n.noHabits,
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: c.text,
                  fontSize: 17,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                wide ? l10n.noHabitsWide : l10n.noHabitsPhone,
                textAlign: TextAlign.center,
                style: TextStyle(color: c.textSecondary, fontSize: 14),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Contoh habit yang membuka formulir terisi, tinggal disimpan.
class _Examples extends ConsumerWidget {
  const _Examples();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final c = context.relic;
    final categories = ref.watch(categoriesProvider).value ?? const [];
    String? category(String key) => categories
        .where((category) => category.defaultKey == key)
        .firstOrNull
        ?.id;

    HabitDraft example(int index) => switch (index) {
      0 => HabitDraft(
        name: l10n.exampleReading,
        icon: 'book',
        categoryId: category('study'),
      ),
      1 => HabitDraft(
        name: l10n.exampleMedicine,
        icon: 'pill',
        type: HabitType.vow,
        categoryId: category('health'),
      ),
      _ => HabitDraft(
        name: l10n.exampleLateNight,
        icon: 'moon',
        type: HabitType.temptation,
        categoryId: category('health'),
      ),
    };

    return RelicPanel(
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          RelicSectionTitle(l10n.habitExamples),
          const SizedBox(height: 8),
          for (var i = 0; i < 3; i++) ...[
            if (i > 0) Divider(height: 1, indent: 54, color: c.divider),
            MergeSemantics(
              child: Semantics(
                button: true,
                child: InkWell(
                  onTap: () => showHabitSheet(context, example: example(i)),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(vertical: 7),
                    child: Row(
                      children: [
                        RelicMedallion(
                          icon: habitIcon(example(i).icon),
                          size: 42,
                          color: c.accent,
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                example(i).name,
                                style: TextStyle(
                                  color: c.text,
                                  fontSize: 15.5,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                              Text(
                                example(i).type.label(l10n),
                                style: TextStyle(
                                  color: c.textSecondary,
                                  fontSize: 13,
                                ),
                              ),
                            ],
                          ),
                        ),
                        Icon(Icons.add, size: 20, color: c.accent),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}
