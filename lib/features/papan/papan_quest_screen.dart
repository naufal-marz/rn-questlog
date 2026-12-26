import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/device/wide_layout.dart';
import '../../core/l10n/app_localizations.dart';
import '../../core/theme/relic_colors.dart';
import '../../core/time/current_day.dart';
import '../../core/widgets/relic_button.dart';
import '../../core/widgets/relic_footer.dart';
import '../../core/widgets/relic_header.dart';
import '../../core/widgets/relic_medallion.dart';
import '../../core/widgets/relic_page.dart';
import '../../core/widgets/relic_panel.dart';
import '../../core/widgets/relic_shapes.dart';
import '../kategori/category_repository.dart';
import '../tugas/task_labels.dart';
import 'pack_parts.dart';
import 'quest_pack.dart';

/// Layar 06 Papan Quest: ide tugas untuk hari ini.
class PapanQuestScreen extends ConsumerStatefulWidget {
  const PapanQuestScreen({super.key});

  @override
  ConsumerState<PapanQuestScreen> createState() => _PapanQuestScreenState();
}

class _PapanQuestScreenState extends ConsumerState<PapanQuestScreen> {
  var _pack = dailyPacks.first;

  /// Boleh campuran dari beberapa paket.
  final _picked = <PackQuest>{};
  var _saving = false;

  void _toggle(PackQuest quest) => setState(
    () => _picked.contains(quest) ? _picked.remove(quest) : _picked.add(quest),
  );

  Future<void> _take() async {
    final l10n = AppLocalizations.of(context);
    final today = ref.read(currentDayProvider);
    final messenger = ScaffoldMessenger.of(context);
    setState(() => _saving = true);
    try {
      await takeQuests(ref, l10n, _picked, dayOf: (_) => today);
    } finally {
      if (mounted) setState(() => _saving = false);
    }
    messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(l10n.questsAdded(_picked.length))));
    if (mounted) context.go('/hari-ini');
  }

  @override
  Widget build(BuildContext context) {
    final xpOf = ref.watch(questXpProvider);
    final xp = _picked.fold(0, (sum, quest) => sum + xpOf(quest));
    final l10n = AppLocalizations.of(context);
    final c = context.relic;
    ref.watch(categoriesProvider); // Dimuat sebelum tombolnya ditekan.
    final wide = wideLayout(context);
    final take = _picked.isEmpty || _saving ? null : _take;
    final quests = _pack.quests;
    final board = _Board(quests: quests, picked: _picked, onTap: _toggle);

    return RelicPage(
      tab: 0,
      title: l10n.questBoard,
      subtitle: l10n.dailyPack,
      leading: RelicRoundButton(
        icon: Icons.chevron_left,
        tooltip: l10n.back,
        onPressed: () =>
            context.canPop() ? context.pop() : context.go('/hari-ini'),
      ),
      footer: RelicFooter(
        label: l10n.takeQuests(_picked.length),
        onPressed: take,
      ),
      wide: WidePage(
        aside: _Picked(
          quests: [..._picked],
          xp: xp,
          button: RelicButton(
            label: l10n.takeQuests(_picked.length),
            onPressed: take,
          ),
        ),
      ),
      slivers: [
        SliverToBoxAdapter(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              PackTabs(
                packs: dailyPacks,
                selected: _pack,
                onChanged: (pack) => setState(() => _pack = pack),
              ),
              const SizedBox(height: 10),
              if (wide)
                board
              else ...[
                RelicPanel(
                  padding: const EdgeInsets.fromLTRB(16, 18, 16, 18),
                  child: board,
                ),
                const SizedBox(height: 16),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 6),
                  child: Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              l10n.questsPicked(_picked.length),
                              style: TextStyle(
                                color: c.text,
                                fontSize: 16,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            Text(
                              l10n.questsGoToday,
                              style: TextStyle(
                                color: c.textSecondary,
                                fontSize: 14,
                              ),
                            ),
                          ],
                        ),
                      ),
                      XpText(l10n.xpReward(xp)),
                    ],
                  ),
                ),
              ],
            ],
          ),
        ),
      ],
    );
  }
}

class _Board extends StatelessWidget {
  const _Board({
    required this.quests,
    required this.picked,
    required this.onTap,
  });

  final List<PackQuest> quests;
  final Set<PackQuest> picked;
  final ValueChanged<PackQuest> onTap;

