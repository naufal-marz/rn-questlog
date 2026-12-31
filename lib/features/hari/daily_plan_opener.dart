import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/device/device_preferences.dart';
import '../../core/sync/sync_service.dart';
import '../../core/time/dates.dart';
import '../akun/auth_repository.dart';
import '../habit/habit_repository.dart';
import '../pengingat/reminder_service.dart';
import '../pengingat/reminder_state.dart';
import 'daily_log_repository.dart';

/// Membuka Rencanakan Hari Ini sekali sehari, saat aplikasinya dibuka atau
/// dilihat lagi. Di hari pendaftaran tidak terbuka, karena hari itu milik
/// halaman Selamat Datang.
///
/// Kalau pengguna sedang di halaman lain atau di sebuah lembar, panduannya
/// menunggu sampai aplikasinya dibuka lagi.
class DailyPlanOpener extends ConsumerStatefulWidget {
  const DailyPlanOpener({super.key, required this.child});

  final Widget child;

  @override
  ConsumerState<DailyPlanOpener> createState() => _DailyPlanOpenerState();
}

class _DailyPlanOpenerState extends ConsumerState<DailyPlanOpener> {
  late final _lifecycle = AppLifecycleListener(onResume: _open);

  /// Hari yang sudah selesai diperiksa.
  DateTime? _checked;
  var _busy = false;

  @override
  void initState() {
    super.initState();
    _lifecycle;
    // Catatan dari perangkat lain baru ada setelah data akunnya terunduh.
    ref.listenManual(syncStateProvider, (_, next) {
      if (next case AsyncData(value: SyncState(loaded: true))) _open();
    }, fireImmediately: true);
  }

  @override
  void dispose() {
    _lifecycle.dispose();
    super.dispose();
  }

  bool get _onTop =>
      mounted &&
      (ModalRoute.of(context)?.isCurrent ?? false) &&
      ref.read(authRepositoryProvider).isSignedIn;

  Future<void> _open() async {
    final loaded = switch (ref.read(syncStateProvider)) {
      AsyncData(:final value) => value.loaded,
      _ => false,
    };
    final day = today();
    if (!loaded || _busy || _checked == day) return;
    _busy = true;
    try {
      // Halamannya belum terpasang penuh saat aplikasi baru dibuka.
      await WidgetsBinding.instance.endOfFrame;
      if (!_onTop) return;
      // Yang sudah masuk sebelum ada pengingat ditawari sekali, lalu panduan
      // hariannya menyusul.
      if (ref.read(reminderServiceProvider) != null &&
          !reminderIntroDone(ref.read(devicePreferencesProvider))) {
        if (!mounted) return;
        await context.push<void>('/pengingat');
        if (!_onTop) return;
      }
      final signedUp = ref.read(authRepositoryProvider).signedUpAt;
      final repository = await ref.read(dailyLogRepositoryProvider.future);
      if (!_onTop) return;
      final show = await repository.open(
        day,
        plan: signedUp == null || dateOnly(signedUp) != day,
      );
      _checked = day;
      if (show && _onTop && mounted) context.push('/rencana-hari');
      await (await ref.read(habitRepositoryProvider.future)).settle();
    } on Object {
      // Tidak sepenting itu sampai mengganggu. Dicoba lagi saat dibuka lagi.
    } finally {
      _busy = false;
    }
  }

  @override
  Widget build(BuildContext context) => widget.child;
}
