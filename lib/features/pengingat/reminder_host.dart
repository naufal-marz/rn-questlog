import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/l10n/app_localizations.dart';
import '../../core/navigation/router.dart';
import '../../core/time/current_day.dart';
import '../../core/time/dates.dart';
import '../../game/daily_quest.dart';
import '../../game/xp.dart';
import '../akun/auth_repository.dart';
import '../hari/daily_log_repository.dart';
import '../karakter/xp_repository.dart';
import '../minggu/review_repository.dart';
import '../minggu/week_plan.dart';
import '../tugas/task_repository.dart';
import 'reminder_plan.dart';
import 'reminder_service.dart';
import 'reminder_state.dart';

/// Jam yang dipakai untuk menjadwalkan. Diganti di tes.
final reminderClockProvider = Provider<DateTime Function()>(
  (ref) => DateTime.now,
);

/// Membungkus seluruh aplikasi: menjaga jadwal notifikasi di HP tetap sesuai
/// dengan keadaan akun, dan membuka halaman yang tepat saat notifikasinya
/// diketuk. Di web dan tempat lain tanpa pengingat, tidak melakukan apa pun.
class ReminderHost extends ConsumerStatefulWidget {
  const ReminderHost({super.key, required this.child});

  final Widget child;

  @override
  ConsumerState<ReminderHost> createState() => _ReminderHostState();
}

