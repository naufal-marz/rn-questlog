import 'dart:math' as math;
import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/l10n/app_localizations.dart';
import '../../core/sync/change_timer.dart';
import '../../core/theme/app_theme.dart';
import '../../core/theme/relic_colors.dart';
import '../../core/time/dates.dart';
import '../../core/widgets/relic_badge.dart';
import '../../core/widgets/relic_checkbox.dart';
import '../../core/widgets/relic_panel.dart';
import '../../core/widgets/relic_progress_line.dart';
import '../../core/widgets/relic_shapes.dart';
import '../../core/widgets/svg_path.dart';
import '../../core/widgets/strike_text.dart';
import '../../core/widgets/write_box.dart';
import '../tugas/quick_add_sheet.dart';
import '../tugas/task.dart';
import '../tugas/task_detail_sheet.dart';
import '../tugas/task_labels.dart';
import '../tugas/task_repository.dart';
import 'questline_actions.dart';
import 'questline_labels.dart';
import 'questline_view.dart';

/// Milestone atau kelompok sebagai kolom berdampingan, di tampilan komputer.
/// Yang tidak muat bisa digeser ke samping.
class SectionColumns extends ConsumerStatefulWidget {
  const SectionColumns(this.view, {super.key, required this.today});

  final QuestlineView view;
  final DateTime today;

  @override
  ConsumerState<SectionColumns> createState() => _SectionColumnsState();
}

class _SectionColumnsState extends ConsumerState<SectionColumns> {
  static const _narrowest = 190.0;
  static const _gap = 14.0;

  final _scroll = ScrollController();

  @override
  void dispose() {
    _scroll.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final view = widget.view;
    final questline = view.questline;
    final staged = questline.isStaged;

    return LayoutBuilder(
      builder: (_, box) {
        final count = view.sections.length;
        final width = math.max(
          _narrowest,
          (box.maxWidth - _gap * (count - 1) - 12) / math.max(count, 3),
        );
        final row = Row(
          // Milestone sama tinggi, kelompok setinggi isinya.
          crossAxisAlignment: staged
              ? CrossAxisAlignment.stretch
              : CrossAxisAlignment.start,
          children: [
            for (final (i, section) in view.sections.indexed)
              Padding(
                padding: EdgeInsets.only(right: i < count - 1 ? _gap : 0),
                child: SizedBox(
                  width: width,
                  child: _Section(
                    view,
                    section,
                    number: i + 1,
                    today: widget.today,
                  ),
                ),
              ),
          ],
        );
        return Scrollbar(
          controller: _scroll,
          thumbVisibility: true,
          child: ScrollConfiguration(
            behavior: ScrollConfiguration.of(context).copyWith(
              scrollbars: false,
              dragDevices: PointerDeviceKind.values.toSet(),
            ),
            child: SingleChildScrollView(
              controller: _scroll,
              scrollDirection: Axis.horizontal,
              // Ukiran sudut panel menonjol sedikit dari kolomnya.
              padding: const EdgeInsets.fromLTRB(6, 6, 6, 16),
              child: staged ? IntrinsicHeight(child: row) : row,
            ),
          ),
        );
      },
    );
  }
}

class _Section extends ConsumerWidget {
  const _Section(
    this.view,
    this.section, {
    required this.number,
    required this.today,
  });

  final QuestlineView view;
  final SectionView section;
  final int number;
  final DateTime today;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final c = context.relic;
    final questline = view.questline;
    final staged = questline.isStaged;
    final target = section.section;
    final tasks = section.tasks;
    final current = view.current;
    final now = staged && !questline.isDone && section == current;
    // Bagian sesudah yang sedang berjalan boleh diisi belakangan.
    final later =
        current != null &&
        view.sections.indexOf(section) > view.sections.indexOf(current);
    final name = target?.name ?? l10n.withoutSection;
    final missed = tasks.where((task) => task.isMissed).length;

