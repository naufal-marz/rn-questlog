import 'package:flutter/material.dart';

import '../../core/theme/relic_colors.dart';
import '../../core/widgets/fold.dart';
import '../../core/widgets/strike_text.dart';
import 'task.dart';
import 'task_row.dart';
import 'today_plan.dart';

enum TodayPart { focus, overdue, others, done }

/// Satu tugas seperti yang sedang tampil, termasuk yang sedang melipat pergi.
class BoardRow {
  const BoardRow(this.task, {this.leaving = false, this.fresh = false});

  final Task task;

  /// Sedang melipat, sebentar lagi hilang dari bagian ini.
  final bool leaving;

  /// Baru datang di bagian ini, jadi tampil dengan membuka lipatan.
  final bool fresh;
}

/// Isi layar Hari Ini, sudah dibagi per bagian.
class Board {
  const Board(this._rows);

  final Map<TodayPart, List<BoardRow>> _rows;

  List<BoardRow> operator [](TodayPart part) => _rows[part]!;

  /// Tidak ada lagi yang perlu dikerjakan atau dipilih.
  bool get isEmpty =>
      TodayPart.values.every((p) => p == TodayPart.done || this[p].isEmpty);
}

extension BoardRows on List<BoardRow> {
  /// Yang masih tinggal di bagian ini.
  int get staying => where((row) => !row.leaving).length;
}

/// Menunda perpindahan tugas di layar supaya mata sempat mengikutinya: tugas
/// yang dicentang tercoret dulu di tempatnya, lalu melipat pergi. Datanya
/// sendiri sudah tersimpan sejak dicentang.
class TodayBoard extends StatefulWidget {
  const TodayBoard({super.key, required this.plan, required this.builder});

  final TodayPlan plan;
  final Widget Function(BuildContext context, Board board) builder;

  @override
  State<TodayBoard> createState() => _TodayBoardState();
}

class _Leaving {
  _Leaving(this.part, this.clock, this.wait);

  final TodayPart part;
  final AnimationController clock;

  /// Bagian dari [clock] sebelum barisnya mulai melipat, 0 sampai 1.
  final double wait;

  bool folding = false;
}

class _TodayBoardState extends State<TodayBoard> with TickerProviderStateMixin {
  /// Waktu untuk melihat tugas yang sudah tercoret, dan membatalkannya.
  static const _pause = Duration(milliseconds: 200);

  /// Perubahan yang lebih banyak dari ini, misalnya data yang baru terunduh,
  /// langsung ditampilkan tanpa animasi.
  static const _maxAnimated = 10;

  late Map<TodayPart, List<Task>> _shown = _parts(widget.plan);
  final _leaving = <String, _Leaving>{};
  var _fresh = <(TodayPart, String)>{};

  static Map<TodayPart, List<Task>> _parts(TodayPlan plan) => {
    TodayPart.focus: plan.focus,
    TodayPart.overdue: plan.overdue,
    TodayPart.others: plan.others,
    TodayPart.done: plan.done,
  };

  @override
  void didUpdateWidget(TodayBoard old) {
    super.didUpdateWidget(old);
    if (!identical(old.plan, widget.plan)) _update();
  }

  @override
  void dispose() {
    for (final leaving in _leaving.values) {
      leaving.clock.dispose();
    }
    super.dispose();
  }

