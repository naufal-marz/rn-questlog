import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/sync/sync_service.dart';
import '../../game/level.dart';
import 'level_emblem.dart';
import 'xp_repository.dart';

/// Posisi garis XP: level ditambah kemajuannya, misalnya 4,25 untuk level 4
/// yang terisi seperempat. Dengan satu angka ini, garisnya penuh dulu saat naik
/// level, lalu mulai lagi dari nol.
double xpPosition(LevelProgress level) => level.level + level.fraction;

/// Posisi garis XP yang terakhir dilihat di layar.
class ShownXp {
  double? position;
}

/// Mulai dari posisi saat aplikasinya dibuka. Jadi kalau XP bertambah sebelum
/// Karakter dibuka, gerakannya tetap terlihat di sana.
final shownXpProvider = Provider<ShownXp>((ref) {
  ref.watch(sessionProvider.select((session) => session?.userId));
  final shown = ShownXp();
  var loaded = false;
  void note() {
    final game = ref.read(gameStateProvider);
    if (game == null) return;
    // Selama riwayatnya masih diunduh, kenaikannya bukan XP baru.
    if (!loaded || shown.position == null) {
      shown.position = xpPosition(game.level);
    }
  }

  ref
    ..listen(gameStateProvider, (_, _) => note())
    ..listen(syncStateProvider, (_, sync) {
      note();
      loaded = sync.value?.loaded ?? false;
    }, fireImmediately: true);
  return shown;
});

/// [LevelEmblem] yang garis XP dan angka levelnya bergerak saat XP berubah.
class LiveLevelEmblem extends ConsumerWidget {
  const LiveLevelEmblem(this.game, {super.key, required this.size});

  final GameState game;
  final double size;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final shown = ref.watch(shownXpProvider);
    return XpMotion(
      level: game.level,
      from: shown.position,
      onEnd: () => shown.position = xpPosition(game.level),
      builder: (level, fraction) => LevelEmblem(
        level: level,
        fraction: fraction,
        questClass: game.profile.questClass,
        size: size,
      ),
    );
  }
}

/// Angka XP yang bergerak bersama garisnya, termasuk saat masuk level baru.
class LiveXp extends ConsumerWidget {
  const LiveXp(this.game, {super.key, required this.builder});

  final GameState game;

  /// Level yang sedang digambar, XP yang terkumpul di level itu, dan yang
  /// dibutuhkannya.
  final Widget Function(int level, int current, int needed) builder;

  @override
  Widget build(BuildContext context, WidgetRef ref) => XpMotion(
    level: game.level,
    from: ref.watch(shownXpProvider).position,
    builder: (level, fraction) {
      final needed = xpToNext(level);
      return builder(level, (fraction * needed).round(), needed);
    },
  );
}

/// Menggerakkan garis XP dengan halus ke posisi barunya.
class XpMotion extends StatelessWidget {
  const XpMotion({
    super.key,
    required this.level,
    required this.builder,
    this.from,
    this.onEnd,
  });

  final LevelProgress level;

  /// Posisi awal saat pertama kali tampil. Kosong berarti langsung di tempat.
  final double? from;
  final VoidCallback? onEnd;

  /// Menerima level dan kemajuan yang sedang digambar.
  final Widget Function(int level, double fraction) builder;

  @override
  Widget build(BuildContext context) => TweenAnimationBuilder<double>(
    tween: Tween(begin: from, end: xpPosition(level)),
    duration: MediaQuery.disableAnimationsOf(context)
        ? Duration.zero
        : const Duration(milliseconds: 800),
    curve: Curves.easeInOut,
    onEnd: onEnd,
    builder: (_, position, _) =>
        builder(position.floor(), position - position.floor()),
  );
}
