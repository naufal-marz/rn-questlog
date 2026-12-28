import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../../core/device/wide_layout.dart';
import '../../core/l10n/app_localizations.dart';
import '../../core/theme/app_theme.dart';
import '../../core/theme/relic_colors.dart';
import '../../core/time/current_day.dart';
import '../../core/time/dates.dart';
import '../../core/widgets/relic_date_picker.dart';
import '../../core/widgets/relic_button.dart';
import '../../core/widgets/relic_calendar.dart';
import '../../core/widgets/relic_footer.dart';
import '../../core/widgets/relic_header.dart';
import '../../core/widgets/relic_medallion.dart';
import '../../core/widgets/relic_page.dart';
import '../../core/widgets/relic_panel.dart';
import '../../core/widgets/relic_shapes.dart';
import '../kategori/category_repository.dart';
import '../minggu/viewed_week.dart';
import '../tugas/task_labels.dart';
import 'pack_parts.dart';
import 'quest_pack.dart';

/// Hari mulai yang disarankan: di minggu [viewed] kalau belum lewat, atau
/// minggu berikutnya.
DateTime suggestedStart(QuestPack pack, DateTime viewed, DateTime today) {
  final day = addDays(viewed, pack.startDay - 1);
  if (!day.isBefore(today)) return day;
  final thisWeek = addDays(mondayOf(today), pack.startDay - 1);
  return thisWeek.isBefore(today) ? addDays(thisWeek, 7) : thisWeek;
}

/// Layar 06-2 Paket Persiapan: quest yang tersebar ke beberapa hari.
class PaketPersiapanScreen extends ConsumerStatefulWidget {
  const PaketPersiapanScreen({super.key});

  @override
  ConsumerState<PaketPersiapanScreen> createState() =>
      _PaketPersiapanScreenState();
}

class _PaketPersiapanScreenState extends ConsumerState<PaketPersiapanScreen> {
  var _pack = prepPacks.first;

  /// Semua quest dicentang sejak awal.
  final _skipped = <PackQuest>{};

  /// Kosong selama pengguna belum memilih sendiri.
  DateTime? _chosen;
  var _saving = false;

  /// Baris tempat hari terakhir ditulis.
  int get _lastMark =>
      _pack.quests.indexWhere((quest) => quest.day == _pack.days - 1);

  List<PackQuest> get _picked => [
    for (final quest in _pack.quests)
      if (!_skipped.contains(quest)) quest,
  ];

  Future<void> _pickStart(DateTime start) async {
    final choice = await showRelicDatePicker(
      context,
      title: AppLocalizations.of(context).pickDayTitle,
      initial: start,
    );
    final day = choice?.value;
    if (day != null) setState(() => _chosen = day);
  }

  Future<void> _add(DateTime start) async {
    final l10n = AppLocalizations.of(context);
    final today = ref.read(currentDayProvider);
    final messenger = ScaffoldMessenger.of(context);
    final quests = _picked;
    setState(() => _saving = true);
    try {
      await takeQuests(
        ref,
        l10n,
        quests,
        dayOf: (quest) => addDays(start, quest.day),
      );
    } finally {
      if (mounted) setState(() => _saving = false);
    }
    messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(l10n.questsAdded(quests.length))));
    if (!mounted) return;
    // Weekly dibuka di minggu quest pertamanya.
    final monday = mondayOf(addDays(start, quests.first.day));
    ref
        .read(viewedWeekProvider.notifier)
        .show(daysBetween(mondayOf(today), monday) ~/ 7);
    ref.read(weeklyTabProvider.notifier).show(WeeklyTab.week);
    context.go('/weekly');
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final c = context.relic;
    ref.watch(categoriesProvider); // Dimuat sebelum tombolnya ditekan.
    final today = ref.watch(currentDayProvider);
    final start =
        _chosen ?? suggestedStart(_pack, ref.watch(viewedWeekProvider), today);
    final picked = _picked;
    final xpOf = ref.watch(questXpProvider);
    final xp = picked.fold(0, (sum, quest) => sum + xpOf(quest));
    final add = picked.isEmpty || _saving ? null : () => _add(start);
    final label = l10n.addQuests(picked.length);

    return RelicPage(
      tab: 1,
      title: l10n.prepPack,
      leading: RelicRoundButton(
        icon: Icons.chevron_left,
        tooltip: l10n.back,
        onPressed: () =>
            context.canPop() ? context.pop() : context.go('/weekly'),
      ),
      footer: RelicFooter(label: label, onPressed: add),
      wide: WidePage(
        aside: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            RelicSectionTitle(l10n.startWhich),
            const SizedBox(height: 10),
            RelicCalendar(
              // Bulannya ikut pindah saat hari mulainya berubah sendiri.
              key: ValueKey((start.year, start.month)),
              selected: start,
              through: addDays(start, _pack.days - 1),
              first: today,
              onPicked: (day) => setState(() => _chosen = day),
            ),
            const SizedBox(height: 16),
            Text(
              '${DateFormat.MMMEd(l10n.localeName).format(start)} – '
              '${DateFormat.MMMEd(l10n.localeName).format(addDays(start, _pack.days - 1))}',
              textAlign: TextAlign.center,
              style: TextStyle(
                color: c.text,
                fontSize: 15,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 4),
            XpText(
              '${l10n.questCount(picked.length)}, ${l10n.xpReward(xp)}',
              size: 23,
            ),
            const SizedBox(height: 8),
            Text(
              l10n.uncheckHint,
              textAlign: TextAlign.center,
              style: TextStyle(color: c.textSecondary, fontSize: 14),
            ),
            const SizedBox(height: 16),
            RelicButton(label: label, onPressed: add),
          ],
        ),
      ),
      slivers: [
        SliverToBoxAdapter(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              PackTabs(
                packs: prepPacks,
                selected: _pack,
                onChanged: (pack) => setState(() => _pack = pack),
              ),
              const SizedBox(height: 8),
              if (!wideLayout(context)) ...[
                _StartCard(start, onTap: () => _pickStart(start)),
                const SizedBox(height: 18),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 4),
                  child: RelicSectionTitle(
                    l10n.spreadOver(_pack.days),
                    info: l10n.questCount(picked.length),
                  ),
                ),
                const SizedBox(height: 10),
              ],
              for (final (i, quest) in _pack.quests.indexed)
                _QuestRow(
                  quest,
                  // Hari yang sama cukup ditulis sekali.
                  day: i > 0 && _pack.quests[i - 1].day == quest.day
                      ? null
                      : addDays(start, quest.day),
                  // Garisnya hanya di antara hari pertama dan terakhir.
                  above: i > 0 && i <= _lastMark,
                  below: i < _lastMark,
                  picked: !_skipped.contains(quest),
                  onTap: () => setState(
                    () => _skipped.contains(quest)
                        ? _skipped.remove(quest)
                        : _skipped.add(quest),
                  ),
                ),
              if (!wideLayout(context)) ...[
                const SizedBox(height: 14),
                Text(
                  l10n.uncheckHint,
                  textAlign: TextAlign.center,
                  style: TextStyle(color: c.textSecondary, fontSize: 14),
                ),
              ],
            ],
          ),
        ),
      ],
    );
  }
}