    final header = Row(
      children: [
        if (staged) ...[
          if (target == null)
            const RelicBadge.icon(Icons.more_horiz)
          else if (section.isFinished)
            const RelicBadge.icon(Icons.check, lit: true)
          else
            RelicBadge.number(number, lit: now),
          const SizedBox(width: 6),
        ] else
          const SizedBox(width: 4, height: 40),
        Expanded(
          // Kolom sempit: hitungannya turun ke bawah namanya.
          child: Wrap(
            alignment: WrapAlignment.spaceBetween,
            crossAxisAlignment: WrapCrossAlignment.center,
            spacing: 6,
            children: [
              Semantics(
                header: true,
                child: Text(
                  name,
                  maxLines: 3,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontFamily: titleFont,
                    color: c.goldTitle,
                    fontSize: 15.5,
                    height: 1.2,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              if (tasks.isNotEmpty || staged)
                Text(
                  tasks.isEmpty
                      ? l10n.noTasksYet
                      : l10n.countOf(section.done, tasks.length),
                  style: TextStyle(color: c.textSecondary, fontSize: 13),
                ),
            ],
          ),
        ),
        if (target != null)
          IconButton(
            tooltip: l10n.sectionMenu(name),
            onPressed: () => showSectionMenu(context, ref, questline, section),
            color: c.text,
            constraints: const BoxConstraints(minWidth: 30, minHeight: 40),
            padding: EdgeInsets.zero,
            icon: const Icon(Icons.more_horiz, size: 20),
          ),
      ],
    );

    final children = <Widget>[
      header,
      RelicProgressLine(
        value: tasks.isEmpty ? 0 : section.done / tasks.length,
        missed: tasks.isEmpty ? 0 : missed / tasks.length,
      ),
      const SizedBox(height: 4),
      for (final task in tasks)
        _TaskCard(
          task,
          key: ValueKey(task.id),
          info: _info(task, l10n),
          today: staged && task.isOpen && task.plannedDate == today,
          late: task.isOpen && (task.dueDate?.isBefore(today) ?? false),
        ),
      // Milestone yang masih kosong: isinya di tengah ruang yang tersisa.
      if (staged && tasks.isEmpty)
        Expanded(
          // "Belum ada tugas" sudah tertulis di judulnya. Layar pendek:
          // keterangannya digulir, tidak meluap.
          child: later || now
              ? Center(
                  child: SingleChildScrollView(child: _Empty(later: later)),
                )
              : const SizedBox.shrink(),
        )
      else ...[
        if (tasks.isEmpty) const _GroupEmpty(),
        if (staged) const Spacer(),
      ],
      if (target != null) ...[
        const SizedBox(height: 8),
        DashedButton(
          label: l10n.addTaskHere,
          onTap: () => showQuickAddSheet(
            context,
            questlineId: questline.id,
            sectionId: target.id,
          ),
        ),
      ],
    ];
    final body = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: children,
    );

    // Kelompok memakai panel berukir, milestone memakai kotak bersudut potong.
    if (!staged) {
      return RelicPanel(
        padding: const EdgeInsets.fromLTRB(10, 8, 10, 10),
        child: body,
      );
    }
    return DecoratedBox(
      decoration: ShapeDecoration(
        color: c.panel,
        shadows: [if (now) BoxShadow(color: c.glow, spreadRadius: 4)],
        shape: cutCorners(
          12,
          color: now ? c.gold : c.goldPale,
          width: now ? 1.8 : 1.3,
        ),
      ),
      // Yang sedang berjalan berbingkai ganda.
      child: CustomPaint(
        foregroundPainter: now ? _InnerFrame(c.gold) : null,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(10, 8, 10, 10),
          child: body,
        ),
      ),
    );
  }

  String? _info(Task task, AppLocalizations l10n) {
    final due = task.dueDate;
    final date = due == null ? null : shortDate(due, l10n.localeName);
    if (task.isMissed) return [l10n.missed, ?date].join(' · ');
    if (view.questline.isStaged) {
      return task.isDone ? null : planLabel(task, today, l10n);
    }
    return date;
  }
}

/// Kelompok yang belum punya tugas.
class _GroupEmpty extends StatelessWidget {
  const _GroupEmpty();

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 18),
    child: Text(
      AppLocalizations.of(context).noTasksYet,
      textAlign: TextAlign.center,
      style: TextStyle(color: context.relic.textSecondary, fontSize: 14),
    ),
  );
}

