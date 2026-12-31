import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/l10n/app_localizations.dart';
import '../../core/theme/app_theme.dart';
import '../../core/theme/relic_colors.dart';
import '../../core/widgets/relic_button.dart';
import '../../core/widgets/relic_medallion.dart';
import '../../core/widgets/relic_shapes.dart';
import '../../core/widgets/relic_sheet.dart';
import '../../game/level.dart';
import '../../game/xp.dart';
import '../kategori/category.dart';
import '../kategori/class_badge.dart';
import '../petunjuk/hint.dart';
import '../petunjuk/hint_anchor.dart';
import '../tugas/task.dart';
import 'settings_parts.dart';
import 'xp_repository.dart';

extension on QuestClass {
  String info(AppLocalizations l10n) => switch (this) {
    QuestClass.scholar => l10n.classScholar,
    QuestClass.warrior => l10n.classWarrior,
    QuestClass.monk => l10n.classMonk,
    QuestClass.druid => l10n.classDruid,
  };

  /// Nama kategori bawaannya.
  String category(AppLocalizations l10n) => switch (this) {
    QuestClass.scholar => l10n.categoryStudy,
    QuestClass.warrior => l10n.categoryWork,
    QuestClass.monk => l10n.categorySelf,
    QuestClass.druid => l10n.categoryHobby,
  };
}

/// Layar 18 Pilih Class: lembar bawah di HP, kotak di tengah di komputer.
Future<void> showClassPicker(BuildContext context) {
  final picked = ValueNotifier<QuestClass?>(null);
  return showRelicSheet<void>(
    context,
    builder: (context) => Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        SheetTitle(AppLocalizations.of(context).chooseClass),
        ClassCards(picked),
      ],
    ),
    footer: (context) => ClassButton(
      picked,
      onChosen: () => Navigator.of(context, rootNavigator: true).pop(),
    ),
  );
}

/// Class yang disorot. Sebelum ada yang ditekan, class pengguna sekarang.
QuestClass _shown(QuestClass? picked, GameState? game) =>
    picked ?? game?.profile.questClass ?? QuestClass.scholar;

/// Class yang sudah dipilih tetap bisa diganti walau levelnya turun lagi.
bool _unlocked(GameState? game) =>
    game != null && (game.classUnlocked || game.profile.questClass != null);

/// Empat kartu class, dan keuntungan class yang disorot.
class ClassCards extends ConsumerWidget {
  const ClassCards(this.picked, {super.key});

  final ValueNotifier<QuestClass?> picked;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final c = context.relic;
    final game = ref.watch(gameStateProvider);
    final unlocked = _unlocked(game);
    final note = TextStyle(color: c.textSecondary, fontSize: 14);
    final hard = Difficulty.hard;

