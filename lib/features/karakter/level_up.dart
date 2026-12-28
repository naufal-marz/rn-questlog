import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/device/device_preferences.dart';
import '../../core/device/wide_layout.dart';
import '../../core/l10n/app_localizations.dart';
import '../../core/navigation/router.dart';
import '../../core/sync/sync_service.dart';
import '../../core/theme/app_theme.dart';
import '../../core/theme/relic_colors.dart';
import '../../core/time/dates.dart';
import '../../core/widgets/relic_button.dart';
import '../../core/widgets/relic_panel.dart';
import '../../core/widgets/relic_shapes.dart';
import '../../game/daily_quest.dart';
import '../../game/level.dart';
import '../kategori/category.dart';
import '../kategori/class_badge.dart';
import 'class_picker.dart';
import 'level_emblem.dart';
import 'quest_card.dart';
import 'xp_motion.dart';
import 'xp_repository.dart';

/// Menampilkan popup Naik Level di layar mana pun, sekali untuk tiap level di
/// perangkat ini. Dipasang di atas semua halaman, karena halaman yang tertutup
/// halaman lain tidak mendapat kabar perubahan.
class LevelUpWatcher extends ConsumerStatefulWidget {
  const LevelUpWatcher({super.key, required this.child});

  final Widget child;

  @override
  ConsumerState<LevelUpWatcher> createState() => _LevelUpWatcherState();
}

class _LevelUpWatcherState extends ConsumerState<LevelUpWatcher> {
  /// Memberi waktu untuk animasi coret tugasnya, dan untuk data yang sedang
  /// diunduh supaya terbaca lengkap.
  static const _wait = Duration(milliseconds: 900);

  Timer? _timer;
  var _showing = false;

  /// Daily Quest baru saja terpenuhi, dan kartunya belum ditampilkan.
  var _quest = false;

  @override
  void initState() {
    super.initState();
    ref
      ..listenManual(gameStateProvider, (_, _) => _schedule())
      ..listenManual(questEarnedProvider, (_, _) {
        _quest = true;
        _schedule();
      })
      // Mencatat posisi garis XP sejak aplikasinya dibuka.
      ..listenManual(shownXpProvider, (_, _) {})
      ..listenManual(syncStateProvider, (old, next) {
        final loaded = next.value?.loaded ?? false;
        if (loaded && !(old?.value?.loaded ?? false)) _schedule();
      });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  void _schedule() {
    _timer?.cancel();
    if (!mounted) return;
    if (ref.read(gameStateProvider) == null) return;
    _timer = Timer(_wait, _check);
  }

  Future<void> _check() async {
    if (!mounted) return;
    final game = ref.read(gameStateProvider);
    final loaded = switch (ref.read(syncStateProvider)) {
      AsyncData(:final value) => value.loaded,
      _ => false,
    };
    final user = ref.read(sessionProvider)?.userId;
    if (game == null || user == null || !loaded) return;
    unawaited(_repairQuests());

    final preferences = ref.read(devicePreferencesProvider);
    final key = 'level_seen_$user';
    final level = game.level.level;
    final seen = int.tryParse(preferences.read(key).firstOrNull ?? '');
    final navigator = ref
        .read(routerProvider)
        .routerDelegate
        .navigatorKey
        .currentState;

    // Pertama kali di perangkat ini: cukup dicatat, tanpa ucapan untuk level
    // yang sudah lama dicapai.
    if (seen == null) preferences.write(key, ['$level']);
    final up = seen != null && level > seen && !_showing;

    if (_quest) {
      _quest = false;
      // Sekali sehari, walau centangnya dibatalkan lalu diulang. Kalau
      // sekaligus naik level, cukup popupnya.
      final cardKey = 'quest_card_$user';
      final day = toIsoDate(today());
      if (preferences.read(cardKey).firstOrNull != day && navigator != null) {
        preferences.write(cardKey, [day]);
        if (!up) showQuestCard(navigator.overlay!, streak: game.streak);
      }
    }

    if (!up || navigator == null) return;
    preferences.write(key, ['$level']);
    _showing = true;
    final choose = await showLevelUp(navigator.context, from: seen, game: game);
    if (choose && navigator.mounted) {
      await showClassPicker(navigator.context);
    }
    _showing = false;
    // Bisa saja naik lagi selama popupnya terbuka.
    if (mounted) _schedule();
  }

  Future<void> _repairQuests() async {
    final events = switch (ref.read(xpEventsProvider)) {
      AsyncData(:final value) => value,
      _ => null,
    };
    if (events == null) return;
    final missing = missingQuests(events);
    if (missing.isEmpty) return;
    await (await ref.read(xpRepositoryProvider.future)).addQuests(missing);
  }

  @override
  Widget build(BuildContext context) => widget.child;
}

/// Layar 23 Naik Level. Hasilnya `true` kalau pengguna ingin memilih class.
Future<bool> showLevelUp(
  BuildContext context, {
  required int from,
  required GameState game,
}) async =>
    await showDialog<bool>(
      context: context,
      builder: (_) => _LevelUpDialog(from: from, game: game),
    ) ??
    false;

class _LevelUpDialog extends StatelessWidget {
  const _LevelUpDialog({required this.from, required this.game});

