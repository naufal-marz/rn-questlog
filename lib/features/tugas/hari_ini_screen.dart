import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../../core/l10n/app_localizations.dart';
import '../../core/sync/change_timer.dart';
import '../../core/sync/sync_service.dart';
import '../../core/theme/app_theme.dart';
import '../../core/theme/relic_colors.dart';
import '../../core/time/current_day.dart';
import '../../core/widgets/fold.dart';
import '../../core/widgets/loading/loading_area.dart';
import '../../core/widgets/relic_header.dart';
import '../../core/widgets/relic_medallion.dart';
import '../../core/widgets/relic_page.dart';
import '../../core/widgets/relic_panel.dart';
import '../../core/widgets/relic_shapes.dart';
import 'focus_panel.dart';
import 'quick_add_sheet.dart';
import 'task_repository.dart';
import 'today_board.dart';
import 'today_plan.dart';

/// Layar 04 Hari Ini. Kartu karakter dan habit ditambahkan di tahap 9.
class HariIniScreen extends ConsumerWidget {
  const HariIniScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    ref.listen(tasksProvider, (_, next) {
      if (next is AsyncData) ChangeTimer.stopAfterFrame();
    });
    void pickFocus() => context.push('/fokus');

    return RelicPage(
      title: l10n.tabToday,
      subtitle: DateFormat(
        'EEEE, d MMMM',
        l10n.localeName,
      ).format(ref.watch(currentDayProvider)),
      leading: RelicRoundButton(
        icon: Icons.checklist,
        tooltip: l10n.pickFocus,
        onPressed: pickFocus,
      ),
      slivers: [
        TasksLoading(
          builder: (plan) => TodayBoard(
            plan: plan,
            builder: (_, board) => SliverMainAxisGroup(
              slivers: [
                SliverToBoxAdapter(
                  child: _TopPanel(board: board, onPickFocus: pickFocus),
                ),
                _FoldingPanel(
                  gap: 18,
                  open:
                      board[TodayPart.overdue].staying > 0 ||
                      board[TodayPart.others].staying > 0,
                  sliver: SliverMainAxisGroup(
                    slivers: [
                      _Section(
                        title: l10n.overdueTitle,
                        rows: board[TodayPart.overdue],
                        danger: true,
                      ),
                      _Section(
                        title: l10n.otherTasksTitle,
                        rows: board[TodayPart.others],
                      ),
                    ],
                  ),
                ),
                _DoneSection(board[TodayPart.done]),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

/// Panel Fokus, atau ajakan saat tidak ada yang perlu dikerjakan. Keduanya
/// berganti dengan halus.
class _TopPanel extends StatelessWidget {
  const _TopPanel({required this.board, required this.onPickFocus});

  final Board board;
  final VoidCallback onPickFocus;

  @override
  Widget build(BuildContext context) {
    final time = MediaQuery.disableAnimationsOf(context)
        ? Duration.zero
        : foldTime;
    return AnimatedSize(
      duration: time,
      curve: Curves.easeInOut,
      alignment: Alignment.topCenter,
      clipBehavior: Clip.none, // sinar panel melewati tepinya
      child: AnimatedSwitcher(
        duration: time,
        switchInCurve: Curves.easeInOut,
        switchOutCurve: Curves.easeInOut,
        layoutBuilder: (current, previous) => Stack(
          alignment: Alignment.topCenter,
          clipBehavior: Clip.none,
          children: [
            for (final child in previous)
              Positioned(top: 0, left: 0, right: 0, child: child),
            ?current,
          ],
        ),
        child: board.isEmpty
            ? _EmptyToday(hasDone: board[TodayPart.done].isNotEmpty)
            : FocusPanel(rows: board[TodayPart.focus], onPick: onPickFocus),
      ),
    );
  }
}

/// Panel yang membuka saat isinya datang dan melipat saat isinya habis.
class _FoldingPanel extends StatelessWidget {
  const _FoldingPanel({
    required this.open,
    required this.gap,
    required this.sliver,
  });

  final bool open;

  /// Jarak ke bagian di atasnya.
  final double gap;

  final Widget sliver;

  @override
  Widget build(BuildContext context) => TweenAnimationBuilder<double>(
    tween: Tween(end: open ? 1 : 0),
    duration: MediaQuery.disableAnimationsOf(context)
        ? Duration.zero
        : foldTime,
    curve: Curves.easeInOut,
    builder: (_, t, _) => SliverMainAxisGroup(
      slivers: [
        _Gap(gap * t),
        if (open || t > 0) RelicPanelSliver(open: t, sliver: sliver),
      ],
    ),
  );
}

/// Menampilkan loading sampai tugas hari ini siap. Dipakai juga oleh layar
/// Pilih Fokus.
class TasksLoading extends ConsumerWidget {
  const TasksLoading({super.key, required this.builder});

  final Widget Function(TodayPlan plan) builder;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tasks = ref.watch(tasksProvider);
    // Hanya nilai yang sudah pasti milik sesi ini, bukan sisa sesi sebelumnya.
    final plan = switch (ref.watch(todayPlanProvider)) {
      AsyncData(:final value) => value,
      _ => null,
    };
    final sync = switch (ref.watch(syncStateProvider)) {
      AsyncData(:final value) => value,
      _ => null,
    };
    // Daftar kosong baru bisa dipercaya setelah data akunnya terunduh.
    final ready =
        plan != null &&
        ((sync?.loaded ?? false) || (tasks.value?.isNotEmpty ?? false));

    return LoadingArea(
      ready: ready,
      failed: tasks is AsyncError,
      progress: sync?.progress,
      onRetry: () async {
        if (ref.read(syncServiceProvider) case AsyncData(:final value)) {
          ref.invalidate(tasksProvider);
          await value.refresh();
        } else {
          ref.invalidate(syncServiceProvider);
        }
      },
      sliver: (_) => builder(plan!),
    );
  }
}

class _Gap extends StatelessWidget {
  const _Gap(this.height);

  final double height;

  @override
  Widget build(BuildContext context) =>
      SliverToBoxAdapter(child: SizedBox(height: height));
}

/// Judul bagian dan tugas-tugasnya.
class _Section extends StatelessWidget {
  const _Section({
    required this.title,
    required this.rows,
    this.danger = false,
  });

  final String title;
  final List<BoardRow> rows;
  final bool danger;

  @override
  Widget build(BuildContext context) => SliverMainAxisGroup(
    slivers: [
      SliverToBoxAdapter(
        child: Fold(
          visible: rows.staying > 0,
          child: Padding(
            padding: const EdgeInsets.only(top: 6, bottom: 2, right: 8),
            child: RelicSectionTitle(
              title,
              // Angkanya tidak sempat menjadi 0 selagi melipat.
              info: '${max(1, rows.staying)}',
              danger: danger,
            ),
          ),
        ),
      ),
      _TaskList(rows),
    ],
  );
}

/// Hanya baris yang terlihat yang dibuat, jadi daftar panjang tetap ringan.
class _TaskList extends StatelessWidget {
  const _TaskList(this.rows);

  final List<BoardRow> rows;

  @override
  Widget build(BuildContext context) => SliverList.builder(
    itemCount: rows.length,
    // Animasi baris lain tidak terputus saat ada baris yang datang atau pergi.
    findChildIndexCallback: (key) {
      final index = rows.indexWhere((row) => ValueKey(row.task.id) == key);
      return index < 0 ? null : index;
    },
    itemBuilder: (_, index) => BoardRowTile(rows, index),
  );
}

/// "Selesai (2)", terlipat sampai diketuk.
class _DoneSection extends StatefulWidget {
  const _DoneSection(this.rows);

  final List<BoardRow> rows;

  @override
  State<_DoneSection> createState() => _DoneSectionState();
}

class _DoneSectionState extends State<_DoneSection> {
  var _open = false;

  @override
  Widget build(BuildContext context) {
    final c = context.relic;
    final count = widget.rows.staying;
    return SliverMainAxisGroup(
      slivers: [
        SliverToBoxAdapter(
          child: Fold(
            visible: count > 0,
            child: Padding(
              padding: const EdgeInsets.only(top: 12),
              child: Semantics(
                button: true,
                expanded: _open,
                child: InkWell(
                  onTap: () => setState(() => _open = !_open),
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(minHeight: 48),
                    child: Row(
                      children: [
                        const SizedBox(width: 4),
                        AnimatedRotation(
                          turns: _open ? 0.25 : 0,
                          duration: MediaQuery.disableAnimationsOf(context)
                              ? Duration.zero
                              : const Duration(milliseconds: 200),
                          child: Icon(Icons.chevron_right, color: c.goldTitle),
                        ),
                        const SizedBox(width: 4),
                        Expanded(
                          child: Text(
                            AppLocalizations.of(context)
                                .doneCount(max(1, count)),
                            style: TextStyle(
                              color: c.text,
                              fontSize: 15,
                              fontWeight: FontWeight.w700,
                            ),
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
        if (_open)
          _FoldingPanel(
            gap: 6,
            open: count > 0,
            sliver: _TaskList(widget.rows),
          ),
      ],
    );
  }
}

/// Layar 04-2, saat tidak ada yang perlu dikerjakan. Tombol Rencanakan Hari Ini
/// dan Ambil dari Papan Quest ditambahkan di langkah 8.6 dan 8.8.
class _EmptyToday extends StatelessWidget {
  const _EmptyToday({required this.hasDone});

  final bool hasDone;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final c = context.relic;
    return RelicPanel(
      padding: const EdgeInsets.fromLTRB(22, 26, 22, 30),
      child: Column(
        children: [
          RelicMedallion(
            icon: hasDone ? Icons.done_all : Icons.wb_sunny_outlined,
            size: 100,
            color: c.accent,
          ),
          const SizedBox(height: 18),
          Text(
            hasDone ? l10n.allDoneTitle : l10n.emptyTodayTitle,
            textAlign: TextAlign.center,
            style: TextStyle(
              fontFamily: titleFont,
              color: c.goldTitle,
              fontSize: 21,
              height: 1.3,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 18),
          // Terlihat seperti isian, tetapi membuka Tambah Cepat.
          Semantics(
            button: true,
            child: Material(
              color: c.background,
              shape: cutCorners(12, color: c.gold, width: 1.4),
              clipBehavior: Clip.antiAlias,
              child: InkWell(
                onTap: () => showQuickAddSheet(context),
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 13,
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: Text(
                          l10n.emptyTodayHint,
                          style: TextStyle(
                            color: c.textSecondary,
                            fontSize: 16,
                          ),
                        ),
                      ),
                      Icon(Icons.arrow_upward, color: c.goldTitle, size: 22),
                    ],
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
