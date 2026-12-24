import 'package:flutter/material.dart';

import '../../l10n/app_localizations.dart';
import '../../theme/app_theme.dart';
import '../../theme/relic_colors.dart';
import '../relic_button.dart';
import '../relic_medallion.dart';
import '../relic_panel.dart';
import 'loading_gate.dart';
import 'loading_gems.dart';

/// Loading di area isi. Header, menu bawah, dan tombol tambah tetap tampil.
///
/// Menampilkan [sliver] kalau sudah [ready]. Sebelum itu tiga permata, atau
/// panel gagal dengan tombol Coba lagi.
class LoadingArea extends StatelessWidget {
  const LoadingArea({
    super.key,
    required this.ready,
    required this.onRetry,
    required this.sliver,
    this.failed = false,
    this.progress,
  });

  final bool ready;
  final bool failed;
  final Object? progress;
  final VoidCallback onRetry;

  /// Hanya dipanggil kalau sudah siap.
  final WidgetBuilder sliver;

  @override
  Widget build(BuildContext context) {
    final covered = LoadingCovered.of(context);
    final duration = MediaQuery.disableAnimationsOf(context)
        ? Duration.zero
        : const Duration(milliseconds: 200);

    return LoadingGate(
      ready: ready,
      failed: failed,
      progress: progress,
      builder: (context, phase, retry) => switch (phase) {
        LoadingPhase.ready => _FadeInSliver(
          duration: duration,
          sliver: sliver(context),
        ),
        LoadingPhase.failed => SliverToBoxAdapter(
          child: _Failure(
            onRetry: () {
              retry();
              onRetry();
            },
          ),
        ),
        _ => SliverToBoxAdapter(
          child: SizedBox(
            height: MediaQuery.sizeOf(context).height * 0.62,
            child: Center(
              child: AnimatedOpacity(
                opacity: phase == LoadingPhase.loading && !covered ? 1 : 0,
                duration: duration,
                child: phase == LoadingPhase.loading && !covered
                    ? const LoadingGems()
                    : null,
              ),
            ),
          ),
        ),
      },
    );
  }
}

class _FadeInSliver extends StatefulWidget {
  const _FadeInSliver({required this.duration, required this.sliver});

  final Duration duration;
  final Widget sliver;

  @override
  State<_FadeInSliver> createState() => _FadeInSliverState();
}

class _FadeInSliverState extends State<_FadeInSliver>
    with SingleTickerProviderStateMixin {
  late final _fade = AnimationController(vsync: this, duration: widget.duration)
    ..forward();

  @override
  void dispose() {
    _fade.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) =>
      SliverFadeTransition(opacity: _fade, sliver: widget.sliver);
}

class _Failure extends StatelessWidget {
  const _Failure({required this.onRetry});

  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final c = context.relic;
    return Padding(
      padding: EdgeInsets.only(top: MediaQuery.sizeOf(context).height * 0.12),
      child: Semantics(
        liveRegion: true,
        child: RelicPanel(
          padding: const EdgeInsets.fromLTRB(24, 22, 24, 26),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Center(
                child: RelicMedallion(icon: Icons.cloud_off_outlined, size: 68),
              ),
              const SizedBox(height: 16),
              Text(
                l10n.loadFailedTitle,
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontFamily: titleFont,
                  color: c.goldTitle,
                  fontSize: 20,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                l10n.loadFailedBody,
                textAlign: TextAlign.center,
                style: TextStyle(color: c.textSecondary, fontSize: 15),
              ),
              const SizedBox(height: 18),
              RelicButton(label: l10n.retry, onPressed: onRetry),
            ],
          ),
        ),
      ),
    );
  }
}