  @override
  Widget build(BuildContext context) => Column(
    children: [
      for (var i = 0; i < quests.length; i += 2)
        Padding(
          padding: EdgeInsets.only(top: i == 0 ? 0 : 12),
          child: IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                for (final (index, quest) in [
                  quests[i],
                  quests[i + 1],
                ].indexed) ...[
                  if (index > 0) const SizedBox(width: 10),
                  Expanded(
                    child: _QuestCard(
                      quest,
                      picked: picked.contains(quest),
                      onTap: () => onTap(quest),
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
    ],
  );
}

/// Kartu yang ditempel di papan dengan paku emas.
class _QuestCard extends ConsumerWidget {
  const _QuestCard(this.quest, {required this.picked, required this.onTap});

  final PackQuest quest;
  final bool picked;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final c = context.relic;
    return Semantics(
      button: true,
      checked: picked,
      child: Stack(
        fit: StackFit.passthrough,
        clipBehavior: Clip.none,
        children: [
          Material(
            color: picked ? c.glow : c.panel,
            shape: cutCorners(
              13,
              color: picked ? c.accent : c.chipBorder,
              width: picked ? 1.8 : 1.3,
            ),
            clipBehavior: Clip.antiAlias,
            child: InkWell(
              onTap: onTap,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(14, 16, 14, 14),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        RelicMedallion(
                          icon: quest.icon,
                          size: 44,
                          color: c.accent,
                        ),
                        const Spacer(),
                        QuestCheck(picked: picked),
                      ],
                    ),
                    const SizedBox(height: 12),
                    Text(
                      quest.title(l10n),
                      style: TextStyle(
                        color: c.text,
                        fontSize: 16,
                        height: 1.2,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 5),
                    Text(
                      l10n.xpReward(ref.watch(questXpProvider)(quest)),
                      style: TextStyle(
                        color: c.goldTitle,
                        fontSize: 14,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
          Positioned(
            top: -6,
            left: 0,
            right: 0,
            child: Center(
              child: Container(
                width: 13,
                height: 13,
                decoration: ShapeDecoration(
                  color: c.gold,
                  shape: cutCorners(4, color: c.panel, width: 1),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Ringkasan di kanan, di tampilan komputer.
class _Picked extends ConsumerWidget {
  const _Picked({required this.quests, required this.xp, required this.button});

  final List<PackQuest> quests;
  final int xp;
  final Widget button;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final c = context.relic;
    return RelicPanel(
      padding: const EdgeInsets.fromLTRB(20, 14, 20, 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          RelicSectionTitle(l10n.yourQuests, info: '${quests.length}'),
          const SizedBox(height: 10),
          if (quests.isEmpty)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 30),
              child: Text(
                l10n.noQuestPicked,
                textAlign: TextAlign.center,
                style: TextStyle(color: c.textSecondary, fontSize: 15),
              ),
            ),
          for (final (i, quest) in quests.indexed) ...[
            if (i > 0) Divider(height: 1, indent: 52, color: c.divider),
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 9),
              child: Row(
                children: [
                  RelicMedallion(icon: quest.icon, size: 40, color: c.accent),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          quest.title(l10n),
                          style: TextStyle(
                            color: c.text,
                            fontSize: 15.5,
                            height: 1.2,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        Text(
                          quest.difficulty.label(l10n),
                          style: TextStyle(
                            color: c.textSecondary,
                            fontSize: 13,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 8),
                  Text(
                    l10n.xpReward(ref.watch(questXpProvider)(quest)),
                    style: TextStyle(
                      color: c.goldTitle,
                      fontSize: 14,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
              ),
            ),
          ],
          if (quests.isNotEmpty) ...[
            const SizedBox(height: 12),
            DecoratedBox(
              decoration: ShapeDecoration(
                color: c.glow,
                shape: cutCorners(12, color: c.accentSoft, width: 1.2),
              ),
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 18),
                child: Column(
                  children: [
                    Text(
                      l10n.rewardIfDone,
                      style: TextStyle(color: c.text, fontSize: 14.5),
                    ),
                    XpText(l10n.xpReward(xp), size: 34),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 14),
            Text(
              l10n.questsGoToday,
              textAlign: TextAlign.center,
              style: TextStyle(color: c.textSecondary, fontSize: 14),
            ),
          ],
          const SizedBox(height: 16),
          button,
        ],
      ),
    );
  }
}