/// Milestone yang belum punya tugas: lampu dan keterangannya.
class _Empty extends StatelessWidget {
  const _Empty({required this.later});

  final bool later;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final c = context.relic;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 18),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          CustomPaint(
            painter: _Bulb(c),
            child: const SizedBox.square(dimension: 60),
          ),
          const SizedBox(height: 8),
          ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 176),
            child: Text(
              later ? l10n.fillWhenNear : l10n.addFirstTaskBelow,
              textAlign: TextAlign.center,
              style: TextStyle(color: c.textSecondary, fontSize: 14),
            ),
          ),
        ],
      ),
    );
  }
}

/// Lampu biru di segi delapan yang bersinar.
class _Bulb extends CustomPainter {
  _Bulb(this.colors);

  final RelicColors colors;

  @override
  void paint(Canvas canvas, Size size) {
    final c = colors;
    final center = size.center(Offset.zero);
    Paint line(Color color, double width) => Paint()
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round
      ..strokeWidth = width
      ..color = color;
    canvas
      ..drawPath(octagon(center, 30), Paint()..color = c.glow)
      ..drawPath(octagon(center, 25), Paint()..color = c.panel)
      ..drawPath(octagon(center, 25), line(c.gold, 1.4));
    // Digambar di bidang 24x24 seperti ikon questline, selebar 26.
    canvas
      ..translate(center.dx - 13, center.dy - 13)
      ..scale(26 / 24)
      ..drawPath(
        svgPath(
          'M9 17h6M10 20h4M15 14.5c.3-1 .8-1.6 1.4-2.2a6 6 0 1 0-8.8 0'
          'c.6.6 1.1 1.2 1.4 2.2Z',
        ),
        line(c.accent, 1.5 * 24 / 26),
      );
  }

  @override
  bool shouldRepaint(_Bulb old) => old.colors != colors;
}

class _InnerFrame extends CustomPainter {
  _InnerFrame(this.color);

  final Color color;

  @override
  void paint(Canvas canvas, Size size) => canvas.drawPath(
    cutCorners(9).getOuterPath((Offset.zero & size).deflate(4.5)),
    Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 0.8
      ..color = color,
  );

  @override
  bool shouldRepaint(_InnerFrame old) => old.color != color;
}

class _TaskCard extends ConsumerWidget {
  const _TaskCard(
    this.task, {
    super.key,
    required this.info,
    required this.today,
    required this.late,
  });

  final Task task;
  final String? info;

  /// Dikerjakan hari ini, keterangannya berwarna.
  final bool today;
  final bool late;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final c = context.relic;
    return Padding(
      padding: const EdgeInsets.only(top: 7),
      child: Material(
        color: task.isOpen ? c.panel : c.mutedPanel,
        shape: cutCorners(
          8,
          color: task.isMissed
              ? c.missedLine
              : task.isDone
              ? c.mutedLine
              : c.goldPale,
          width: 1.2,
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: () => showTaskDetailSheet(context, task.id),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(2, 4, 10, 4),
            child: Row(
              children: [
                RelicCheckbox(
                  value: task.isDone,
                  missed: task.isMissed,
                  label: task.title,
                  dense: true,
                  ring: task.ring(c),
                  onChanged: (done) async {
                    ChangeTimer.start();
                    final tasks = await ref.read(taskRepositoryProvider.future);
                    await tasks.setDone(task.id, done: done);
                  },
                ),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      StrikeText(
                        task.title,
                        struck: task.isDone,
                        struckColor: c.textSecondary,
                        maxLines: 3,
                        style: TextStyle(
                          color: task.isMissed ? c.textSecondary : c.text,
                          fontSize: 14.5,
                          height: 1.2,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                      if (info case final info?)
                        Text(
                          info,
                          style: TextStyle(
                            color: task.isMissed
                                ? c.missedText
                                : late
                                ? c.danger
                                : today
                                ? c.accent
                                : c.textSecondary,
                            fontSize: 12.5,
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
    );
  }
}
