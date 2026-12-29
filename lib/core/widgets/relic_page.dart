import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../features/easter_egg/egg_anchor.dart';
import '../../features/easter_egg/egg_layers.dart';
import '../device/phone_design.dart';
import '../device/wide_layout.dart';
import '../l10n/app_localizations.dart';
import '../navigation/page_transitions.dart';
import '../navigation/side_menu.dart';
import '../sync/sync_service.dart';
import 'pull_to_sync.dart';
import 'relic_background.dart';
import 'relic_header.dart';
import 'relic_sheet.dart';
import 'sync_status_line.dart';
import 'wide_header.dart';

/// Bagian [RelicPage] yang berbeda di tampilan komputer.
class WidePage {
  const WidePage({
    this.maxWidth = RelicPage.maxWidth,
    this.beside,
    this.actions = const [],
    this.aside,
  });

  final double maxWidth;

  /// Di sebelah judul, misalnya pilihan `Minggu | Questline`.
  final Widget? beside;

  /// Tombol di kanan header.
  final List<Widget> actions;

  /// Kolom tetap di kanan, digulir sendiri.
  final Widget? aside;
}

/// Kerangka layar utama: latar, header, tarik untuk menyinkronkan, dan tanda
/// offline. Dipakai keempat tab.
class RelicPage extends ConsumerStatefulWidget {
  const RelicPage({
    super.key,
    required this.title,
    required this.slivers,
    this.subtitle,
    this.leading,
    this.trailing,
    this.footer,
    this.floating,
    this.showStatus = true,
    this.headerBox,
    this.tab,
    this.wide = const WidePage(),
    this.eggs = false,
    this.note,
  });

  final String title;
  final String? subtitle;
  final Widget? leading;
  final Widget? trailing;
  final List<Widget> slivers;

  /// Menggantikan judul di header, misalnya kotak pencarian.
  final Widget? headerBox;

  /// Tab yang menyala di menu samping. Diisi untuk halaman yang tetap
  /// menampilkan menu itu di tampilan komputer.
  final int? tab;

  /// Susunan di tampilan komputer.
  final WidePage wide;

  /// Halaman tab: easter egg bisa muncul di sini.
  final bool eggs;

  /// Baris tambahan di bawah judul header HP, misalnya gelar.
  final Widget? note;

  /// Tetap di bawah layar, misalnya tombol simpan.
  final Widget? footer;

  /// Mengambang di bawah, tepat di atas tombol tambah. Isinya mendapat ruang
  /// kosong tambahan supaya yang terakhir tidak tertutup.
  final Widget? floating;

  /// Baris statusnya muncul saat offline. Dimatikan kalau isi halamannya
  /// sudah menjelaskannya.
  final bool showStatus;

  /// Lebar isi dibatasi supaya tetap nyaman dibaca di web.
  static const maxWidth = 640.0;

  /// Halaman tempat [context] berada punya kolom tetap di kanan.
  static bool hasAside(BuildContext context) =>
      context.findAncestorWidgetOfExactType<RelicPage>()?.wide.aside != null;

  @override
  ConsumerState<RelicPage> createState() => _RelicPageState();
}

class _RelicPageState extends ConsumerState<RelicPage> {
  final _scroll = ScrollController();
  var _refreshing = false;

  /// Menyambung ulang memutus sambungan sebentar. Itu bukan offline, jadi
  /// baris statusnya jangan ikut muncul di bawah penanda di header.
  var _reconnecting = false;

  @override
  void dispose() {
    _scroll.dispose();
    super.dispose();
  }

  double get _shrink {
    // Di HP, headernya mengecil mengikuti 90 dp pertama saat digulir.
    if (!phoneDesign || !_scroll.hasClients) return 0;
    return headerShrink(_scroll.offset);
  }

