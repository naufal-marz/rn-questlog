import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/device/device_preferences.dart';
import '../../core/sync/sync_service.dart';
import '../tugas/task.dart';
import '../tugas/today_plan.dart';

/// Keadaan tugas, untuk filter dan bagian hasil.
enum TaskStatus { open, missed, done }

extension Status on Task {
  TaskStatus get status => isDone
      ? TaskStatus.done
      : isMissed
      ? TaskStatus.missed
      : TaskStatus.open;
}

/// Apa yang dicari di layar Cari. Filter yang kosong berarti semua.
class TaskSearch {
  const TaskSearch({
    this.text = '',
    this.status,
    this.categoryId,
    this.priority,
    this.questlineId,
  });

  final String text;

  final TaskStatus? status;
  final String? categoryId;
  final Priority? priority;
  final String? questlineId;

  List<String> get words => [
    for (final word in text.toLowerCase().split(RegExp(r'\s+')))
      if (word.isNotEmpty) word,
  ];

  bool get hasFilter =>
      status != null ||
      categoryId != null ||
      priority != null ||
      questlineId != null;

  bool get isEmpty => words.isEmpty && !hasFilter;

  /// Hasilnya selalu mengganti satu isi dan mempertahankan yang lain.
  TaskSearch withText(String text) => TaskSearch(
    text: text,
    status: status,
    categoryId: categoryId,
    priority: priority,
    questlineId: questlineId,
  );

  TaskSearch withStatus(TaskStatus? status) => TaskSearch(
    text: text,
    status: status,
    categoryId: categoryId,
    priority: priority,
    questlineId: questlineId,
  );

  TaskSearch withCategory(String? categoryId) => TaskSearch(
    text: text,
    status: status,
    categoryId: categoryId,
    priority: priority,
    questlineId: questlineId,
  );

  TaskSearch withPriority(Priority? priority) => TaskSearch(
    text: text,
    status: status,
    categoryId: categoryId,
    priority: priority,
    questlineId: questlineId,
  );

  TaskSearch withQuestline(String? questlineId) => TaskSearch(
    text: text,
    status: status,
    categoryId: categoryId,
    priority: priority,
    questlineId: questlineId,
  );

  /// Semua katanya harus ada di nama tugas, dengan urutan bebas.
  bool matches(Task task) {
    if (status case final s? when s != task.status) return false;
    if (categoryId case final id? when id != task.categoryId) return false;
    if (priority case final p? when p != task.priority) return false;
    if (questlineId case final id? when id != task.questlineId) return false;
    final title = task.title.toLowerCase();
    return words.every(title.contains);
  }

  /// Yang belum selesai dan yang terlewat diurutkan dari tanggal terdekat, dan
  /// yang tanpa tanggal di bawah. Yang selesai diurutkan dari yang terbaru.
  ({List<Task> open, List<Task> missed, List<Task> done}) results(
    List<Task> tasks,
  ) {
    final found = [...tasks.where(matches)];
    List<Task> byDay(TaskStatus status) =>
        stableSorted(found.where((task) => task.status == status), (a, b) {
          final (first, second) = (a.searchDay, b.searchDay);
          if (first == null || second == null) {
            return (first == null ? 1 : 0) - (second == null ? 1 : 0);
          }
          return first.compareTo(second);
        });
    return (
      open: byDay(TaskStatus.open),
      missed: byDay(TaskStatus.missed),
      done: stableSorted(
        found.where((task) => task.isDone),
        (a, b) => b.completedAt!.compareTo(a.completedAt!),
      ),
    );
  }
}

extension SearchDay on Task {
  /// Hari yang ditampilkan di hasil: kapan dikerjakan, atau tenggatnya.
  DateTime? get searchDay => plannedDate ?? dueDate;
}

/// Kata yang terakhir dicari, terbaru di depan. Hanya diingat di perangkat
/// ini, terpisah untuk setiap akun.
class RecentSearches extends Notifier<List<String>> {
  static const _limit = 5;

  String get _key => 'recent_searches_${ref.read(sessionProvider)?.userId}';

  @override
  List<String> build() {
    ref.watch(sessionProvider);
    return ref.watch(devicePreferencesProvider).read(_key);
  }

  void add(String text) {
    final word = text.trim();
    if (word.length < 2) return;
    _set([
      word,
      ...state.where((old) => old.toLowerCase() != word.toLowerCase()),
    ]);
  }

  void clear() => _set(const []);

  void _set(List<String> words) {
    state = [...words.take(_limit)];
    ref.read(devicePreferencesProvider).write(_key, state);
  }
}

final recentSearchesProvider = NotifierProvider<RecentSearches, List<String>>(
  RecentSearches.new,
);
