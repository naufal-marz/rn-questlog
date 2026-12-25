import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/l10n/app_localizations.dart';
import '../../core/widgets/relic_options.dart';
import '../tugas/task.dart';
import 'questline.dart';
import 'questline_repository.dart';
import 'questline_view.dart';

/// Letak sebuah tugas di dalam questline.
typedef QuestHome = ({String questlineId, String? sectionId});

extension TaskHome on Task {
  QuestHome? get home => switch (questlineId) {
    final id? => (questlineId: id, sectionId: sectionId),
    null => null,
  };
}

/// "Skripsi · Bab 1", atau `null` kalau tidak ada.
String? questHomeLabel(List<Questline> questlines, QuestHome? home) {
  for (final questline in questlines) {
    if (questline.id != home?.questlineId) continue;
    final section = questline.sections
        .where((section) => section.id == home?.sectionId)
        .firstOrNull;
    return [questline.name, ?section?.name].join(' · ');
  }
  return null;
}

/// Memilih questline, lalu milestone atau kelompoknya kalau lebih dari satu.
/// Hasilnya `null` kalau ditutup tanpa memilih.
Future<({QuestHome? value})?> pickQuestHome(
  BuildContext context,
  WidgetRef ref, {
  required QuestHome? selected,
}) async {
  final l10n = AppLocalizations.of(context);
  final views = [
    for (final view in ref.read(questlineViewsProvider) ?? <QuestlineView>[])
      if (!view.questline.isDone || view.questline.id == selected?.questlineId)
        view,
  ];
  final choice = await showRelicOptions<String?>(
    context,
    title: l10n.tabQuestline,
    options: [
      for (final view in views) (view.questline.id, view.questline.name),
      (null, l10n.noQuestline),
    ],
    selected: selected?.questlineId,
  );
  if (choice == null || !context.mounted) return null;
  final view = views
      .where((view) => view.questline.id == choice.value)
      .firstOrNull;
  if (view == null) return (value: null);

  final questline = view.questline;
  final sections = questline.sections;
  if (sections.length < 2) {
    return (
      value: (questlineId: questline.id, sectionId: sections.firstOrNull?.id),
    );
  }
  final section = await showRelicOptions<String?>(
    context,
    title: l10n.sectionPick,
    options: [for (final section in sections) (section.id, section.name)],
    selected: questline.id == selected?.questlineId
        ? selected?.sectionId
        : view.sectionForNew,
  );
  return section == null
      ? null
      : (value: (questlineId: questline.id, sectionId: section.value));
}
