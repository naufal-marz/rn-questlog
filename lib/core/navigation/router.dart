import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../features/akun/auth_repository.dart';
import '../../features/akun/daftar_screen.dart';
import '../../features/akun/masuk_screen.dart';
import '../../features/awal/first_open.dart';
import '../../features/awal/intro_screen.dart';
import '../../features/awal/welcome_screen.dart';
import '../../features/cari/cari_screen.dart';
import '../../features/habit/habit_detail.dart';
import '../../features/habit/habit_screen.dart';
import '../../features/hari/daily_plan_opener.dart';
import '../../features/hari/rencana_hari_screen.dart';
import '../../features/home/home_screen.dart';
import '../../features/karakter/account_page.dart';
import '../../features/karakter/karakter_screen.dart';
import '../../features/karakter/tentang_screen.dart';
import '../../features/kategori/kategori_screen.dart';
import '../../features/minggu/minggu_screen.dart';
import '../../features/minggu/rencana_minggu_screen.dart';
import '../../features/minggu/review_minggu_screen.dart';
import '../../features/papan/paket_persiapan_screen.dart';
import '../../features/papan/papan_quest_screen.dart';
import '../../features/pengingat/reminder_intro_screen.dart';
import '../../features/pengingat/reminder_service.dart';
import '../../features/questline/buat_questline_screen.dart';
import '../../features/questline/detail_questline_screen.dart';
import '../../features/tugas/hari_ini_screen.dart';
import '../../features/tugas/pilih_fokus_screen.dart';
import '../device/device_preferences.dart';
import '../device/phone_design.dart';
import '../time/dates.dart';
import '../widgets/relic_sheet.dart';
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
      final location = state.matchedLocation;
      final onAccountPage = _accountPages.contains(location);
      // Halaman home hanya ada di web.
      final home = !phoneDesign && location == '/';
      final preferences = ref.read(devicePreferencesProvider);
      final introOn = ref.read(introEnabledProvider);
      // Perkenalan hanya untuk HP yang baru dipasang dan belum masuk. Saklar
      // uji menampilkannya lagi tanpa mengubah catatan apa pun.
      final preview =
          ref.read(awalSwitchProvider) == 'perkenalan' &&
          !ref.read(previewIntroDoneProvider);
      final needsIntro =
          preview || (introOn && !auth.isSignedIn && !introSeen(preferences));
      if (location == '/perkenalan') {
        return needsIntro ? null : (auth.isSignedIn ? '/hari-ini' : '/masuk');
      }
      // Izin Pengingat dibuka oleh perkenalan, sesudah halaman terakhirnya.
      if (location == '/pengingat' &&
          state.uri.queryParameters.containsKey('lanjut') &&
          ref.read(reminderServiceProvider) != null) {
        return null;
      }
      if (needsIntro) return '/perkenalan';
      if (!auth.isSignedIn) {
        if (onAccountPage || home) return null;
        return phoneDesign ? '/masuk' : '/';
      }
      // Yang sudah masuk tidak perlu diperkenalkan lagi sesudah keluar.
      if (introOn) markIntroSeen(preferences);
      if (ref.read(welcomePendingProvider)) {
        return location == '/selamat-datang' ? null : '/selamat-datang';
      }
      if (location == '/selamat-datang') return '/hari-ini';
      // Web tidak punya halamannya.
      if (location == '/pengingat' &&
          ref.read(reminderServiceProvider) == null) {
        return '/hari-ini';
      }
      return onAccountPage || location == '/' ? '/hari-ini' : null;
    },
    // Alamat yang tidak dikenal tidak berhenti di "Page Not Found".
    onException: (context, state, router) => router.go(
      auth.isSignedIn ? '/hari-ini' : (phoneDesign ? '/masuk' : '/'),
    ),
    routes: [
      GoRoute(
        path: '/',
        pageBuilder: (context, state) => motionPage(
          context,
          state,
          const HomeScreen(),
          entrance: PageEntrance.bottom,
        ),
      ),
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
        path: '/pengingat',
        pageBuilder: (context, state) => motionPage(
          context,
          state,
          ReminderIntroScreen(
            next: switch (state.uri.queryParameters['lanjut']) {
              'daftar' => '/daftar',
              'masuk' => '/masuk',
              _ => null,
            },
            preview: state.uri.queryParameters.containsKey('pratinjau'),
          ),
          entrance: PageEntrance.right,
        ),
      ),
      GoRoute(
        path: '/perkenalan',
        pageBuilder: (context, state) => motionPage(
          context,
          state,
          const IntroScreen(),
          entrance: PageEntrance.bottom,
        ),
      ),
      GoRoute(
        path: '/selamat-datang',
        pageBuilder: (context, state) => motionPage(
          context,
          state,
          const WelcomeScreen(),
          entrance: PageEntrance.bottom,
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
      GoRoute(
        path: '/rencana-hari',
        pageBuilder: (context, state) => motionPage(
          context,
          state,
          const RencanaHariScreen(),
          entrance: PageEntrance.right,
        ),
      ),
      GoRoute(
        path: '/buat-questline',
        pageBuilder: (context, state) => motionPage(
          context,
          state,
          const BuatQuestlineScreen(),
          entrance: PageEntrance.right,
        ),
      ),
      GoRoute(
        path: '/questline/:id',
        pageBuilder: (context, state) => motionPage(
          context,
          state,
          DetailQuestlineScreen(id: state.pathParameters['id']!),
          entrance: PageEntrance.right,
        ),
      ),
      GoRoute(
        path: '/habit/:id',
        pageBuilder: (context, state) => motionPage(
          context,
          state,
          HabitDetailScreen(id: state.pathParameters['id']!),
          entrance: PageEntrance.right,
        ),
      ),
      for (final (path, page) in const [
        ('/cari', CariScreen()),
        ('/kategori', KategoriScreen()),
        ('/akun', AkunScreen()),
        ('/tentang', TentangScreen()),
        ('/papan-quest', PapanQuestScreen()),
        ('/paket-persiapan', PaketPersiapanScreen()),
      ])
        GoRoute(
          path: path,
          pageBuilder: (context, state) =>
              motionPage(context, state, page, entrance: PageEntrance.right),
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
          DailyPlanOpener(child: AppShell(shell: shell)),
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
  // Panel di kanan milik halaman tempat ia dibuka, juga saat halamannya
  // berganti lewat tombol Kembali di browser.
  var path = router.routeInformationProvider.value.uri.path;
  void closePanel() {
    final next = router.routeInformationProvider.value.uri.path;
    if (next == path) return;
    path = next;
    closeSidePanel();
  }

  router.routeInformationProvider.addListener(closePanel);
  ref.onDispose(() {
    subscription.cancel();
    router.routeInformationProvider.removeListener(closePanel);
    router.dispose();
    authChanged.dispose();
  });
  return router;
});
