import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../features/akun/auth_repository.dart';
import '../../features/akun/daftar_screen.dart';
import '../../features/akun/masuk_screen.dart';
import '../../features/habit/habit_screen.dart';
import '../../features/karakter/karakter_screen.dart';
import '../../features/minggu/minggu_screen.dart';
import '../../features/minggu/rencana_minggu_screen.dart';
import '../../features/minggu/review_minggu_screen.dart';
import '../../features/tugas/hari_ini_screen.dart';
import '../../features/tugas/pilih_fokus_screen.dart';
import '../time/dates.dart';
import 'app_shell.dart';
import 'page_transitions.dart';

/// Halaman yang hanya untuk pengguna yang belum masuk.
const _accountPages = {'/masuk', '/daftar'};

/// Alamatnya bisa diketik sendiri di web, jadi yang salah dianggap minggu ini.
DateTime _mondayIn(GoRouterState state) {
  final day = DateTime.tryParse(state.pathParameters['minggu'] ?? '');
  return mondayOf(day ?? today());
}

/// Meminta router memeriksa ulang apakah pengguna sudah masuk.
class _ChangeSignal extends ChangeNotifier {
  void send() => notifyListeners();
}

final routerProvider = Provider<GoRouter>((ref) {
  StatefulShellBranch branch(String path, GoRouterWidgetBuilder builder) =>
      StatefulShellBranch(
        routes: [GoRoute(path: path, builder: builder)],
      );

  final auth = ref.watch(authRepositoryProvider);
  final authChanged = _ChangeSignal();
  final subscription = auth.changes.listen((_) => authChanged.send());

  final router = GoRouter(
    initialLocation: '/hari-ini',
    refreshListenable: authChanged,
    redirect: (context, state) {
      final onAccountPage = _accountPages.contains(state.matchedLocation);
      if (!auth.isSignedIn) return onAccountPage ? null : '/masuk';
      return onAccountPage ? '/hari-ini' : null;
    },
    routes: [
      GoRoute(
        path: '/masuk',
        pageBuilder: (context, state) =>
            // Muncul setelah Keluar. Daftar yang masuk di atasnya dari kanan.
            motionPage(
              context,
              state,
              const MasukScreen(),
              entrance: PageEntrance.bottom,
            ),
      ),
      GoRoute(
        path: '/daftar',
        pageBuilder: (context, state) => motionPage(
          context,
          state,
          const DaftarScreen(),
          entrance: PageEntrance.right,
        ),
      ),
      GoRoute(
        path: '/fokus',
        pageBuilder: (context, state) => motionPage(
          context,
          state,
          const PilihFokusScreen(),
          entrance: PageEntrance.right,
        ),
      ),
      for (final (path, builder) in [
        (
          '/rencana-minggu/:minggu',
          (DateTime monday) => RencanaMingguScreen(monday: monday),
        ),
        (
          '/review-minggu/:minggu',
          (DateTime monday) => ReviewMingguScreen(monday: monday),
        ),
      ])
        GoRoute(
          path: path,
          pageBuilder: (context, state) => motionPage(
            context,
            state,
            builder(_mondayIn(state)),
            entrance: PageEntrance.right,
          ),
        ),
      StatefulShellRoute(
        pageBuilder: (context, state, shell) => motionPage(
          context,
          state,
          AppShell(shell: shell),
          entrance: PageEntrance.bottom,
        ),
        navigatorContainerBuilder: (context, shell, children) =>
            SlidingTabs(index: shell.currentIndex, children: children),
        branches: [
          branch('/hari-ini', (_, _) => const HariIniScreen()),
          branch('/weekly', (_, _) => const MingguScreen()),
          branch('/habit', (_, _) => const HabitScreen()),
          branch('/karakter', (_, _) => const KarakterScreen()),
        ],
      ),
    ],
  );
  ref.onDispose(() {
    subscription.cancel();
    router.dispose();
    authChanged.dispose();
  });
  return router;
});
