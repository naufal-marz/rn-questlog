import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/device/wide_layout.dart';
import '../../core/l10n/app_localizations.dart';
import '../../core/theme/relic_colors.dart';
import '../../core/widgets/relic_button.dart';
import '../../core/widgets/relic_confirm.dart';
import '../../core/widgets/relic_header.dart';
import '../../core/widgets/relic_options.dart';
import '../../core/widgets/relic_page.dart';
import '../../core/widgets/relic_panel.dart';
import '../../core/widgets/relic_shapes.dart';
import '../../core/widgets/relic_sheet.dart';
import '../../core/widgets/relic_text_box.dart';
import '../../core/widgets/write_box.dart';
import '../karakter/account_page.dart';
import '../karakter/karakter_screen.dart';
import 'category.dart';
import 'category_repository.dart';
import 'class_badge.dart';

/// Layar 19 Kategori. Dibuka dari Karakter dan dari pilihan kategori tugas. Di
/// komputer menjadi bagian dari Karakter.
class KategoriScreen extends StatelessWidget {
  const KategoriScreen({super.key});

  @override
  Widget build(BuildContext context) {
    if (wideLayout(context)) {
      return const KarakterScreen(page: SettingsPage.categories);
    }
    final l10n = AppLocalizations.of(context);
    return RelicPage(
      title: l10n.categoriesTitle,
      leading: RelicRoundButton(
        icon: Icons.chevron_left,
        tooltip: l10n.back,
        onPressed: () => backToCharacter(context),
      ),
      slivers: const [SliverToBoxAdapter(child: CategoryList())],
    );
  }
}

/// Kategori bawaan dan buatan sendiri.
class CategoryList extends ConsumerWidget {
  const CategoryList({super.key, this.compact = false});

  /// Kartu bawaannya mendatar, untuk kotak Pengaturan di komputer.
  final bool compact;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final c = context.relic;
    final all = ref.watch(categoriesProvider).value ?? const [];
    final defaults = [...all.where((category) => category.isDefault)];
    final own = [...all.where((category) => !category.isDefault)];

    Widget note(String text) => Text(
      text,
      textAlign: TextAlign.center,
      style: TextStyle(color: c.textSecondary, fontSize: 14),
    );
    Widget card(Category category) =>
        compact ? _RowCard(category) : _DefaultCard(category);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        note(l10n.categoriesIntro),
        const SizedBox(height: 14),
        RelicSectionTitle(l10n.defaultCategories, info: '${defaults.length}'),
        const SizedBox(height: 10),
        for (var i = 0; i < defaults.length; i += 2)
          Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: IntrinsicHeight(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Expanded(child: card(defaults[i])),
                  const SizedBox(width: 10),
                  Expanded(
                    child: i + 1 < defaults.length
                        ? card(defaults[i + 1])
                        : const SizedBox.shrink(),
                  ),
                ],
              ),
            ),
          ),
        const SizedBox(height: 12),
        RelicSectionTitle(l10n.ownCategories, info: '${own.length}'),
        const SizedBox(height: 10),
        for (final category in own)
          Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: _RowCard(
              category,
              onMenu: () => _showMenu(context, ref, category),
            ),
          ),
        DashedButton(
          label: l10n.addCategory,
          onTap: () => showCategorySheet(context),
        ),
        const SizedBox(height: 14),
        note(l10n.defaultCategoriesNote),
      ],
    );
  }

  static Future<void> _showMenu(
    BuildContext context,
    WidgetRef ref,
    Category category,
  ) async {
    final l10n = AppLocalizations.of(context);
    final name = category.label(l10n);
    final delete = await showRelicMenu<bool>(
      context,
      title: name,
      items: [
        (
          value: false,
          icon: Icons.edit_outlined,
          label: l10n.editCategory,
          danger: false,
        ),
        (
          value: true,
          icon: Icons.delete_outline,
          label: l10n.deleteCategory,
          danger: true,
        ),
      ],
    );
    if (delete == null || !context.mounted) return;
    if (!delete) return showCategorySheet(context, category: category);

    final target = (ref.read(categoriesProvider).value ?? const [])
        .where((c) => c.isDefault && c.questClass == category.questClass)
        .firstOrNull;
    final yes = await showRelicConfirm(
      context,
      title: l10n.deleteName(name),
      question: l10n.categoryDeleteAsk,
      note: target == null ? null : l10n.categoryMoves(target.label(l10n)),
      confirmLabel: l10n.deleteCategory,
    );
    if (!yes || !context.mounted) return;
    final repository = await ref.read(categoryRepositoryProvider.future);
    await repository.delete(category.id);
  }
}

