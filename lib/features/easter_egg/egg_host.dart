import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/device/wide_layout.dart';
import '../../core/navigation/router.dart';
import '../../core/sync/sync_service.dart';
import '../../core/theme/relic_colors.dart';
import '../../core/widgets/relic_sheet.dart';
import '../akun/auth_repository.dart';
import '../awal/splash.dart';
import '../minggu/viewed_week.dart';
import '../petunjuk/hint_host.dart';
import 'egg_anchor.dart';
import 'egg_card.dart';
import 'egg_painters.dart';
import 'egg_rules.dart';
import 'egg_scene.dart';
import 'egg_state.dart';

const _tabs = {'/hari-ini': 0, '/weekly': 1, '/habit': 2, '/karakter': 3};

/// Mengatur giliran easter egg: menunggu sampai pengguna ada di salah satu tab,
/// memunculkannya, dan membuatnya pergi kalau halamannya berubah.
///
/// Tidak ada yang berjalan kalau undiannya tidak mengenai apa pun.
class EggHost extends ConsumerStatefulWidget {
  const EggHost({super.key, required this.child});

  final Widget child;

  /// Jeda memeriksa giliran, dan berapa kali berturut-turut harus siap.
  static const step = Duration(milliseconds: 400);
  static const patience = 3;

  @override
  ConsumerState<EggHost> createState() => _EggHostState();
}

