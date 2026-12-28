import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/device/wide_layout.dart';
import '../../core/l10n/app_localizations.dart';
import '../../core/theme/app_theme.dart';
import '../../core/theme/relic_colors.dart';
import '../../core/time/current_day.dart';
import '../../core/widgets/relic_button.dart';
import '../../core/widgets/relic_header.dart';
import '../../core/widgets/relic_medallion.dart';
import '../../core/widgets/relic_options.dart';
import '../../core/widgets/relic_page.dart';
import '../../core/widgets/relic_panel.dart';
import '../kategori/category_repository.dart';
import '../questline/questline_repository.dart';
import '../tugas/hari_ini_screen.dart';
import '../tugas/task.dart';
import 'search_box.dart';
import 'search_filters.dart';
import 'search_result.dart';
import 'task_search.dart';

/// Layar 07 Cari dan Filter. Hasilnya muncul sambil mengetik.
class CariScreen extends ConsumerStatefulWidget {
  const CariScreen({super.key});

  @override
  ConsumerState<CariScreen> createState() => _CariScreenState();
}

class _CariScreenState extends ConsumerState<CariScreen> {
  final _text = TextEditingController();
  var _search = const TaskSearch();

  @override
  void initState() {
    super.initState();
    _text.addListener(() {
      if (_text.text != _search.text) _change(_search.withText(_text.text));
    });
  }

  @override
  void dispose() {
    _text.dispose();
    super.dispose();
  }

  void _change(TaskSearch search) => setState(() => _search = search);

  void _remember() =>
      ref.read(recentSearchesProvider.notifier).add(_search.text);

  /// Filter dilepas dulu. Katanya baru dihapus kalau filternya sudah kosong.
  void _reset() {
    if (_search.hasFilter) return _change(TaskSearch(text: _search.text));
    _change(const TaskSearch());
    _text.clear();
  }

  void _again(String word) {
    _text.value = TextEditingValue(
      text: word,
      selection: TextSelection.collapsed(offset: word.length),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final wide = wideLayout(context);
    return RelicPage(
      tab: 0,
      wide: WidePage(
        maxWidth: 860,
        aside: _WideFilters(
          search: _search,
          onChanged: _change,
          onReset: _reset,
          recent: _Recent(onTap: _again),
        ),
      ),
      title: l10n.search,
      leading: RelicRoundButton(
        icon: Icons.chevron_left,
        tooltip: l10n.back,
        onPressed: () =>
            context.canPop() ? context.pop() : context.go('/hari-ini'),
      ),
      headerBox: SearchBox(controller: _text, onSubmitted: _remember),
      slivers: [
        if (!wide)
          SliverToBoxAdapter(
            child: _Filters(search: _search, onChanged: _change),
          ),
        TasksLoading(
          builder: (_, tasks) => _Results(
            search: _search,
            tasks: tasks,
            onOpen: _remember,
            onReset: _reset,
          ),
        ),
        if (!wide) SliverToBoxAdapter(child: _Recent(onTap: _again)),
      ],
    );
  }
}

/// Empat tombol filter. Yang aktif menampilkan pilihannya.
class _Filters extends ConsumerWidget {
  const _Filters({required this.search, required this.onChanged});

  final TaskSearch search;
  final ValueChanged<TaskSearch> onChanged;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final filters = searchFilters(
      search,
      categories: ref.watch(categoriesProvider).value ?? const [],
      questlines: ref.watch(questlinesProvider).value ?? const [],
      l10n: l10n,
    );
    return Wrap(
      spacing: 7,
      children: [
        for (final filter in filters)
          RelicChip(
            label: filter.current ?? filter.title,
            selected: filter.current != null,
            oneLine: true,
            onTap: () async {
              final choice = await showRelicOptions<int>(
                context,
                title: filter.title,
                options: [
                  for (final (index, option) in filter.options.indexed)
                    (index, option.label),
                ],
                selected: filter.selected,
              );
              if (choice != null) {
                onChanged(filter.options[choice.value].search);
              }
            },
          ),
      ],
    );
  }
}

/// Semua pilihan filter langsung terlihat, di kanan tampilan komputer.
class _WideFilters extends ConsumerWidget {
  const _WideFilters({
    required this.search,
    required this.onChanged,
    required this.onReset,
    required this.recent,
  });