  final int from;
  final GameState game;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final c = context.relic;
    final wide = wideLayout(context);
    final scale = wide ? 1.2 : 1.0;
    final LevelProgress(:level, :fraction) = game.level;
    final name = game.profile.name;
    final unlocked =
        from < classLevel &&
        game.classUnlocked &&
        game.profile.questClass == null;

    return Dialog(
      backgroundColor: Colors.transparent,
      elevation: 0,
      shape: const RoundedRectangleBorder(),
      insetPadding: const EdgeInsets.all(10),
      child: ConstrainedBox(
        constraints: BoxConstraints(maxWidth: wide ? 560 : 420),
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(6),
          child: RelicPanel(
            padding: const EdgeInsets.fromLTRB(22, 10, 22, 22),
            child: Column(
              children: [
                SizedBox(
                  height: 248 * scale,
                  width: double.infinity,
                  child: CustomPaint(
                    painter: _RaysPainter(c, scale),
                    child: Center(
                      child: _PopIn(
                        child: LevelEmblem(
                          level: level,
                          // Garisnya tetap terlihat tepat setelah naik level.
                          fraction: math.max(fraction, 0.02),
                          questClass: game.profile.questClass,
                          size: 185 * scale,
                        ),
                      ),
                    ),
                  ),
                ),
                FittedBox(
                  fit: BoxFit.scaleDown,
                  child: _Plate(from: '${l10n.levelWord} $from', to: '$level'),
                ),
                const SizedBox(height: 26),
                Semantics(
                  header: true,
                  child: CustomPaint(
                    foregroundPainter: _SwooshPainter(c),
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(28, 0, 28, 10),
                      child: FittedBox(
                        fit: BoxFit.scaleDown,
                        child: Text(
                          l10n.levelUpTitle,
                          style: TextStyle(
                            fontFamily: titleFont,
                            color: c.goldTitle,
                            fontSize: 34 * scale,
                            height: 1.15,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 14),
                Text(
                  name.isEmpty ? l10n.levelUpBodyPlain : l10n.levelUpBody(name),
                  textAlign: TextAlign.center,
                  style: TextStyle(color: c.text, fontSize: 16, height: 1.35),
                ),
                const SizedBox(height: 22),
                ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 400),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      if (unlocked) ...[
                        const _Unlocked(),
                        const SizedBox(height: 14),
                      ],
                      RelicButton(
                        label: unlocked ? l10n.chooseClass : l10n.next,
                        onPressed: () => Navigator.pop(context, unlocked),
                      ),
                      if (unlocked)
                        TextButton(
                          onPressed: () => Navigator.pop(context, false),
                          style: TextButton.styleFrom(
                            foregroundColor: c.textSecondary,
                            minimumSize: const Size(48, 48),
                          ),
                          child: Text(
                            l10n.notYet,
                            style: const TextStyle(
                              fontSize: 15,
                              decoration: TextDecoration.underline,
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Hal baru yang terbuka di level ini.
class _Unlocked extends StatelessWidget {
  const _Unlocked();

  @override
  Widget build(BuildContext context) {
    final c = context.relic;
    return DecoratedBox(
      decoration: ShapeDecoration(
        color: c.glow,
        shape: cutCorners(12, color: c.accentSoft, width: 1.3),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 13),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const ClassSymbol(QuestClass.warrior),
            const SizedBox(width: 12),
            Flexible(
              child: Text(
                AppLocalizations.of(context).classUnlocked,
                style: TextStyle(
                  color: c.text,
                  fontSize: 15.5,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Muncul sambil sedikit membesar.
class _PopIn extends StatelessWidget {
  const _PopIn({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) => MediaQuery.disableAnimationsOf(context)
      ? child
      : TweenAnimationBuilder<double>(
          tween: Tween(begin: 0.7, end: 1),
          duration: const Duration(milliseconds: 500),
          curve: Curves.easeOutBack,
          builder: (_, t, child) => Transform.scale(scale: t, child: child),
          child: child,
        );
}

/// "Level 4 → 5" di papan berwarna.
class _Plate extends StatelessWidget {
  const _Plate({required this.from, required this.to});

  final String from;
  final String to;

  @override
  Widget build(BuildContext context) {
    final c = context.relic;
    final style = TextStyle(
      color: c.onButton,
      fontSize: 15,
      fontWeight: FontWeight.w700,
    );
    return DecoratedBox(
      decoration: ShapeDecoration(color: c.glow, shape: cutCorners(12)),
      child: Padding(
        padding: const EdgeInsets.all(3),
        child: DecoratedBox(
          decoration: ShapeDecoration(
            color: c.button,
            shape: cutCorners(10, color: c.gold, width: 1.6),
          ),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 6),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(from, style: style),
                const SizedBox(width: 10),
                Icon(Icons.arrow_forward, size: 20, color: c.onButton),
                const SizedBox(width: 10),
                Text(to, style: style),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Sinar dan bintang di sekeliling bingkai level.
class _RaysPainter extends CustomPainter {
  _RaysPainter(this.colors, this.scale);

  final RelicColors colors;
  final double scale;

  @override
  void paint(Canvas canvas, Size size) {
    final c = colors;
    final center = size.center(Offset.zero);
    for (var i = 0; i < 16; i++) {
      final gold = i.isOdd;
      final way = Offset.fromDirection(i * math.pi / 8);
      canvas.drawLine(
        center + way * 104 * scale,
        center + way * (gold ? 122 : 114) * scale,
        Paint()
          ..strokeCap = StrokeCap.round
          ..strokeWidth = 1.8
          ..color = gold ? c.gold : c.accentSoft,
      );
    }
    for (final (x, y, r) in const [
      (-137.0, -72.0, 9.0),
      (139.0, -80.0, 11.0),
      (-149.0, 42.0, 6.0),
      (151.0, 52.0, 7.0),
      (125.0, 92.0, 5.0),
      (-123.0, 98.0, 5.0),
    ]) {
      _star(canvas, center + Offset(x, y) * scale, r, c.gold);
    }
  }

  @override
  bool shouldRepaint(_RaysPainter old) =>
      old.colors != colors || old.scale != scale;
}

/// Goresan tipis di bawah judul, dengan satu bintang di ujungnya.
class _SwooshPainter extends CustomPainter {
  _SwooshPainter(this.colors);

  final RelicColors colors;

  @override
  void paint(Canvas canvas, Size size) {
    final Size(width: w, height: h) = size;
    canvas.drawPath(
      Path()
        ..moveTo(0, h)
        ..quadraticBezierTo(w * 0.5, h - 4, w - 8, h - 11)
        ..quadraticBezierTo(w * 0.5, h - 0.5, 0, h)
        ..close(),
      Paint()..color = colors.gold,
    );
    _star(canvas, Offset(w - 1, h - 13), 7, colors.gold);
  }

  @override
  bool shouldRepaint(_SwooshPainter old) => old.colors != colors;
}

/// Bintang berujung empat.
void _star(Canvas canvas, Offset center, double radius, Color color) =>
    canvas.drawPath(
      Path()..addPolygon([
        for (var i = 0; i < 8; i++)
          center +
              Offset.fromDirection(
                i * math.pi / 4,
                i.isEven ? radius : radius * 0.283,
              ),
      ], true),
      Paint()..color = color,
    );
