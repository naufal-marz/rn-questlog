import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/device/wide_layout.dart';
import '../../core/l10n/app_localizations.dart';
import '../../core/navigation/page_transitions.dart';
import '../../core/theme/app_theme.dart';
import '../../core/theme/relic_colors.dart';
import '../../core/widgets/relic_button.dart';
import '../../core/widgets/relic_confirm.dart';
import '../../core/widgets/relic_footer.dart';
import '../../core/widgets/relic_header.dart';
import '../../core/widgets/relic_medallion.dart';
import '../../core/widgets/relic_options.dart';
import '../../core/widgets/relic_page.dart';
import '../../core/widgets/relic_panel.dart';
import '../../core/widgets/relic_progress_line.dart';
import '../../core/widgets/relic_shapes.dart';
import '../../core/widgets/relic_sheet.dart';
import '../../game/habit_history.dart';
import '../kategori/category_repository.dart';
import 'habit.dart';
import 'habit_buttons.dart';
import 'habit_calendar.dart';
import 'habit_labels.dart';
import 'habit_repository.dart';
import 'habit_row.dart';
import 'habit_sheet.dart';

/// Layar 16 Detail Habit: halaman sendiri di HP, panel kanan di komputer.
Future<void> openHabitDetail(BuildContext context, String id) async {
  if (!wideLayout(context)) return context.push<void>('/habit/$id');
  final page = context;
  // Panel yang lama ditutup dulu, supaya bingkai barisnya tidak ikut terhapus.
  closeSidePanel();
  openedHabit.value = id;
  await showRelicSheet<void>(
    context,
    side: true,
    builder: (_) => _Watch(
      id: id,
      builder: (context, history) => Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SheetTitle(AppLocalizations.of(context).habitDetail),
          _PanelTitle(history.habit),
          const SizedBox(height: 14),
          _Streak(history),
          Divider(height: 20, color: context.relic.divider),
          _Calendar(history),
          const SizedBox(height: 12),
          _Yesterday(history),
          _Encouragement(history),
        ],
      ),
    ),
    footer: (_) => _Watch(
      id: id,
      builder: (context, history) => Consumer(
        builder: (context, ref, _) => Row(
          children: [
            Expanded(
              flex: 2,
              child: RelicButton(
                label: AppLocalizations.of(context).deleteChoice,
                primary: false,
                oneLine: true,
                onPressed: () => _delete(context, ref, history.habit),
              ),
            ),
            Expanded(
              flex: 3,
              child: RelicButton(
                label: AppLocalizations.of(context).editHabit,
                oneLine: true,
                onPressed: () => showHabitSheet(page, editing: history),
              ),
            ),
          ],
        ),
      ),
    ),
  );
  if (openedHabit.value == id) openedHabit.value = null;
}

Future<void> _delete(BuildContext context, WidgetRef ref, Habit habit) async {
  final l10n = AppLocalizations.of(context);
  final yes = await showRelicConfirm(
    context,
    title: l10n.habitDeleteTitle,
    question: habit.name,
    note: l10n.habitDeleteNote,
    confirmLabel: l10n.habitDeleteConfirm,
  );
  if (!yes || !context.mounted) return;
  // Halaman dan panelnya menutup sendiri setelah habitnya hilang.
  await (await ref.read(habitRepositoryProvider.future)).delete(habit.id);
}

/// Perjalanan habit [id]. Kosong kalau belum terbaca atau sudah dihapus.
HabitHistory? _find(AsyncValue<List<HabitHistory>> habits, String id) =>
    habits.value?.where((history) => history.habit.id == id).firstOrNull;

/// Isi panel kanan. Menutup panelnya kalau habitnya dihapus.
class _Watch extends ConsumerStatefulWidget {
  const _Watch({required this.id, required this.builder});

  final String id;
  final Widget Function(BuildContext context, HabitHistory history) builder;

  @override
  ConsumerState<_Watch> createState() => _WatchState();
}

class _WatchState extends ConsumerState<_Watch> {
  HabitHistory? _last;

  @override
  Widget build(BuildContext context) {
    final habits = ref.watch(habitsProvider);
    final history = _find(habits, widget.id);
    if (history == null && habits is AsyncData) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted && openedHabit.value == widget.id) closeSidePanel();
      });
    }
    // Isi terakhirnya tetap tampil selama panelnya memudar.
    _last = history ?? _last;
    return _last == null
        ? const SizedBox.shrink()
        : widget.builder(context, _last!);
  }
}

/// Halaman Detail Habit di HP.
class HabitDetailScreen extends ConsumerStatefulWidget {
  const HabitDetailScreen({super.key, required this.id});

