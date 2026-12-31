import 'dart:async';

import 'package:flutter/material.dart';

import '../../core/device/wide_layout.dart';
import '../../core/l10n/app_localizations.dart';
import '../../core/theme/app_theme.dart';
import '../../core/theme/relic_colors.dart';
import '../../core/widgets/relic_shapes.dart';
import '../../game/xp.dart';

/// Berapa kartu bonus yang sedang di layar. Petunjuk menunggu sampai hilang.
var questCardsShown = 0;

/// Kartu bonus Daily Quest di bagian bawah layar. Muncul, diam 3 detik, lalu
/// hilang sendiri. Ketukan menembusnya, dan tidak ada yang bergeser.
void showQuestCard(OverlayState overlay, {required int streak}) {
  late final OverlayEntry entry;
  entry = OverlayEntry(
    builder: (_) => _QuestCard(streak: streak, onGone: () => entry.remove()),
  );
  overlay.insert(entry);
}

class _QuestCard extends StatefulWidget {
  const _QuestCard({required this.streak, required this.onGone});

  final int streak;
  final VoidCallback onGone;

  @override
  State<_QuestCard> createState() => _QuestCardState();
}

class _QuestCardState extends State<_QuestCard>
    with SingleTickerProviderStateMixin {
  static const _stay = Duration(seconds: 3);

  late final _shown = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 250),
  );
  Timer? _timer;
  var _started = false;

  @override
  void initState() {
    super.initState();
    questCardsShown++;
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_started) return;
    _started = true;
    if (MediaQuery.disableAnimationsOf(context)) {
      _shown.value = 1;
      _timer = Timer(_stay, widget.onGone);
    } else {
      _shown.forward();
      _timer = Timer(_stay + _shown.duration!, () async {
        await _shown.reverse();
        if (mounted) widget.onGone();
      });
    }
  }

  @override
  void dispose() {
    questCardsShown--;
    _timer?.cancel();
    _shown.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final c = context.relic;
    final wide = wideLayout(context);
    final curved = CurvedAnimation(parent: _shown, curve: Curves.easeOut);

    return Positioned(
      left: 24,
      right: 24,
      // Di HP tepat di atas tombol tambah.
      bottom: wide ? 24 : MediaQuery.paddingOf(context).bottom + 112,
      child: IgnorePointer(
        child: Center(
          heightFactor: 1,
          child: ConstrainedBox(
            constraints: BoxConstraints(maxWidth: wide ? 400 : 342),
            child: FadeTransition(
              opacity: curved,
              child: AnimatedBuilder(
                animation: curved,
                builder: (_, child) => Transform.translate(
                  offset: Offset(0, 18 * (1 - curved.value)),
                  child: child,
                ),
                child: Semantics(
                  container: true,
                  liveRegion: true,
                  child: Material(
                    type: MaterialType.transparency,
                    child: CustomPaint(
                      painter: _CardPainter(c),
                      child: MediaQuery.withClampedTextScaling(
                        maxScaleFactor: 1.5,
                        child: ConstrainedBox(
                          constraints: const BoxConstraints(minHeight: 60),
                          child: Padding(
                            padding: const EdgeInsets.fromLTRB(12, 9, 20, 9),
                            child: Row(
                              children: [
                                CustomPaint(
                                  painter: _FlamePainter(c),
                                  child: SizedBox.square(
                                    dimension: 42,
                                    child: Icon(
                                      Icons.local_fire_department_outlined,
                                      size: 20,
                                      color: c.danger,
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 10),
                                Expanded(
                                  child: Column(
                                    mainAxisSize: MainAxisSize.min,
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        l10n.questCardTitle,
                                        style: TextStyle(
                                          color: c.text,
                                          fontSize: 16.5,
                                          fontWeight: FontWeight.w700,
                                        ),
                                      ),
                                      Text(
                                        l10n.questCardStreak(widget.streak),
                                        style: TextStyle(
                                          color: c.textSecondary,
                                          fontSize: 13.5,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                const SizedBox(width: 10),
                                Text(
                                  '+$dailyQuestXp XP',
                                  style: TextStyle(
                                    fontFamily: titleFont,
                                    color: c.goldTitle,
                                    fontSize: 21,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _CardPainter extends CustomPainter {
  _CardPainter(this.colors);

  final RelicColors colors;

  @override
  void paint(Canvas canvas, Size size) {
    final c = colors;
    final path = cutCorners(12).getOuterPath(Offset.zero & size);
    final glow = cutCorners(14).getOuterPath((Offset.zero & size).inflate(2.5));
    Paint stroke(Color color, double width) => Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = width
      ..color = color;
    canvas
      ..drawPath(glow, stroke(c.glow, 4))
      ..drawPath(path, Paint()..color = c.panel)
      ..drawPath(path, stroke(c.gold, 1.6));
  }

  @override
  bool shouldRepaint(_CardPainter old) => old.colors != colors;
}

class _FlamePainter extends CustomPainter {
  _FlamePainter(this.colors);

  final RelicColors colors;

  @override
  void paint(Canvas canvas, Size size) {
    final c = colors;
    final center = size.center(Offset.zero);
    Paint stroke(Color color, double width) => Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = width
      ..color = color;
    canvas
      ..drawPath(octagon(center, 19.5), stroke(c.dangerSoft, 4))
      ..drawPath(octagon(center, 17.5), Paint()..color = c.panel)
      ..drawPath(octagon(center, 17.5), stroke(c.gold, 1.4));
  }

  @override
  bool shouldRepaint(_FlamePainter old) => old.colors != colors;
}