class _EggHostState extends ConsumerState<EggHost>
    with SingleTickerProviderStateMixin {
  Timer? _waiting;
  EggRoll? _roll;
  int? _readyOn;
  var _ready = 0;

  Ticker? _ticker;
  var _last = Duration.zero;
  EggScene? _scene;
  String? _owner;

  var _still = false;

  @override
  void initState() {
    super.initState();
    _roll = ref.read(eggRollProvider);
    if (_roll case final roll? when roll.balloon || roll.silhouette) {
      _waiting = Timer.periodic(EggHost.step, (_) => _poll());
    }
  }

  @override
  void dispose() {
    _waiting?.cancel();
    _ticker?.dispose();
    _scene?.dispose();
    super.dispose();
  }

  /// Tab yang sedang dilihat dan bebas dari lembar, popup, dan halaman lain.
  int? _tab() {
    final auth = ref.read(authRepositoryProvider);
    if (_still || !auth.isSignedIn) return null;
    final life = WidgetsBinding.instance.lifecycleState;
    if (life != null && life != AppLifecycleState.resumed) return null;
    if (sidePanelOpen.value) return null;
    final router = ref.read(routerProvider);
    final matches = router.routerDelegate.currentConfiguration;
    if (matches.isEmpty) return null;
    Route<Object?>? top;
    router.routerDelegate.navigatorKey.currentState?.popUntil((route) {
      top = route;
      return true; // Hanya melihat, tidak menutup apa pun.
    });
    if (top == null || top is PopupRoute || splashShowing.value) return null;
    // Petunjuk didahulukan.
    if (hintPending.value) return null;
    if (!(ref.read(syncStateProvider).value?.loaded ?? false)) return null;
    return _tabs[matches.last.matchedLocation];
  }

  void _poll() {
    if (_scene != null) return;
    final tab = _tab();
    if (tab == null || tab != _readyOn) {
      _readyOn = tab;
      _ready = 0;
      return;
    }
    if (++_ready < EggHost.patience) return;

    final roll = _roll!;
    var hasTitle = false;
    if (roll.balloon) {
      // Selama gelarnya belum terbaca, balon menunggu.
      final title = ref.read(mapFriendProvider).value;
      if (title == null) return;
      hasTitle = title;
    }
    final egg = pickEgg(roll, hasTitle: hasTitle);
    if (egg == null) return _finish();
    final scene = egg == Egg.balloon ? _balloon(tab) : _silhouette(tab);
    if (scene == null) return; // Belum ada tempatnya.

    _waiting?.cancel();
    _waiting = null;
    _scene = scene;
    _owner = ref.read(authRepositoryProvider).userId;
    _last = Duration.zero;
    _ticker ??= createTicker(_tick);
    _ticker!.start();
    ref.read(eggSceneProvider.notifier).show(scene);
    setState(() {});
  }

  /// Undian ini sudah terpakai.
  void _finish() {
    _waiting?.cancel();
    _waiting = null;
    _ticker?.stop();
    final scene = _scene;
    _scene = null;
    if (scene == null) return;
    ref.read(eggSceneProvider.notifier).show(null);
    // Dibuang setelah gambarnya lepas dari layar.
    WidgetsBinding.instance.addPostFrameCallback((_) => scene.dispose());
    if (mounted) setState(() {});
  }

  EggScene? _balloon(int tab) {
    final size = MediaQuery.sizeOf(context);
    final top = MediaQuery.paddingOf(context).top;
    final isWide = wideLayout(context);
    final headerBottom = top + 90;
    // Header yang sedang mengecil karena digulir: tunggu.
    if (!isWide &&
        EggAnchor.rectsOf(EggSpot.header)
            .any((header) => header.height < headerBottom - 2)) {
      return null;
    }
    final route = switch (tab) {
      1 when ref.read(weeklyTabProvider) == WeeklyTab.questline =>
        BalloonRoute.questline,
      1 => BalloonRoute.weekly,
      2 => BalloonRoute.habit,
      _ => BalloonRoute.today,
    };
    final scale = isWide ? 0.74 : 0.5;
    final points = route.fit(isWide: isWide, width: size.width, top: top);
    Offset? restAbove(double bottom) => restingPoint(
      desired: points.last,
      scale: scale,
      screen: size.width,
      top: top,
      bottom: bottom,
      obstacles: EggAnchor.rectsOf(EggSpot.obstacle),
    );
    // Header yang penuh, misalnya huruf besar: sedikit di bawahnya.
    final rest = restAbove(headerBottom) ?? restAbove(headerBottom + 40);
    if (rest == null) return null;
    points.last = rest;
    return EggScene(egg: Egg.balloon, tab: tab, scale: scale, points: points);
  }

  /// Tepi atas tempat siluet bersembunyi, kalau bisa muncul sekarang.
  Offset? _hidingPlace() {
    final size = MediaQuery.sizeOf(context);
    if (wideLayout(context)) {
      // Menu samping diperkecil: kartunya tidak ada.
      final card = EggAnchor.rectsOf(EggSpot.account).firstOrNull;
      return card == null ? null : Offset(148, card.top);
    }
    final menu = EggAnchor.rectsOf(EggSpot.menuTop).firstOrNull;
    final end = EggAnchor.rectsOf(EggSpot.end).firstOrNull;
    if (menu == null || end == null) return null;
    final base = Offset(size.width * 308 / 390, menu.top);
    final zone = Rect.fromLTRB(
      base.dx - 34,
      menu.top - 56,
      base.dx + 34,
      menu.top,
    );
    if (end.bottom > zone.top) return null;
    if (EggAnchor.rectsOf(EggSpot.floating).any(zone.overlaps)) return null;
    return base;
  }

  EggScene? _silhouette(int tab) {
    final place = _hidingPlace();
    if (place == null) return null;
    return EggScene(
      egg: Egg.silhouette,
      tab: tab,
      scale: wideLayout(context) ? 0.62 : 0.52,
    )..base = place;
  }

  void _tick(Duration elapsed) {
    final scene = _scene;
    if (scene == null) return;
    final delta = (elapsed - _last).inMicroseconds / 1e6;
    _last = elapsed;
    scene.time += delta;

    final auth = ref.read(authRepositoryProvider);
    if (auth.userId != _owner || _still) return _finish();
    if (scene.tappedAt case final tapped?) {
      scene.update();
      if (scene.time - tapped >= 0.18) unawaited(_open());
      return;
    }
    var stay = _tab() == scene.tab;
    if (scene.egg == Egg.silhouette) {
      final place = stay ? _hidingPlace() : null;
      if (place == null) {
        stay = false;
      } else {
        scene.base = place;
      }
    } else if (!wideLayout(context)) {
      final header = EggAnchor.rectsOf(EggSpot.header).firstOrNull;
      if (header != null) scene.lowest = header.bottom - 30;
    }
    if (!stay || scene.fade < 1) {
      scene.fade = math.max(0, scene.fade - delta / 0.25);
    }
    if (scene.fade == 0 || scene.done) return _finish();
    scene.update();
  }

  /// Balon diketuk: simpan gelarnya, lalu buka kartunya.
  Future<void> _open() async {
    final repository = ref.read(titleRepositoryProvider.future);
    final navigator = ref
        .read(routerProvider)
        .routerDelegate
        .navigatorKey
        .currentContext;
    _finish();
    if (navigator != null && navigator.mounted) {
      unawaited(showEggCard(navigator));
    }
    await (await repository).earn(DateTime.now());
  }

  @override
  Widget build(BuildContext context) {
    _still = MediaQuery.disableAnimationsOf(context);
    // Supaya gelarnya sudah terbaca saat gilirannya tiba.
    if (_waiting != null && (_roll?.balloon ?? false)) {
      ref.watch(mapFriendProvider);
    }
    final scene = _scene;
    final silhouette = scene?.egg == Egg.silhouette ? scene : null;
    return Stack(
      textDirection: Directionality.of(context),
      children: [
        widget.child,
        if (silhouette != null) ...[
          Positioned.fill(
            child: IgnorePointer(
              child: CustomPaint(
                painter: _SilhouettePainter(silhouette, context.relic),
              ),
            ),
          ),
          ListenableBuilder(
            listenable: silhouette,
            builder: (_, _) => Positioned(
              left: silhouette.base.dx - 34,
              top: silhouette.base.dy - 56,
              width: 68,
              height: 58,
              child: ExcludeSemantics(
                child: GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTap: silhouette.hide,
                ),
              ),
            ),
          ),
        ],
      ],
    );
  }
}