class _ReminderHostState extends ConsumerState<ReminderHost>
    with WidgetsBindingObserver {
  /// Ditunggu sebentar, karena satu tindakan sering mengubah beberapa hal.
  static const _settle = Duration(milliseconds: 800);

  ReminderService? _service;
  StreamSubscription<void>? _auth;
  final _watched = <ProviderSubscription<Object?>>[];
  ProviderSubscription<Object?>? _review;
  DateTime? _reviewMonday;
  String? _userId;
  Timer? _timer;

  /// Semua perintah ke HP antre di sini, supaya tidak saling mendahului.
  Future<void> _queue = Future.value();

  @override
  void initState() {
    super.initState();
    _service = ref.read(reminderServiceProvider);
    final service = _service;
    if (service == null) return;
    WidgetsBinding.instance.addObserver(this);
    final auth = ref.read(authRepositoryProvider);
    _auth = auth.changes.listen((_) => _account());
    ref.listenManual(currentDayProvider, (_, _) => _changed());
    ref.listenManual(reminderSettingsProvider, (_, _) => _changed());
    ref.listenManual(planMadeProvider, (_, _) => _changed());
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      if (!mounted) return;
      _account(first: true);
      await service.init(_open);
      final payload = await service.launchPayload();
      if (mounted && payload != null) await _open(payload);
    });
  }

  @override
  void dispose() {
    if (_service != null) WidgetsBinding.instance.removeObserver(this);
    _auth?.cancel();
    _timer?.cancel();
    super.dispose();
  }

  /// Zona waktu bisa berganti selama aplikasinya ditinggal.
  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) _changed();
  }

  @override
  void didChangeLocales(List<Locale>? locales) => _changed();

  /// Masuk, keluar, atau berganti akun.
  void _account({bool first = false}) {
    if (!mounted) return;
    final auth = ref.read(authRepositoryProvider);
    final userId = auth.isSignedIn ? auth.userId : null;
    if (userId == _userId && !first) return;
    _userId = userId;
    for (final subscription in _watched) {
      subscription.close();
    }
    _watched.clear();
    _review?.close();
    _review = null;
    _reviewMonday = null;
    _timer?.cancel();
    // Jadwal akun sebelumnya tidak boleh tersisa. Saat aplikasi baru dibuka
    // dalam keadaan masuk, jadwalnya milik akun ini, jadi dibiarkan sampai
    // diperbarui.
    if (!first || userId == null) _run(_service!.cancelAll);
    if (userId == null) return;
    // Sesudah providernya berganti ke akun yang baru.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || _userId != userId || _watched.isNotEmpty) return;
      _watched
        ..add(ref.listenManual(tasksProvider, (_, _) => _changed()))
        ..add(ref.listenManual(xpEventsProvider, (_, _) => _changed()));
      _changed();
    });
    WidgetsBinding.instance.scheduleFrame();
  }

  void _changed() {
    if (!mounted || _userId == null) return;
    _timer?.cancel();
    _timer = Timer(_settle, _rebuild);
  }

  void _run(Future<void> Function() action) {
    _queue = _queue.then((_) => action()).catchError((Object error) {
      debugPrint('Pengingat: $error');
    });
  }

  AppLocalizations get _texts => lookupAppLocalizations(
    basicLocaleListResolution(
      WidgetsBinding.instance.platformDispatcher.locales,
      AppLocalizations.supportedLocales,
    ),
  );

  void _rebuild() {
    final userId = _userId;
    if (!mounted || userId == null) return;
    final now = ref.read(reminderClockProvider)();
    final monday = mondayOf(now);
    if (_reviewMonday != monday) {
      _review?.close();
      _reviewMonday = monday;
      _review = ref.listenManual(
        reviewedAtProvider(monday),
        (_, _) => _changed(),
      );
    }
    final tasks = ref.read(tasksProvider).value;
    final events = ref.read(xpEventsProvider).value;
    final reviewed = ref.read(reviewedAtProvider(monday));
    // Selama datanya belum terbaca, jadwal yang ada dibiarkan.
    if (tasks == null || events == null || !reviewed.hasValue) return;
    final planMade = ref.read(planMadeProvider.notifier);
    final firstReview = firstReviewOn(
      ref.read(authRepositoryProvider).signedUpAt,
    );
    final texts = _texts;
    final plan = planReminders(
      now: now,
      settings: ref.read(reminderSettingsProvider),
      texts: texts,
      planMade: (day) =>
          planMade.covers(userId, day) ||
          tasks.any((task) => task.focusDate == day),
      questDone: (day) =>
          tasksDoneOn(events, day) >= dailyQuestGoal ||
          events.any((e) => e.source == XpSource.dailyQuest && e.day == day),
      reviewDone: (sunday) =>
          firstReview != null && sunday.isBefore(firstReview) ||
          reviewed.value != null && mondayOf(sunday) == monday,
    );
    final channels = {
      ReminderKind.plan: texts.reminderPlan,
      ReminderKind.quest: texts.dailyQuest,
      ReminderKind.review: texts.reviewWeek,
    };
    _run(() => _service!.replaceAll(plan, channels));
  }

  /// Membuka halaman milik notifikasi yang diketuk. Kalau belum masuk, router
  /// sudah menampilkan Masuk.
  Future<void> _open(String payload) async {
    if (!mounted || !ref.read(authRepositoryProvider).isSignedIn) return;
    final parts = payload.split(':');
    final kind = ReminderKind.values.asNameMap()[parts.first];
    if (kind == null) return;
    final router = ref.read(routerProvider);
    await WidgetsBinding.instance.endOfFrame;
    if (!mounted) return;
    final location = router.routerDelegate.currentConfiguration.isEmpty
        ? ''
        : router.routerDelegate.currentConfiguration.last.matchedLocation;
    Route<Object?>? top;
    router.routerDelegate.navigatorKey.currentState?.popUntil((route) {
      top = route;
      return true; // Hanya melihat, tidak menutup apa pun.
    });
    // Lembar, kotak pilihan, atau Questline yang sedang dibuat bisa berisi
    // ketikan yang belum tersimpan. Aplikasinya cukup muncul di depan.
    if (top is PopupRoute || location == '/buat-questline') return;
    final date = parts.length > 1 ? parseIsoDate(parts[1]) : null;
    switch (kind) {
      case ReminderKind.quest:
        router.go('/hari-ini');
      case ReminderKind.plan:
        if (location == '/rencana-hari') return;
        unawaited(router.push('/rencana-hari'));
        // Supaya panduan hariannya tidak terbuka sekali lagi.
        try {
          final logs = await ref.read(dailyLogRepositoryProvider.future);
          await logs.open(today(), plan: true);
        } on Object catch (error) {
          debugPrint('Pengingat: $error');
        }
      case ReminderKind.review:
        final page = '/review-minggu/${toIsoDate(mondayOf(date ?? today()))}';
        if (location.startsWith('/review-minggu')) return;
        unawaited(router.push(page));
    }
  }

  @override
  Widget build(BuildContext context) => widget.child;
}