ShapeDecoration _card(RelicColors c) => ShapeDecoration(
  color: c.panel,
  shape: cutCorners(12, color: c.gold, width: 1.3),
);

class _DefaultCard extends StatelessWidget {
  const _DefaultCard(this.category);

  final Category category;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final c = context.relic;
    return MergeSemantics(
      child: DecoratedBox(
        decoration: _card(c),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(14, 14, 14, 12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  ClassBadge(category.questClass),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Divider(
                      height: 1,
                      thickness: 1.4,
                      color: c.goldPale,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Wrap(
                alignment: WrapAlignment.spaceBetween,
                crossAxisAlignment: WrapCrossAlignment.center,
                spacing: 8,
                children: [
                  Text(
                    category.label(l10n),
                    style: TextStyle(
                      color: c.text,
                      fontSize: 17,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  if (category.questClass case final questClass?)
                    Text(
                      l10n.classLabel(questClass.label),
                      style: TextStyle(color: c.textSecondary, fontSize: 13),
                    ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Lambang, nama, dan class dalam satu baris.
class _RowCard extends StatelessWidget {
  const _RowCard(this.category, {this.onMenu});

  final Category category;

  /// Kosong untuk kategori bawaan, yang tidak bisa diubah.
  final VoidCallback? onMenu;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final c = context.relic;
    return Semantics(
      button: onMenu != null,
      child: Material(
        color: c.panel,
        shape: cutCorners(12, color: c.gold, width: 1.3),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onMenu,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(12, 11, 16, 11),
            child: Row(
              children: [
                ClassBadge(category.questClass),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        category.label(l10n),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          color: c.text,
                          fontSize: 16,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      if (category.questClass case final questClass?)
                        Text(
                          l10n.classLabel(questClass.label),
                          style: TextStyle(
                            color: c.textSecondary,
                            fontSize: 13.5,
                          ),
                        ),
                    ],
                  ),
                ),
                if (onMenu != null) Icon(Icons.more_horiz, color: c.text),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Lembar untuk membuat kategori, atau mengubah [category].
Future<void> showCategorySheet(BuildContext context, {Category? category}) =>
    showRelicSheet<void>(context, builder: (_) => _CategorySheet(category));

class _CategorySheet extends ConsumerStatefulWidget {
  const _CategorySheet(this.category);

  final Category? category;

  @override
  ConsumerState<_CategorySheet> createState() => _CategorySheetState();
}

class _CategorySheetState extends ConsumerState<_CategorySheet> {
  late final _name = TextEditingController(text: widget.category?.name);
  late var _class = widget.category?.questClass ?? QuestClass.scholar;
  var _saving = false;

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (_saving || _name.text.trim().isEmpty) return;
    setState(() => _saving = true);
    final repository = await ref.read(categoryRepositoryProvider.future);
    if (widget.category case final category?) {
      await repository.edit(category.id, _name.text, _class);
    } else {
      await repository.add(_name.text, _class);
    }
    if (mounted) Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final c = context.relic;
    final label = TextStyle(color: c.textSecondary, fontSize: 14);
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        RelicTextBox(
          controller: _name,
          label: l10n.categoryName,
          hint: l10n.categoryNameHint,
          autofocus: widget.category == null,
          onSubmitted: _save,
        ),
        const SizedBox(height: 14),
        Text(l10n.categoryClass, style: label),
        Wrap(
          spacing: 7,
          children: [
            for (final questClass in QuestClass.values)
              RelicChip(
                label: questClass.label,
                selected: _class == questClass,
                onTap: () => setState(() => _class = questClass),
              ),
          ],
        ),
        const SizedBox(height: 4),
        Text(l10n.categoriesIntro, style: label),
        const SizedBox(height: 16),
        ListenableBuilder(
          listenable: _name,
          builder: (_, _) => RelicButton(
            label: widget.category == null ? l10n.addCategory : l10n.save,
            onPressed: _saving || _name.text.trim().isEmpty ? null : _save,
          ),
        ),
      ],
    );
  }
}
