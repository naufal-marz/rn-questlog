import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../features/habit/habit_screen.dart';
import '../../features/karakter/karakter_screen.dart';
import '../../features/minggu/minggu_screen.dart';
import '../../features/tugas/hari_ini_screen.dart';
import 'app_shell.dart';

final routerProvider = Provider<GoRouter>((ref) {
  StatefulShellBranch branch(String path, GoRouterWidgetBuilder builder) =>
      StatefulShellBranch(
        routes: [GoRoute(path: path, builder: builder)],
      );

  final router = GoRouter(
    initialLocation: '/hari-ini',
    routes: [
      StatefulShellRoute.indexedStack(
        builder: (context, state, shell) => AppShell(shell: shell),
        branches: [
          branch('/hari-ini', (_, _) => const HariIniScreen()),
          branch('/weekly', (_, _) => const MingguScreen()),
          branch('/habit', (_, _) => const HabitScreen()),
          branch('/karakter', (_, _) => const KarakterScreen()),
        ],
      ),
    ],
  );
  ref.onDispose(router.dispose);
  return router;
});
