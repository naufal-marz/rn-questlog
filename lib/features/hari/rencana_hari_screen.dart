import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/l10n/app_localizations.dart';
import '../../core/sync/change_timer.dart';
import '../../core/sync/sync_service.dart';
import '../../core/time/current_day.dart';
import '../../core/time/dates.dart';
import '../../core/widgets/relic_background.dart';
import '../../core/widgets/relic_footer.dart';
import '../../core/widgets/relic_steps.dart';
import '../../game/habit_history.dart';
import '../habit/habit.dart';
import '../habit/habit_repository.dart';
import '../habit/habit_today.dart';
import '../akun/auth_repository.dart';
import '../pengingat/reminder_state.dart';
import '../minggu/review_repository.dart';
import '../questline/questline_repository.dart';
import '../questline/questline_view.dart';
import '../tugas/delete_task.dart';
import '../tugas/focus_choices.dart';
import '../tugas/hari_ini_screen.dart';
import '../tugas/task.dart';
import '../tugas/task_repository.dart';
import '../tugas/today_plan.dart';
import 'day_choices.dart';
import 'new_week_page.dart';
import 'pick_tasks_step.dart';
import 'week_invite.dart';
import 'yesterday_step.dart';

/// Layar 05 Rencanakan Hari Ini: bereskan kemarin, pilih tugas, pilih fokus.
///
/// Sama seperti Rencanakan Minggu, setiap langkah tersimpan saat menekan
/// tombol utamanya. Lewati dan Kembali tidak menyimpan langkah yang terbuka.
class RencanaHariScreen extends ConsumerStatefulWidget {
  const RencanaHariScreen({super.key});

  @override
  ConsumerState<RencanaHariScreen> createState() => _RencanaHariScreenState();
}

class _RencanaHariScreenState extends ConsumerState<RencanaHariScreen> {
  /// Kosong sampai tugasnya termuat, karena langkah pertama bisa dilewati.
  int? _step;

  /// Langkahnya dipilih sebelum data akunnya selesai diunduh, misalnya karena
  /// jaringannya lambat sampai dianggap offline. Jadi, perlu dipilih ulang.
  var _guessed = false;
  var _saving = false;

  /// Halaman pembuka hari Senin sudah dilewati atau tidak diperlukan, jadi
  /// tidak muncul lagi di tengah langkah.
  var _started = false;

  /// Halaman pembukanya sempat tampil, jadi hasil minggu lalu sudah terbaca.
  var _opened = false;

  final _verdicts = <String, Verdict>{};

  /// Yang sakelar Terlewatnya menyala.
  final _missed = <String>{};

  /// Pilihan untuk Ikrar kemarin yang belum diisi.
  final _marks = <String, HabitMark>{};

  /// Yang centangnya diubah di langkah kedua.
  final _changed = <String, bool>{};

  /// Urutan fokus. Kosong berarti mengikuti yang tersimpan.
  List<String>? _focus;

  DateTime get _today => ref.read(currentDayProvider);

  /// Data akunnya sedang diunduh untuk pertama kali di perangkat ini. Tanpa
  /// menunggunya, langkah pertama bisa terlewat karena tugasnya masih kosong.
  /// Saat offline tidak ditunggu.
  bool get _downloading => switch (ref.watch(syncStateProvider)) {
    AsyncData(:final value) => !value.loaded && !value.offline,
    AsyncError() => false,
    _ => true,
  };

  List<HabitHistory> _vows() =>
      unfilledVows(ref.read(habitsProvider).value ?? const []);

  /// Tidak ada tugas atau Ikrar kemarin yang perlu dibereskan.
  bool _isSettled(List<Task> tasks) =>
      yesterdayLeftovers(tasks, _today).isEmpty && _vows().isEmpty;

  int _stepFor(List<Task> tasks) {
    final done = _isSettled(tasks);
    // Sisanya bisa habis selama layar ini terbuka, misalnya setelah dibereskan
    // di Review Minggu.
    if (_step == 1 && done && !_saving) _step = 2;
    if (_step == null) _guessed = !_downloaded;
    return _step ??= done ? 2 : 1;
  }

  bool get _downloaded => ref.watch(syncStateProvider).value?.loaded ?? false;