class _SilhouettePainter extends CustomPainter {
  _SilhouettePainter(this.scene, this.colors) : super(repaint: scene);

  final EggScene scene;
  final RelicColors colors;

  @override
  void paint(Canvas canvas, Size size) => paintSilhouette(
    canvas,
    colors,
    base: scene.base,
    scale: scene.scale,
    time: scene.time,
    opacity: scene.fade,
  );

  @override
  bool shouldRepaint(_SilhouettePainter old) =>
      old.scene != scene || old.colors != colors;
}

/// Tempat berhenti balon yang paling dekat dengan [desired], tanpa menutupi
/// judul, tombol, atau baris status. Kosong kalau tidak ada tempatnya.
Offset? restingPoint({
  required Offset desired,
  required double scale,
  required double screen,
  required double top,
  required double bottom,
  required List<Rect> obstacles,
}) {
  final size = math.max(48.0, 48 * scale);
  Rect area(Offset at) => Rect.fromCenter(
    center: at + Offset(0, 11 * scale),
    width: size,
    height: size,
  );
  bool free(Offset at) {
    final r = area(at);
    return r.left >= 0 &&
        r.right <= screen &&
        r.top >= top &&
        r.bottom <= bottom &&
        !obstacles.any(r.overlaps);
  }

  Offset? best;
  var nearest = double.infinity;
  for (var dy = -48.0; dy <= bottom - desired.dy; dy += 4) {
    for (var dx = -320.0; dx <= 320; dx += 4) {
      // Geser samping lebih disukai daripada turun.
      final distance = dx.abs() + dy.abs() * 1.5;
      if (distance >= nearest) continue;
      final at = desired + Offset(dx, dy);
      if (free(at)) {
        best = at;
        nearest = distance;
      }
    }
  }
  return best;
}