  final TaskSearch search;
  final ValueChanged<TaskSearch> onChanged;
  final VoidCallback onReset;
  final Widget recent;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final filters = searchFilters(
      search,
      categories: ref.watch(categoriesProvider).value ?? const [],
      questlines: ref.watch(questlinesProvider).value ?? const [],
      l10n: l10n,
    );
    return RelicPanel(
      padding: const EdgeInsets.fromLTRB(20, 10, 16, 18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 48),
            child: Row(
              children: [
                Expanded(child: RelicSectionTitle(l10n.filterTitle)),
                if (search.hasFilter)
                  TextButton(
                    onPressed: onReset,
                    child: Text(l10n.clearFilters),
                  ),
              ],
            ),
          ),
          for (final filter in filters) ...[
            const SizedBox(height: 8),
            Text(
              filter.title,
              style: TextStyle(color: context.relic.text, fontSize: 14),
            ),
            Wrap(
              spacing: 7,
              children: [
                for (final (index, option) in filter.options.indexed)
                  RelicChip(
                    label: option.label,
                    selected: index == filter.selected,
                    onTap: () => onChanged(option.search),
                  ),
              ],
            ),
          ],
          recent,
        ],
      ),
    );
  }
}

class _Results extends ConsumerWidget {
  const _Results({
    required this.search,
    required this.tasks,
    required this.onOpen,
    required this.onReset,
  });

  final TaskSearch search;
  final List<Task> tasks;
  final VoidCallback onOpen;
  final VoidCallback onReset;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final c = context.relic;
    final today = ref.watch(currentDayProvider);
    if (search.isEmpty) {
      return SliverToBoxAdapter(
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 24),
          child: Text(
            wideLayout(context) ? l10n.searchIntroWide : l10n.searchIntro,
            textAlign: TextAlign.center,
            style: TextStyle(color: c.textSecondary, fontSize: 14),
          ),
        ),
      );
    }

    final results = search.results(tasks);
    if (results.open.isEmpty &&
        results.missed.isEmpty &&
        results.done.isEmpty) {
      return SliverToBoxAdapter(
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 14),
          child: NothingFound(filtered: search.hasFilter, onReset: onReset),
        ),
      );
    }

    return SliverMainAxisGroup(
      slivers: [
        for (final (title, found) in [
          (l10n.statusOpen, results.open),
          (l10n.missed, results.missed),
          (l10n.statusDone, results.done),
        ])
          if (found.isNotEmpty) ...[
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(4, 12, 4, 10),
              sliver: SliverToBoxAdapter(
                child: RelicSectionTitle(title, info: '${found.length}'),
              ),
            ),
            SliverList.separated(
              itemCount: found.length,
              separatorBuilder: (_, _) => const SizedBox(height: 9),
              itemBuilder: (_, index) => SearchResultCard(
                found[index],
                key: ValueKey(found[index].id),
                today: today,
                words: search.words,
                onOpen: onOpen,
              ),
            ),
            const SliverPadding(padding: EdgeInsets.only(top: 10)),
          ],
      ],
    );
  }
}

/// Tidak ada yang cocok, dengan jalan untuk memulai lagi.
class NothingFound extends StatelessWidget {
  const NothingFound({
    super.key,
    required this.filtered,
    required this.onReset,
  });

  final bool filtered;
  final VoidCallback onReset;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final c = context.relic;
    return RelicPanel(
      padding: const EdgeInsets.fromLTRB(22, 24, 22, 18),
      child: Column(
        children: [
          const RelicMedallion(icon: Icons.search_off, size: 76),
          const SizedBox(height: 14),
          Text(
            l10n.nothingFound,
            textAlign: TextAlign.center,
            style: TextStyle(
              fontFamily: titleFont,
              color: c.goldTitle,
              fontSize: 20,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            l10n.nothingFoundInfo,
            textAlign: TextAlign.center,
            style: TextStyle(color: c.textSecondary, fontSize: 14),
          ),
          const SizedBox(height: 14),
          RelicButton(
            label: filtered ? l10n.clearFilters : l10n.clearSearch,
            primary: false,
            onPressed: onReset,
          ),
        ],
      ),
    );
  }
}

class _Recent extends ConsumerWidget {
  const _Recent({required this.onTap});

  final ValueChanged<String> onTap;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final words = ref.watch(recentSearchesProvider);
    if (words.isEmpty) return const SizedBox.shrink();
    return Padding(
      padding: const EdgeInsets.only(top: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const SizedBox(width: 4),
              Expanded(child: RelicSectionTitle(l10n.recentSearches)),
              TextButton(
                onPressed: ref.read(recentSearchesProvider.notifier).clear,
                child: Text(l10n.clearRecent),
              ),
            ],
          ),
          Wrap(
            spacing: 7,
            children: [
              for (final word in words)
                RelicChip(
                  label: word,
                  selected: false,
                  oneLine: true,
                  onTap: () => onTap(word),
                ),
            ],
          ),
        ],
      ),
    );
  }
}
