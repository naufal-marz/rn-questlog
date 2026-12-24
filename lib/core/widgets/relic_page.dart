import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../l10n/app_localizations.dart';
import '../navigation/page_transitions.dart';
import '../sync/sync_service.dart';
import 'pull_to_sync.dart';
import 'relic_background.dart';
import 'relic_header.dart';
import 'sync_status_line.dart';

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
    this.shrinks = false,
  });

  final String title;
  final String? subtitle;
  final Widget? leading;
  final Widget? trailing;
  final List<Widget> slivers;

  /// Tetap di bawah layar, misalnya tombol simpan.
  final Widget? footer;

  /// Headernya mengecil mengikuti 90 dp pertama saat isinya digulir.
  final bool shrinks;

  /// Lebar isi dibatasi supaya tetap nyaman dibaca di web.
  static const maxWidth = 640.0;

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
    if (!widget.shrinks || !_scroll.hasClients) return 0;
    return Curves.easeInOut.transform((_scroll.offset / 90).clamp(0.0, 1.0));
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

  @override
  Widget build(BuildContext context) {
    // Hanya nilai yang sudah pasti milik sesi ini, bukan sisa sesi sebelumnya.
    final sync = switch (ref.watch(syncStateProvider)) {
      AsyncData(:final value) => value,
      _ => null,
    };
    final offline = sync?.offline ?? false;
    final side = (MediaQuery.sizeOf(context).width - RelicPage.maxWidth) / 2;

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light,
      child: Scaffold(
        bottomNavigationBar: widget.footer,
        body: Stack(
          children: [
            const Positioned.fill(child: RelicBackground()),
            PullToSync(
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
                        RelicHeader.heightOf(context) + 8,
                        side > 16 ? side : 16,
                        48, // supaya isi terakhir tidak tertutup tombol tambah
                      ),
                      sliver: SliverMainAxisGroup(
                        slivers: [
                          // Di web statusnya selalu tampil, karena di sebelahnya
                          // ada tombol muat ulang pengganti gerakan tarik.
                          if (kIsWeb || (offline && !_reconnecting))
                            SliverToBoxAdapter(
                              child: SyncStatusLine(
                                state: sync,
                                refreshing: _refreshing,
                                onRefresh: kIsWeb ? _refresh : null,
                              ),
                            ),
                          const SliverPadding(padding: EdgeInsets.only(top: 8)),
                          ...widget.slivers,
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