  void _update() {
    final next = _parts(widget.plan);
    final now = {
      for (final MapEntry(key: part, value: tasks) in next.entries)
        for (final task in tasks) task.id: (part: part, task: task),
    };

    // Siapa yang pergi, dan berapa lama ditahan sebelum melipat.
    final departures = <String, (TodayPart, Duration)>{};
    for (final MapEntry(key: part, value: tasks) in _shown.entries) {
      for (final task in tasks) {
        final to = now[task.id];
        final leaving = _leaving[task.id];
        if (to != null && (to.part == part || to.part == TodayPart.focus)) {
          _leaving.remove(task.id)?.clock.dispose();
        } else if (leaving != null) {
          if (to == null) _fold(leaving);
        } else if (to == null) {
          departures[task.id] = (part, Duration.zero);
        } else if (to.task.isDone != task.isDone) {
          departures[task.id] = (
            part,
            to.task.isDone ? strikeTime + _pause : strikeTime,
          );
        }
      }
    }
    if (departures.length <= _maxAnimated &&
        !MediaQuery.disableAnimationsOf(context)) {
      departures.forEach((id, value) => _depart(id, value.$1, value.$2));
    }

    final shown = {
      for (final MapEntry(key: part, value: tasks) in next.entries)
        part: _merge(part, tasks, now.map((id, to) => MapEntry(id, to.task))),
    };
    final fresh = {
      for (final MapEntry(key: part, value: tasks) in shown.entries)
        for (final task in tasks)
          if (!_shown[part]!.any((old) => old.id == task.id)) (part, task.id),
    };
    _shown = shown;
    _fresh = fresh.length <= _maxAnimated ? fresh : {};
    // Hanya untuk tampil pertama, bukan setiap kali digulir ke layar.
    WidgetsBinding.instance.addPostFrameCallback((_) => _fresh = {});
  }

  /// [tasks] ditambah yang sedang pergi dari [part], di tempatnya semula.
  List<Task> _merge(
    TodayPart part,
    List<Task> tasks,
    Map<String, Task> latest,
  ) {
    final result = [
      for (final task in tasks)
        if (!_leaving.containsKey(task.id)) task,
    ];
    var at = 0;
    for (final old in _shown[part]!) {
      if (_leaving[old.id]?.part == part) {
        result.insert(at++, latest[old.id] ?? old);
      } else {
        final index = result.indexWhere((task) => task.id == old.id);
        if (index >= 0) at = index + 1;
      }
    }
    return result;
  }

  void _depart(String id, TodayPart part, Duration wait) {
    final total = wait + foldTime;
    final clock = AnimationController(vsync: this, duration: total);
    final leaving = _Leaving(
      part,
      clock,
      wait.inMilliseconds / total.inMilliseconds,
    );
    _leaving[id] = leaving;
    if (wait == Duration.zero) leaving.folding = true;
    clock
      ..addListener(() {
        if (!leaving.folding && clock.value >= leaving.wait) {
          setState(() => _fold(leaving));
        }
      })
      ..addStatusListener((status) {
        if (!status.isCompleted) return;
        _leaving.remove(id);
        _shown[part] = [
          for (final task in _shown[part]!)
            if (task.id != id) task,
        ];
        setState(_update);
        clock.dispose();
      })
      ..forward();
  }

  /// Mulai melipat. Jamnya diulang dari sini supaya selesainya tepat bersamaan
  /// dengan animasi barisnya, walau ada bingkai yang terlambat.
  void _fold(_Leaving leaving) {
    if (leaving.folding) return;
    leaving
      ..folding = true
      ..clock.forward(from: leaving.wait);
  }

  @override
  Widget build(BuildContext context) => widget.builder(
    context,
    Board({
      for (final MapEntry(key: part, value: tasks) in _shown.entries)
        part: [
          for (final task in tasks)
            BoardRow(
              task,
              leaving: _leaving[task.id]?.folding ?? false,
              fresh: _fresh.contains((part, task.id)),
            ),
        ],
    }),
  );
}

/// Baris ke-[index] dari [rows], dengan garis pemisah di atasnya.
class BoardRowTile extends StatelessWidget {
  BoardRowTile(this.rows, this.index, {this.look = TaskLook.normal})
    : super(key: ValueKey(rows[index].task.id));

  final List<BoardRow> rows;
  final int index;
  final TaskLook look;

  @override
  Widget build(BuildContext context) {
    final c = context.relic;
    final row = rows[index];
    final focus = look == TaskLook.focus;
    return Fold(
      visible: !row.leaving,
      appear: row.fresh,
      child: Column(
        children: [
          if (rows.take(index).any((above) => !above.leaving))
            Divider(
              height: 1,
              indent: focus ? 52 : 54,
              endIndent: focus ? 18 : 14,
              color: look == TaskLook.done ? c.mutedLine : c.divider,
            ),
          TaskRow(
            row.task,
            look: look,
            leaving: row.leaving,
            swipeHint: look != TaskLook.done && row.task.isOpen,
          ),
        ],
      ),
    );
  }
}