class _StartCard extends StatelessWidget {
  const _StartCard(this.start, {required this.onTap});

  final DateTime start;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final c = context.relic;
    return Semantics(
      button: true,
      child: Material(
        color: c.panel,
        shape: cutCorners(13, color: c.gold, width: 1.6),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 18, 12),
            child: Row(
              children: [
                RelicMedallion(
                  icon: Icons.calendar_today_outlined,
                  size: 42,
                  color: c.accent,
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        l10n.startDay,
                        style: TextStyle(color: c.textSecondary, fontSize: 14),
                      ),
                      Text(
                        DateFormat.MMMMEEEEd(l10n.localeName).format(start),
                        style: TextStyle(
                          color: c.text,
                          fontSize: 16.5,
                          height: 1.25,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                Text(
                  l10n.change,
                  style: TextStyle(
                    color: c.accent,
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Satu quest di garis waktu, dengan harinya di kiri.
class _QuestRow extends ConsumerWidget {
  const _QuestRow(
    this.quest, {
    required this.day,
    required this.above,
    required this.below,
    required this.picked,
    required this.onTap,
  });

  final PackQuest quest;
  final DateTime? day;
  final bool above;
  final bool below;
  final bool picked;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final c = context.relic;
    final line = SizedBox(width: 3, child: ColoredBox(color: c.accent));
    const none = SizedBox(width: 3);

    return IntrinsicHeight(
      child: Row(
        children: [
          SizedBox(
            width: 58,
            child: Stack(
              alignment: Alignment.center,
              children: [
                Column(
                  children: [
                    Expanded(child: above ? line : none),
                    Expanded(child: below ? line : none),
                  ],
                ),
                if (day case final day?) _DayMark(day),
              ],
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 6),
              child: Semantics(
                button: true,
                checked: picked,
                child: AnimatedOpacity(
                  duration: MediaQuery.disableAnimationsOf(context)
                      ? Duration.zero
                      : const Duration(milliseconds: 180),
                  opacity: picked ? 1 : 0.6,
                  child: Material(
                    color: c.panel,
                    shape: cutCorners(12, color: c.chipBorder, width: 1.3),
                    clipBehavior: Clip.antiAlias,
                    child: InkWell(
                      onTap: onTap,
                      child: Padding(
                        padding: const EdgeInsets.fromLTRB(16, 13, 16, 13),
                        child: Row(
                          children: [
                            QuestCheck(picked: picked),
                            const SizedBox(width: 14),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    quest.title(l10n),
                                    style: TextStyle(
                                      color: c.text,
                                      fontSize: 16,
                                      height: 1.25,
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                  Text(
                                    '${quest.difficulty.label(l10n)} · '
                                    '${l10n.xpAmount(ref.watch(questXpProvider)(quest))}',
                                    style: TextStyle(
                                      color: c.textSecondary,
                                      fontSize: 13.5,
                                    ),
                                  ),
                                ],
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
          ),
        ],
      ),
    );
  }
}

class _DayMark extends StatelessWidget {
  const _DayMark(this.day);

  final DateTime day;

  @override
  Widget build(BuildContext context) {
    final c = context.relic;
    final locale = AppLocalizations.of(context).localeName;
    return Semantics(
      label: DateFormat.MMMMEEEEd(locale).format(day),
      excludeSemantics: true,
      child: DecoratedBox(
        decoration: ShapeDecoration(
          color: c.panel,
          shape: cutCorners(17, color: c.gold, width: 1.5),
          shadows: [BoxShadow(color: c.glow, spreadRadius: 3)],
        ),
        child: SizedBox.square(
          dimension: 56,
          child: MediaQuery.withNoTextScaling(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  DateFormat.E(locale).format(day),
                  style: TextStyle(
                    color: c.textSecondary,
                    fontSize: 13,
                    height: 1.1,
                  ),
                ),
                Text(
                  '${day.day}',
                  style: TextStyle(
                    fontFamily: titleFont,
                    color: c.text,
                    fontSize: 20,
                    height: 1.1,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
