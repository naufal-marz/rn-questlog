import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/l10n/app_localizations.dart';
import '../../core/sync/change_timer.dart';
import '../../core/widgets/relic_confirm.dart';
import '../../core/widgets/relic_options.dart';
import 'questline.dart';
import 'questline_edit_sheet.dart';
import 'questline_repository.dart';
import 'questline_view.dart';

Future<void> changeQuestline(
  WidgetRef ref,
  Future<void> Function(QuestlineRepository repository) action,
) async {
  ChangeTimer.start();
  await action(await ref.read(questlineRepositoryProvider.future));
}

/// Peringatan yang sama untuk questline, milestone, dan kelompok (13-3).
Future<bool> _confirmDelete(
  BuildContext context, {
  required String name,
  required int tasks,
}) {
  final l10n = AppLocalizations.of(context);
  return showRelicConfirm(
    context,
    title: l10n.deleteName(name),
    question: tasks == 0 ? l10n.deleteEmpty : l10n.deleteWithTasks(tasks),
    note: tasks == 0 ? null : l10n.deleteKeepsXp,
    confirmLabel: tasks == 0
        ? l10n.deleteChoice
        : l10n.deleteTasksButton(tasks),
  );
}

enum _QuestAction { addSection, edit, finish, reopen, delete }

/// Menu titik tiga di header.
Future<void> showQuestlineMenu(
  BuildContext context,
  WidgetRef ref,
  QuestlineView view,
) async {
  final l10n = AppLocalizations.of(context);
  final questline = view.questline;
  final action = await showRelicMenu<_QuestAction>(
    context,
    title: questline.name,
    items: [
      (
        value: _QuestAction.addSection,
        icon: Icons.add,
        label: questline.isStaged ? l10n.addMilestone : l10n.addGroup,
        danger: false,
      ),
      (
        value: _QuestAction.edit,
        icon: Icons.edit_outlined,
        label: l10n.editQuestline,
        danger: false,
      ),
      if (questline.isDone)
        (
          value: _QuestAction.reopen,
          icon: Icons.replay,
          label: l10n.reopen,
          danger: false,
        )
      else
        (
          value: _QuestAction.finish,
          icon: Icons.check,
          label: l10n.markQuestlineDone,
          danger: false,
        ),
      (
        value: _QuestAction.delete,
        icon: Icons.delete_outline,
        label: l10n.deleteQuestlineOnly,
        danger: true,
      ),
    ],
  );
  if (action == null || !context.mounted) return;
  switch (action) {
    case _QuestAction.addSection:
      final name = await showRelicTextSheet(
        context,
        label: questline.isStaged ? l10n.milestone : l10n.group,
      );
      if (name != null && context.mounted) {
        await changeQuestline(ref, (r) => r.addSection(questline.id, name));
      }
    case _QuestAction.edit:
      await showQuestlineEditSheet(context, questline);
    case _QuestAction.finish || _QuestAction.reopen:
      await changeQuestline(
        ref,
        (r) => r.setDone(questline.id, done: action == _QuestAction.finish),
      );
    case _QuestAction.delete:
      final yes = await _confirmDelete(
        context,
        name: questline.name,
        tasks: view.total,
      );
      if (yes && context.mounted) {
        await changeQuestline(ref, (r) => r.delete(questline.id));
      }
  }
}

enum _SectionAction { rename, up, down, delete }

/// Menu titik tiga milestone atau kelompok.
Future<void> showSectionMenu(
  BuildContext context,
  WidgetRef ref,
  Questline questline,
  SectionView view,
) async {
  final l10n = AppLocalizations.of(context);
  final section = view.section!;
  final ids = [for (final section in questline.sections) section.id];
  final index = ids.indexOf(section.id);
  final action = await showRelicMenu<_SectionAction>(
    context,
    title: section.name,
    items: [
      (
        value: _SectionAction.rename,
        icon: Icons.edit_outlined,
        label: l10n.rename,
        danger: false,
      ),
      if (index > 0)
        (
          value: _SectionAction.up,
          icon: Icons.arrow_upward,
          label: l10n.moveUp,
          danger: false,
        ),
      if (index < ids.length - 1)
        (
          value: _SectionAction.down,
          icon: Icons.arrow_downward,
          label: l10n.moveDown,
          danger: false,
        ),
      (
        value: _SectionAction.delete,
        icon: Icons.delete_outline,
        label: l10n.deleteSectionOnly,
        danger: true,
      ),
    ],
  );
  if (action == null || !context.mounted) return;
  switch (action) {
    case _SectionAction.rename:
      final name = await showRelicTextSheet(
        context,
        label: questline.isStaged ? l10n.milestone : l10n.group,
        initial: section.name,
      );
      if (name != null && name != section.name && context.mounted) {
        await changeQuestline(ref, (r) => r.renameSection(section.id, name));
      }
    case _SectionAction.up || _SectionAction.down:
      ids
        ..removeAt(index)
        ..insert(
          action == _SectionAction.up ? index - 1 : index + 1,
          section.id,
        );
      await changeQuestline(ref, (r) => r.reorderSections(ids));
    case _SectionAction.delete:
      final yes = await _confirmDelete(
        context,
        name: section.name,
        tasks: view.tasks.length,
      );
      if (yes && context.mounted) {
        await changeQuestline(ref, (r) => r.deleteSection(section.id));
      }
  }
}