    return ValueListenableBuilder(
      valueListenable: picked,
      builder: (context, value, _) {
        final shown = _shown(value, game);
        final bonus = taskXp(hard, categoryClass: shown, playerClass: shown);
        Widget card(QuestClass questClass) => Expanded(
          child: _ClassCard(
            questClass,
            selected: questClass == shown,
            dim: !unlocked,
            onTap: () => picked.value = questClass,
          ),
        );
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              !unlocked
                  ? l10n.classPreview
                  : game?.profile.questClass != null
                  ? l10n.classAnytime
                  : l10n.classReady(game!.level.level),
              style: note,
            ),
            const SizedBox(height: 12),
            for (final pair in const [
              (QuestClass.scholar, QuestClass.warrior),
              (QuestClass.monk, QuestClass.druid),
            ]) ...[
              IntrinsicHeight(
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    card(pair.$1),
                    const SizedBox(width: 8),
                    card(pair.$2),
                  ],
                ),
              ),
              const SizedBox(height: 8),
            ],
            const SizedBox(height: 4),
            HintAnchor(
              Hint.questClass,
              child: DecoratedBox(
                decoration: ShapeDecoration(
                  color: c.panel,
                  shape: cutCorners(12, color: c.gold, width: 1.4),
                ),
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
                  child: Row(
                    children: [
                      Text(
                        '+20%',
                        style: TextStyle(
                          fontFamily: titleFont,
                          color: c.goldTitle,
                          fontSize: 24,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      Container(
                        width: 1,
                        height: 34,
                        margin: const EdgeInsets.symmetric(horizontal: 14),
                        color: c.divider,
                      ),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              l10n.classBonusFor(shown.category(l10n)),
                              style: TextStyle(
                                color: c.text,
                                fontSize: 15,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            Text(
                              l10n.classBonusExample(hard.xp, bonus),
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
            if (unlocked && game?.profile.questClass == null) ...[
              const SizedBox(height: 10),
              Text(l10n.classAnytime, textAlign: TextAlign.center, style: note),
            ],
          ],
        );
      },
    );
  }
}

class _ClassCard extends StatelessWidget {
  const _ClassCard(
    this.questClass, {
    required this.selected,
    required this.dim,
    required this.onTap,
  });

  final QuestClass questClass;
  final bool selected;

  /// Belum terbuka.
  final bool dim;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final c = context.relic;
    return Semantics(
      button: true,
      selected: selected,
      child: Opacity(
        opacity: dim ? 0.55 : 1,
        child: Material(
          color: selected ? c.glow : c.panel,
          shape: cutCorners(
            14,
            color: selected ? c.accent : c.chipBorder,
            width: selected ? 1.8 : 1.3,
          ),
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: onTap,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(8, 14, 8, 12),
              child: Column(
                children: [
                  RelicMedallion.symbol(
                    ClassSymbol(questClass, size: 34),
                    size: 88,
                  ),
                  const SizedBox(height: 8),
                  FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Text(
                      questClass.label,
                      style: TextStyle(
                        fontFamily: titleFont,
                        color: c.goldTitle,
                        fontSize: 19,
                        height: 1.2,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                  Text(
                    questClass.info(l10n),
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: selected ? c.text : c.textSecondary,
                      fontSize: 13.5,
                      height: 1.3,
                    ),
                  ),
                  const SizedBox(height: 6),
                  // Tempatnya tetap ada, supaya kartunya tidak berubah tinggi.
                  Visibility(
                    visible: selected && !dim,
                    maintainSize: true,
                    maintainAnimation: true,
                    maintainState: true,
                    child: DecoratedBox(
                      decoration: ShapeDecoration(
                        color: c.button,
                        shape: cutCorners(6, color: c.gold, width: 1.1),
                      ),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 14,
                          vertical: 3,
                        ),
                        child: Text(
                          l10n.picked,
                          style: TextStyle(
                            color: c.onButton,
                            fontSize: 12.5,
                            fontWeight: FontWeight.w700,
                          ),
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
    );
  }
}

/// "Jadi Scholar", atau keterangan kapan class-nya terbuka.
class ClassButton extends ConsumerWidget {
  const ClassButton(this.picked, {super.key, this.onChosen});

  final ValueNotifier<QuestClass?> picked;
  final VoidCallback? onChosen;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final game = ref.watch(gameStateProvider);
    if (!_unlocked(game)) {
      return RelicButton(
        label: l10n.classAtLevel(classLevel),
        icon: Icons.lock_outline,
        oneLine: true,
        onPressed: null,
      );
    }
    return ValueListenableBuilder(
      valueListenable: picked,
      builder: (context, value, _) {
        final shown = _shown(value, game);
        final current = shown == game?.profile.questClass;
        return RelicButton(
          label: current ? l10n.currentClass : l10n.becomeClass(shown.label),
          oneLine: true,
          onPressed: current ? null : () => _choose(context, ref, shown),
        );
      },
    );
  }

  Future<void> _choose(
    BuildContext context,
    WidgetRef ref,
    QuestClass questClass,
  ) async {
    final messenger = ScaffoldMessenger.of(context);
    final text = AppLocalizations.of(context).classChosen(questClass.label);
    final repository = await ref.read(xpRepositoryProvider.future);
    await repository.choose(questClass);
    messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(text)));
    if (context.mounted) onChosen?.call();
  }
}