  Future<void> _refresh() async {
    if (_refreshing) return;
    setState(() {
      _refreshing = true;
      _reconnecting = ref.read(syncStateProvider).value?.online ?? false;
    });
    var ok = false;
    try {
      final sync = await ref.read(syncServiceProvider.future);
      ok = await sync.refresh();
    } on Object {
      ok = false; // Database gagal dibuka: pesannya sama, data tidak berubah.
    } finally {
      if (mounted) {
        setState(() {
          _refreshing = false;
          _reconnecting = false;
        });
      }
    }
    if (ok || !mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(content: Text(AppLocalizations.of(context).refreshOffline)),
      );
  }

  int? get _eggTab => widget.eggs ? widget.tab : null;

  /// Ruang di bawah isi untuk [RelicPage.floating].
  double _floatingSpace(BuildContext context) => widget.floating == null
      ? 0
      : 20 + MediaQuery.textScalerOf(context).scale(48);

  /// [bottom] adalah jaraknya dari tepi bawah.
  Widget _floating(BuildContext context, {required double bottom}) =>
      Positioned(
        left: 20,
        right: 20,
        bottom: bottom,
        child: Center(
          heightFactor: 1,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 448),
            child: AnimatedSwitcher(
              duration: MediaQuery.disableAnimationsOf(context)
                  ? Duration.zero
                  : const Duration(milliseconds: 250),
              switchInCurve: Curves.easeInOut,
              switchOutCurve: Curves.easeInOut,
              child: switch (widget.floating) {
                final floating? when widget.eggs => EggAnchor(
                  EggSpot.floating,
                  child: floating,
                ),
                final floating => floating,
              },
            ),
          ),
        ),
      );

  @override
  Widget build(BuildContext context) {
    // Hanya nilai yang sudah pasti milik sesi ini, bukan sisa sesi sebelumnya.
    final sync = switch (ref.watch(syncStateProvider)) {
      AsyncData(:final value) => value,
      _ => null,
    };
    final offline = sync?.offline ?? false;
    if (widget.tab case final tab? when wideLayout(context)) {
      return _wide(context, tab);
    }
    final side = (MediaQuery.sizeOf(context).width - RelicPage.maxWidth) / 2;

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light,
      child: Scaffold(
        bottomNavigationBar: widget.footer,
        body: Stack(
          children: [
            const Positioned.fill(child: RelicBackground()),
            if (_eggTab case final tab?)
              Positioned.fill(child: BalloonLayer(tab)),
            BalloonCatcher(
              _eggTab,
              child: PullToSync(
                onSync: _refresh,
                offline: offline,
                headerBuilder: (pull, syncing) => ListenableBuilder(
                  listenable: _scroll,
                  builder: (_, _) => RelicHeader(
                    title: widget.title,
                    subtitle: widget.subtitle,
                    leading: widget.leading,
                    trailing: widget.trailing,
                    pull: pull,
                    syncing: syncing,
                    shrink: _shrink,
                    middle: widget.headerBox,
                    eggTab: _eggTab,
                    note: widget.note,
                  ),
                ),
                bodyBuilder: (physics) => MovingPart(
                  child: CustomScrollView(
                    controller: _scroll,
                    physics: physics,
                    slivers: [
                      SliverPadding(
                        padding: EdgeInsets.fromLTRB(
                          side > 16 ? side : 16,
                          RelicHeader.heightOf(context) +
                              (widget.note == null
                                  ? 0
                                  : RelicHeader.noteExtent) +
                              8,
                          side > 16 ? side : 16,
                          // Supaya isi terakhir tidak tertutup tombol tambah.
                          48 + _floatingSpace(context),
                        ),
                        sliver: SliverMainAxisGroup(
                          slivers: [
                            // Di web statusnya selalu tampil, karena di sebelahnya
                            // ada tombol muat ulang pengganti gerakan tarik.
                            if (kIsWeb ||
                                (offline &&
                                    !_reconnecting &&
                                    widget.showStatus))
                              SliverToBoxAdapter(
                                child: SyncStatusLine(
                                  state: sync,
                                  refreshing: _refreshing,
                                  onRefresh: kIsWeb ? _refresh : null,
                                  hideSaved: true,
                                ),
                              ),
                            const SliverPadding(
                              padding: EdgeInsets.only(top: 8),
                            ),
                            ...widget.slivers,
                            if (widget.eggs)
                              const SliverToBoxAdapter(
                                child: EggAnchor(
                                  EggSpot.end,
                                  child: SizedBox(width: double.infinity),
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
            _floating(context, bottom: 38),
          ],
        ),
      ),
    );
  }

  Widget _wide(BuildContext context, int tab) {
    final small = ref.watch(sideMenuSmallProvider);
    final menu = sideMenuWidth(small: small);
    final top = RelicHeader.heightOf(context);
    final wide = widget.wide;
    final time = MediaQuery.disableAnimationsOf(context)
        ? Duration.zero
        : const Duration(milliseconds: 250);

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light,
      child: Scaffold(
        body: Stack(
          children: [
            const Positioned.fill(child: RelicBackground()),
            if (_eggTab case final tab?)
              Positioned.fill(child: BalloonLayer(tab)),
            // Isinya menyempit selama ada panel di kanan.
            Positioned.fill(
              child: ValueListenableBuilder(
                valueListenable: sidePanelOpen,
                builder: (_, panel, child) => AnimatedPadding(
                  duration: time,
                  curve: Curves.easeInOut,
                  padding: EdgeInsets.only(
                    left: menu,
                    right: panel || wide.aside != null ? sidePanelWidth : 0,
                  ),
                  child: child,
                ),
                child: BalloonCatcher(
                  _eggTab,
                  child: Stack(
                    children: [
                      Positioned.fill(
                        child: MovingPart(
                          child: LayoutBuilder(
                            builder: (_, box) {
                              final side = math.max(
                                26.0,
                                (box.maxWidth - wide.maxWidth) / 2,
                              );
                              return CustomScrollView(
                                controller: _scroll,
                                slivers: [
                                  SliverPadding(
                                    padding: EdgeInsets.fromLTRB(
                                      side,
                                      top + 14,
                                      side,
                                      36 + _floatingSpace(context),
                                    ),
                                    sliver: SliverMainAxisGroup(
                                      slivers: widget.slivers,
                                    ),
                                  ),
                                ],
                              );
                            },
                          ),
                        ),
                      ),
                      _floating(context, bottom: 8),
                    ],
                  ),
                ),
              ),
            ),
            if (wide.aside case final aside?)
              Positioned(
                top: top - 6,
                right: 0,
                bottom: 0,
                width: sidePanelWidth,
                child: MovingPart(
                  child: _Aside(
                    child: SingleChildScrollView(
                      padding: const EdgeInsets.fromLTRB(6, 14, 26, 24),
                      child: aside,
                    ),
                  ),
                ),
              ),
            Positioned(
              top: top - 24,
              left: 0,
              bottom: 0,
              width: menu + 13,
              child: SideMenu(
                tab: tab,
                refreshing: _refreshing,
                onRefresh: _refresh,
              ),
            ),
            Positioned(
              top: 0,
              left: 0,
              right: 0,
              child: WideHeader(
                title: widget.title,
                subtitle: widget.subtitle,
                leading: widget.leading,
                beside: widget.headerBox ?? wide.beside,
                actions: wide.actions,
                menuWidth: menu,
                smallLogo: small,
                eggTab: _eggTab,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Kolom kanan yang memudar selama ada panel yang menutupinya. Saat panelnya
/// ditutup, kolomnya baru muncul lagi setelah panelnya hampir hilang.
class _Aside extends StatelessWidget {
  const _Aside({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) => ValueListenableBuilder(
    valueListenable: sidePanelOpen,
    builder: (_, covered, child) => IgnorePointer(
      ignoring: covered,
      child: ExcludeSemantics(
        excluding: covered,
        child: AnimatedOpacity(
          opacity: covered ? 0 : 1,
          duration: MediaQuery.disableAnimationsOf(context)
              ? Duration.zero
              : const Duration(milliseconds: 250),
          curve: covered
              ? const Interval(0, 0.5, curve: Curves.easeInOut)
              : const Interval(0.5, 1, curve: Curves.easeInOut),
          child: child,
        ),
      ),
    ),
    child: child,
  );
}