  final String id;

  @override
  ConsumerState<HabitDetailScreen> createState() => _HabitDetailScreenState();
}

enum _Action { edit, delete }

class _HabitDetailScreenState extends ConsumerState<HabitDetailScreen> {
  HabitHistory? _last;
  var _closed = false;

  /// Alamat yang tidak ada: ditunggu sebentar, lalu ditutup.
  Timer? _unknown;

  @override
  void dispose() {
    _unknown?.cancel();
    super.dispose();
  }

  void _close() {
    if (_closed || !mounted) return;
    _closed = true;
    context.canPop() ? context.pop() : context.go('/habit');
  }

  Future<void> _showMenu(HabitHistory history) async {
    final l10n = AppLocalizations.of(context);
    final action = await showRelicMenu<_Action>(
      context,
      title: history.habit.name,
      items: [
        (
          value: _Action.edit,
          icon: Icons.edit_outlined,
          label: l10n.editHabit,
          danger: false,
        ),
        (
          value: _Action.delete,
          icon: Icons.delete_outline,
          label: l10n.habitDeleteConfirm,
          danger: true,
        ),
      ],
    );
    if (action == null || !mounted) return;
    switch (action) {
      case _Action.edit:
        await showHabitSheet(context, editing: history);
      case _Action.delete:
        await _delete(context, ref, history.habit);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final habits = ref.watch(habitsProvider);
    final found = _find(habits, widget.id);
    if (found == null && habits is AsyncData && _last != null) {
      WidgetsBinding.instance.addPostFrameCallback((_) => _close());
    }
    // Isi terakhirnya tetap tampil selama halamannya pergi setelah dihapus.
    final history = _last = found ?? _last;
    if (history == null && habits is AsyncData) {
      _unknown ??= Timer(unknownPageWait, _close);
    } else {
      _unknown?.cancel();
      _unknown = null;
    }
    final categories = ref.watch(categoriesProvider).value ?? const [];

    return RelicPage(
      tab: 2,
      title: history == null ? '' : _short(history.habit.name),
      subtitle: history == null
          ? null
          : habitInfo(history.habit, l10n, categories: categories),
      leading: RelicRoundButton(
        icon: Icons.chevron_left,
        tooltip: l10n.back,
        onPressed: _close,
      ),
      trailing: RelicRoundButton(
        icon: Icons.more_horiz,
        tooltip: l10n.habitMenu,
        onPressed: history == null ? null : () => _showMenu(history),
      ),
      footer: history == null
          ? null
          : RelicFooter(
              secondaryLabel: l10n.deleteChoice,
              onSecondary: () => _delete(context, ref, history.habit),
              label: l10n.editHabit,
              onPressed: () => showHabitSheet(context, editing: history),
            ),
      slivers: [
        if (history != null)
          SliverToBoxAdapter(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                RelicPanel(
                  padding: const EdgeInsets.fromLTRB(20, 14, 20, 14),
                  child: _Streak(history),
                ),
                const SizedBox(height: 18),
                RelicPanel(
                  padding: const EdgeInsets.fromLTRB(12, 6, 12, 14),
                  child: _Calendar(history),
                ),
                const SizedBox(height: 16),
                _Yesterday(history),
                _Encouragement(history),
              ],
            ),
          ),
      ],
    );
  }

  /// Judul header mengecil supaya muat, jadi yang terlalu panjang dipotong.
  static String _short(String name) =>
      name.characters.length <= 24 ? name : '${name.characters.take(23)}…';
}

/// Ikon, nama, dan rincian di atas panel kanan.
class _PanelTitle extends ConsumerWidget {
  const _PanelTitle(this.habit);