  /// Memilih ulang langkahnya setelah unduhan selesai, selama pilihan di
  /// langkah kedua belum disentuh.
  void _checkGuess(AsyncValue<Object?> tasks, AsyncValue<Object?> habits) {
    if (!_guessed || !_downloaded || tasks.isLoading || habits.isLoading) {
      return;
    }
    _guessed = false;
    if (_step == 2 && _changed.isEmpty && !_saving) _step = null;
  }

  /// Halaman pembuka hari Senin, selama minggu lalu belum direview atau minggu
  /// ini belum direncanakan. Kosong kalau tidak diperlukan.
  Widget? _opening(List<Task>? tasks, List<QuestlineView>? quests) {
    if (_started || _today.weekday != DateTime.monday) return null;
    final review = ref.watch(reviewStateProvider);
    if (tasks == null || quests == null || review.loading) {
      return const Scaffold(body: RelicBackground());
    }
    final planned = isWeekPlanned(tasks, quests, _today);
    if (!review.due && planned) {
      _started = true;
      return null;
    }
    _opened = true;
    return NewWeekPage(
      today: _today,
      tasks: tasks,
      planned: planned,
      onLater: () => setState(() => _started = true),
    );
  }

  bool _isLocked(Task task) => task.dueDate == _today;

  bool _isPicked(Task task) =>
      _isLocked(task) || (_changed[task.id] ?? task.plannedDate == _today);

  List<String> _pickedFocus(TodayPlan plan) =>
      plan.pickedFocus(_focus ?? [for (final task in plan.focus) task.id]);

  DayChoices _choices(List<Task> tasks) => DayChoices.of(
    tasks,
    _today,
    quests: ref.read(questlineViewsProvider) ?? const <QuestlineView>[],
  );

  void _close() => context.canPop() ? context.pop() : context.go('/hari-ini');

  void _back() {
    final tasks = ref.read(tasksProvider).value ?? const [];
    switch (_step) {
      case 3:
        setState(() => _step = 2);
      case 2 when !_isSettled(tasks):
        setState(() => _step = 1);
      case _:
        _close();
    }
  }

