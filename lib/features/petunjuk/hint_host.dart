import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/device/wide_layout.dart';
import '../../core/navigation/router.dart';
import '../../core/sync/sync_service.dart';
import '../akun/auth_repository.dart';
import '../awal/splash.dart';
import '../easter_egg/egg_state.dart';
import '../karakter/quest_card.dart';
import 'hint.dart';
import 'hint_anchor.dart';
import 'hint_overlay.dart';

/// Ada petunjuk yang tampil atau sedang menunggu layar tenang. Easter egg
/// menunggu selama ini.
final ValueNotifier<bool> hintPending = ValueNotifier(false);

/// Mengatur giliran petunjuk: menunggu bagian yang dijelaskan terlihat dan
/// layarnya tenang, lalu menampilkan satu petunjuk.
class HintHost extends ConsumerStatefulWidget {
  const HintHost({super.key, required this.child});

  final Widget child;

  /// Jeda memeriksa, dan berapa kali berturut-turut harus sama. Lebih lama
  /// daripada jeda popup Naik Level, supaya popup itu muncul lebih dulu.
  static const step = Duration(milliseconds: 300);
  static const patience = 4;

  @override
  ConsumerState<HintHost> createState() => _HintHostState();
}

class _HintHostState extends ConsumerState<HintHost> {
  Timer? _timer;
  ProviderSubscription<AsyncValue<Set<Hint>?>>? _seen;
  String? _owner;

  Hint? _next;
  Rect? _at;
  var _calm = 0;
  var _showing = false;
  HintAnchorState? _scrolled;

  /// Geser untuk hapus menunggu Hari Ini dibuka lagi.
  var _swipeLater = false;

  @override
  void initState() {
    super.initState();
    HintAnchor.changes.addListener(_watch);
  }

  @override
  void dispose() {
    HintAnchor.changes.removeListener(_watch);
    _timer?.cancel();
    _seen?.close();
    super.dispose();
  }

  /// Pemeriksaannya hanya berjalan selama ada bagian yang bisa dijelaskan.
  void _watch() {
    if (!mounted) return;
    if (HintAnchor.all.isEmpty) {
      _timer?.cancel();
      _timer = null;
      _wait(null, null);
      return;
    }
    _timer ??= Timer.periodic(HintHost.step, (_) => _poll());
  }

  String get _location =>
      ref.read(routerProvider).routerDelegate.currentConfiguration.uri.path;

  /// Halaman tempat petunjuk itu boleh muncul. Kosong berarti di mana saja
  /// bagiannya terlihat.
  static String? _home(Hint hint) => switch (hint) {
    Hint.dailyQuest || Hint.swipeDelete => '/hari-ini',
    Hint.questline || Hint.dragDrop => '/weekly',
    Hint.habit => '/habit',
    Hint.questClass || Hint.missed => null,
  };

  /// Daftar yang sudah dilihat, atau kosong selama belum bisa dipercaya.
  Set<Hint>? _seenNow() {
    final auth = ref.read(authRepositoryProvider);
    if (!auth.isSignedIn) return null;
    if (_owner != auth.userId) {
      _seen?.close();
      _owner = auth.userId;
      _swipeLater = false;
      _seen = ref.listenManual(seenHintsProvider, (_, _) {});
    }
    if (!(ref.read(syncStateProvider).value?.loaded ?? false)) return null;
    return switch (_seen?.read()) {
      AsyncData(:final value) => value,
      _ => null,
    };
  }

  bool get _busy {
    final life = WidgetsBinding.instance.lifecycleState;
    return splashShowing.value ||
        (life != null && life != AppLifecycleState.resumed) ||
        ref.read(eggSceneProvider) != null ||
        questCardsShown > 0 ||
        MediaQuery.viewInsetsOf(context).bottom > 0;
  }

  void _wait(Hint? hint, Rect? at) {
    final same =
        hint == _next &&
        at != null &&
        _at != null &&
        (at.topLeft - _at!.topLeft).distance < 1;
    _calm = same ? _calm + 1 : 0;
    _next = hint;
    _at = at;
    hintPending.value = _showing || hint != null;
  }

  void _poll() {
    if (!mounted || _showing) return;
    if (_location != '/hari-ini') _swipeLater = false;
    final seen = _seenNow();
    if (seen == null || _busy) return _wait(null, null);

    for (final hint in Hint.values) {
      if (seen.contains(hint)) continue;
      final home = _home(hint);
      if (home != null && home != _location) continue;
      if (hint == Hint.swipeDelete &&
          (wideLayout(context) ||
              _swipeLater ||
              !seen.contains(Hint.dailyQuest))) {
        continue;
      }
      final waiting = [
        for (final anchor in HintAnchor.all)
          if (anchor.widget.hint == hint &&
              anchor.widget.enabled &&
              anchor.rect != null &&
              anchor.onTop)
            anchor,
      ]..sort((a, b) => a.rect!.top.compareTo(b.rect!.top));
      if (waiting.isEmpty) continue;

      final screen = MediaQuery.sizeOf(context);
      // Yang bisa digulir harus jauh dari tepi, supaya tidak tertutup header
      // atau menu bawah.
      bool clear(HintAnchorState anchor) {
        final rect = anchor.rect!;
        final edge = Scrollable.maybeOf(anchor.context) == null ? 0.0 : 80.0;
        return rect.center.dx >= 0 &&
            rect.center.dx <= screen.width &&
            rect.top >= edge &&
            rect.bottom <= screen.height - edge;
      }

      var anchor = waiting.where(clear).firstOrNull;
      if (anchor == null) {
        final first = waiting.first;
        if (_scrolled != first && Scrollable.maybeOf(first.context) != null) {
          _scrolled = first;
          unawaited(
            Scrollable.ensureVisible(
              first.context,
              alignment: 0.3,
              duration: MediaQuery.disableAnimationsOf(context)
                  ? Duration.zero
                  : const Duration(milliseconds: 250),
            ),
          );
          return _wait(hint, null);
        }
        // Sudah digulir sejauh mungkin: cukup sebagian yang terlihat.
        final rect = first.rect!;
        if (!rect.overlaps(Offset.zero & screen)) continue;
        anchor = first;
      }

      _wait(hint, anchor.rect);
      if (_calm >= HintHost.patience) unawaited(_show(hint, anchor));
      return;
    }
    _wait(null, null);
  }

  Future<void> _show(Hint hint, HintAnchorState anchor) async {
    final navigator = ref
        .read(routerProvider)
        .routerDelegate
        .navigatorKey
        .currentContext;
    if (navigator == null) return;
    final repository = ref.read(hintRepositoryProvider.future);
    _showing = true;
    hintPending.value = true;
    final closed = await showHint(navigator, hint, anchor);
    if (closed) {
      if (hint == Hint.dailyQuest && mounted && _location == '/hari-ini') {
        _swipeLater = true;
      }
      await markHint(repository, hint);
      // Menunggu daftarnya terbaca lagi.
      await Future<void>.delayed(HintHost.step);
    }
    if (!mounted) return;
    _showing = false;
    _scrolled = null;
    _wait(null, null);
  }

  @override
  Widget build(BuildContext context) => widget.child;
}