  final Habit habit;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final c = context.relic;
    return Row(
      children: [
        RelicMedallion(icon: habitIcon(habit.icon), size: 48, color: c.accent),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                habit.name,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontFamily: titleFont,
                  color: c.goldTitle,
                  fontSize: 20,
                  height: 1.2,
                  fontWeight: FontWeight.w700,
                ),
              ),
              Text(
                habitInfo(
                  habit,
                  AppLocalizations.of(context),
                  categories: ref.watch(categoriesProvider).value ?? const [],
                ),
                style: TextStyle(color: c.textSecondary, fontSize: 13),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

/// Streak sekarang, rekor, dan jarak ke bonus berikutnya.
class _Streak extends StatelessWidget {
  const _Streak(this.history);

  final HabitHistory history;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final c = context.relic;
    final streak = history.streak;
    final next = history.nextBonus;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            StreakFlame(size: 28, lit: streak > 0),
            const SizedBox(width: 8),
            Text(
              '$streak',
              style: TextStyle(
                fontFamily: titleFont,
                color: c.text,
                fontSize: 32,
                height: 1.1,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(width: 9),
            Expanded(
              child: Text(
                history.habit.type == HabitType.temptation
                    ? l10n.cleanDays
                    : history.countsTimes
                    ? l10n.timesInRow
                    : l10n.daysInRow,
                style: TextStyle(color: c.text, fontSize: 15.5),
              ),
            ),
            const SizedBox(width: 8),
            Flexible(
              child: Text(
                history.bestLabel(l10n),
                textAlign: TextAlign.end,
                style: TextStyle(
                  color: c.goldTitle,
                  fontSize: 14.5,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ],
        ),
        if (history.habit.type.hasBonus) ...[
          const SizedBox(height: 8),
          RelicProgressLine(value: next == null ? 1 : streak / next),
          const SizedBox(height: 4),
          Text(
            next == null
                ? l10n.allBonuses
                : l10n.toNextBonus(next - streak, habitBonuses[next]!, next),
            style: TextStyle(color: c.textSecondary, fontSize: 13.5),
          ),
        ],
      ],
    );
  }
}

class _Calendar extends StatelessWidget {
  const _Calendar(this.history);

  final HabitHistory history;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final type = history.habit.type;
    // Latihan yang terlewat tidak ditandai.
    final quiet = type == HabitType.training;
    final slip = type == HabitType.temptation;
    return Column(
      children: [
        MarkedCalendar(
          key: ValueKey(history.habit.id),
          first: history.habit.start,
          today: history.today,
          labelOf: (day) => habitDayLabel(history, day, l10n),
          markOf: (day) => switch (history.on(day)) {
            HabitDay.kept => DayMark.done,
            HabitDay.missed when !quiet => DayMark.missed,
            HabitDay.pending when !quiet => DayMark.pending,
            _ => DayMark.none,
          },
        ),
        const SizedBox(height: 10),
        MarkLegend([
          (DayMark.done, slip ? l10n.markClean : l10n.markKept),
          if (!quiet)
            (DayMark.missed, slip ? l10n.markSlipped : l10n.markMissed),
          if (type == HabitType.vow) (DayMark.pending, l10n.markPending),
        ]),
      ],
    );
  }
}

/// Mengisi atau memperbaiki catatan kemarin. Tidak tampil kalau kemarin tidak
/// perlu dicatat.
class _Yesterday extends StatelessWidget {
  const _Yesterday(this.history);

  final HabitHistory history;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final c = context.relic;
    final day = history.yesterday;
    final filled = history.marks.containsKey(day);
    if (!filled && history.on(day) == HabitDay.off) {
      return const SizedBox.shrink();
    }
    final (title, note) = switch (history.habit.type) {
      _ when filled => (l10n.yesterdayFilled, l10n.yesterdayFilledNote),
      HabitType.temptation => (l10n.yesterdayClean, l10n.yesterdayCleanNote),
      _ => (l10n.yesterdayUnfilled, l10n.yesterdayNote),
    };
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: DecoratedBox(
        decoration: ShapeDecoration(
          color: c.panel,
          shape: cutCorners(
            12,
            color: filled ? c.chipBorder : c.accent,
            width: 1.5,
          ),
        ),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 4, 8, 4),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: TextStyle(
                        color: c.text,
                        fontSize: 15.5,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    Text(
                      note,
                      style: TextStyle(color: c.textSecondary, fontSize: 13.5),
                    ),
                  ],
                ),
              ),
              HabitButtons(history: history, day: day),
            ],
          ),
        ),
      ),
    );
  }
}

/// Pesan yang menyemangati setelah streaknya putus atau jalan lagi.
class _Encouragement extends StatelessWidget {
  const _Encouragement(this.history);

  final HabitHistory history;

  @override
  Widget build(BuildContext context) {
    // Latihan yang terlewat tidak disinggung.
    if (!history.hasBroken || !history.habit.type.hasBonus) {
      return const SizedBox.shrink();
    }
    final l10n = AppLocalizations.of(context);
    final c = context.relic;
    final (title, body) = history.streak == 0
        ? (l10n.streakLostTitle, l10n.streakLostBody)
        : (l10n.comebackTitle, l10n.comebackBody);
    return DecoratedBox(
      decoration: BoxDecoration(
        color: c.glow,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 11, 16, 12),
        child: Row(
          children: [
            Icon(Icons.favorite_border, size: 22, color: c.accent),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: TextStyle(
                      color: c.text,
                      fontSize: 15,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  Text(body, style: TextStyle(color: c.text, fontSize: 13.5)),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