  Future<void> _save(
    Future<void> Function(TaskRepository repository) action,
    VoidCallback then,
  ) async {
    if (_saving) return;
    setState(() => _saving = true);
    ChangeTimer.start();
    try {
      await action(await ref.read(taskRepositoryProvider.future));
      if (mounted) then();
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  /// Menjalankan keputusan langkah pertama. Yang dihapus bisa diurungkan.
  Future<void> _settle(TaskRepository repository, List<Task> tasks) async {
    final l10n = AppLocalizations.of(context);
    final messenger = ScaffoldMessenger.of(context);
    final left = {
      for (final task in yesterdayLeftovers(tasks, _today)) task.id,
    };
    final remove = <String>[];
    final later = <String>[];
    final days = <String, DateTime?>{};
    for (final MapEntry(key: id, value: verdict) in _verdicts.entries) {
      if (!left.contains(id)) continue;
      if (verdict.delete) {
        remove.add(id);
      } else if (verdict.day == null) {
        later.add(id);
      } else {
        days[id] = verdict.day;
      }
    }
    final monday = mondayOf(_today);
    if (days.isNotEmpty) await repository.planDays(monday, days);
    final missed = [
      for (final id in _missed)
        if (left.contains(id) && !remove.contains(id)) id,
    ];
    if (remove.isEmpty && later.isEmpty && missed.isEmpty) return;
    final deleted = await repository.settle(
      monday,
      toLater: later,
      missed: missed,
      remove: remove,
    );
    if (deleted.isEmpty || !messenger.mounted) return;
    showUndoMessage(
      messenger,
      text: l10n.tasksDeletedCount(deleted.length),
      undo: l10n.undo,
      onUndo: () => repository.restoreAll(deleted),
    );
  }

  Future<void> _fillVows() async {
    final left = {for (final history in _vows()) history.habit.id};
    if (!_marks.keys.any(left.contains)) return;
    final repository = await ref.read(habitRepositoryProvider.future);
    for (final MapEntry(key: id, value: mark) in _marks.entries) {
      if (left.contains(id)) {
        await repository.mark(id, addDays(_today, -1), mark);
      }
    }
  }

  void _next(int step, List<Task> tasks) {
    void go(int next) => setState(() => _step = next);
    switch (step) {
      case 1:
        _save(
          (r) async {
            await _settle(r, tasks);
            await _fillVows();
          },
          () {
            _verdicts.clear();
            _missed.clear();
            _marks.clear();
            go(2);
          },
        );
      case 2:
        final days = <String, DateTime?>{};
        for (final task in _choices(tasks).all) {
          final picked = _changed[task.id];
          if (picked == null || picked == (task.plannedDate == _today)) {
            continue;
          }
          // Yang batal tetap tercatat untuk minggu ini, tanpa hari.
          days[task.id] = picked ? _today : null;
        }
        _save((r) => r.planDays(mondayOf(_today), days), () {
          _changed.clear();
          go(3);
        });
      case _:
        final plan = TodayPlan.of(tasks, _today);
        _save((r) => r.setFocus(_today, _pickedFocus(plan)), () {
          if (ref.read(authRepositoryProvider).userId case final userId?) {
            ref.read(planMadeProvider.notifier).mark(userId, _today);
          }
          _close();
        });
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final today = ref.watch(currentDayProvider);
    final latest = ref.watch(tasksProvider);
    final habits = ref.watch(habitsProvider);
    _checkGuess(latest, habits);
    // Setelah langkahnya terpilih, layar ini tidak kembali menunggu.
    final downloading = _downloading && _step == null;
    final tasks =
        downloading || _step == null && (latest.isLoading || habits.isLoading)
        ? null
        : latest.value;
    final quests = ref.watch(questlineViewsProvider);
    // Selama mengunduh, yang tampil adalah loading di dalam panduannya.
    if (downloading ? null : _opening(tasks, quests) case final opening?) {
      return PopScope(
        canPop: false,
        onPopInvokedWithResult: (didPop, _) {
          if (!didPop) _close();
        },
        child: opening,
      );
    }
    final step = tasks == null ? 1 : _stepFor(tasks);
    final (question, subtitle) = switch (step) {
      1 => (l10n.yesterdayQuestion, l10n.yesterdaySubtitle),
      2 => (l10n.todayQuestion, l10n.todaySubtitle),
      _ => (l10n.focusQuestion, l10n.focusSubtitle),
    };
    final isFirst =
        step == 1 || step == 2 && (tasks == null || _isSettled(tasks));

    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _back();
      },
      child: RelicSteps(
        title: l10n.planToday,
        step: step,
        question: question,
        subtitle: subtitle,
        onBack: _back,
        onSkip: _close,
        footer: RelicFooter(
          secondaryLabel: step == 1 ? null : l10n.back,
          onSecondary: _back,
          label: step == 3 ? l10n.startToday : l10n.next,
          onPressed: tasks == null || _saving ? null : () => _next(step, tasks),
        ),
        slivers: [
          SliverToBoxAdapter(
            child: WeekInfo(isFirst: isFirst, step: step, showResult: !_opened),
          ),
          TasksLoading(
            builder: (plan, tasks) => switch (step) {
              1 => SliverToBoxAdapter(
                child: YesterdayStep(
                  tasks: yesterdayLeftovers(tasks, today),
                  verdicts: _verdicts,
                  onChanged: (task, verdict) => setState(
                    () => verdict == null
                        ? _verdicts.remove(task.id)
                        : _verdicts[task.id] = verdict,
                  ),
                  missed: _missed,
                  onMissed: (task, missed) => setState(() {
                    if (!missed) {
                      _missed.remove(task.id);
                      return;
                    }
                    _missed.add(task.id);
                    // Pilihan harinya batal. Pilihan Hapus tetap.
                    if (_verdicts[task.id]?.delete == false) {
                      _verdicts.remove(task.id);
                    }
                  }),
                  vows: _vows(),
                  marks: _marks,
                  onMarked: (id, mark) => setState(
                    () => mark == null ? _marks.remove(id) : _marks[id] = mark,
                  ),
                ),
              ),
              2 => SliverToBoxAdapter(
                child: PickTasksStep(
                  choices: _choices(tasks),
                  isPicked: _isPicked,
                  isLocked: _isLocked,
                  onChanged: (task, picked) =>
                      setState(() => _changed[task.id] = picked),
                ),
              ),
              _ => SliverMainAxisGroup(
                slivers: [
                  FocusChoices(
                    choices: plan.focusChoices,
                    picked: _pickedFocus(plan),
                    onPicked: (picked) => setState(() => _focus = picked),
                  ),
                  const SliverToBoxAdapter(child: HabitReminder()),
                ],
              ),
            },
          ),
        ],
      ),
    );
  }
}
