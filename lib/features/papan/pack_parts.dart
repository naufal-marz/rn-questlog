import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/l10n/app_localizations.dart';
import '../../core/sync/change_timer.dart';
import '../../core/theme/app_theme.dart';
import '../../core/theme/relic_colors.dart';
import '../../core/widgets/relic_button.dart';
import '../../core/widgets/relic_shapes.dart';
import '../../game/xp.dart';
import '../karakter/xp_repository.dart';
import '../kategori/category_repository.dart';
import '../tugas/task_repository.dart';
import 'quest_pack.dart';

/// XP sebuah quest untuk pengguna ini, termasuk bonus class-nya.
final questXpProvider = Provider<int Function(PackQuest quest)>((ref) {
  final categories = ref.watch(categoriesProvider).value ?? const [];
  final playerClass = ref.watch(playerClassProvider);
  return (quest) => taskXp(
    quest.difficulty,
    categoryClass: categories
        .where((category) => category.defaultKey == quest.category)
        .firstOrNull
        ?.questClass,
    playerClass: playerClass,
  );
});

/// Menyimpan quest sebagai tugas biasa di harinya masing-masing.
Future<void> takeQuests(
  WidgetRef ref,
  AppLocalizations l10n,
  Iterable<PackQuest> quests, {
  required DateTime Function(PackQuest quest) dayOf,
}) async {
  final categories = ref.read(categoriesProvider).value ?? const [];
  ChangeTimer.start();
  final tasks = await ref.read(taskRepositoryProvider.future);
  await tasks.addAll([
    for (final quest in quests)
      (
        title: quest.title(l10n),
        day: dayOf(quest),
        categoryId: categories
            .where((category) => category.defaultKey == quest.category)
            .firstOrNull
            ?.id,
        difficulty: quest.difficulty,
      ),
  ]);
}

/// Pilihan paket di atas layar.
class PackTabs extends StatelessWidget {
  const PackTabs({
    super.key,
    required this.packs,
    required this.selected,
    required this.onChanged,
  });

  final List<QuestPack> packs;
  final QuestPack selected;
  final ValueChanged<QuestPack> onChanged;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Wrap(
      spacing: 7,
      children: [
        for (final pack in packs)
          RelicChip(
            label: pack.name(l10n),
            selected: pack == selected,
            oneLine: true,
            onTap: () => onChanged(pack),
          ),
      ],
    );
  }
}

/// Segi delapan centang di kartu quest.
class QuestCheck extends StatelessWidget {
  const QuestCheck({super.key, required this.picked});

  final bool picked;

  @override
  Widget build(BuildContext context) {
    final c = context.relic;
    return Container(
      width: 27,
      height: 27,
      decoration: ShapeDecoration(
        color: picked ? c.accent : c.panel,
        shape: cutCorners(8, color: c.gold, width: 1.3),
      ),
      child: picked ? Icon(Icons.check, size: 17, color: c.panel) : null,
    );
  }
}

/// Jumlah XP dengan huruf judul.
class XpText extends StatelessWidget {
  const XpText(this.text, {super.key, this.size = 22});

  final String text;
  final double size;

  @override
  Widget build(BuildContext context) => Text(
    text,
    textAlign: TextAlign.center,
    style: TextStyle(
      fontFamily: titleFont,
      color: context.relic.goldTitle,
      fontSize: size,
      fontWeight: FontWeight.w700,
    ),
  );
}
