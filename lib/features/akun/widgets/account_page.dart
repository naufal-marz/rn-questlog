import 'package:flutter/material.dart';

import '../../../core/device/wide_layout.dart';
import '../../../core/l10n/app_localizations.dart';
import '../../../core/navigation/page_transitions.dart';
import '../../../core/theme/relic_colors.dart';
import '../../../core/widgets/loading/loading_dots.dart';
import '../../../core/widgets/relic_background.dart';
import '../../../core/widgets/relic_button.dart';
import '../../../core/widgets/relic_header.dart';
import '../../../core/widgets/relic_panel.dart';
import '../auth_repository.dart';
import 'account_field.dart';

/// Jarak kiri-kanan kolom dan kotak terhadap tombol. Sinar tombol berada di
/// dalam ukurannya, jadi yang lain digeser masuk sebanyak itu supaya sejajar.
const accountInset = 3.0;

/// Kerangka layar Masuk dan Daftar.
///
/// Di komputer: panel cat air di kiri yang diam, dan panel isian di kanan yang
/// bisa digulir. Di HP dan jendela sempit: semuanya satu kolom yang digulir.
class AccountPage extends StatefulWidget {
  const AccountPage({
    super.key,
    required this.side,
    required this.header,
    required this.children,
    required this.panelHeight,
    this.card,
    this.panelWidth = 480,
  });

  /// Lebar panel di komputer.
  final double panelWidth;

  /// Isi panel kiri di komputer. Diberi lebar panel yang terlihat.
  final Widget Function(double width) side;

  /// Kepala layar di HP, di atas kolomnya.
  final Widget header;

  /// Kartu karakter di HP. Lebih lebar daripada kolom isian.
  final Widget? card;

  /// Judul, kolom, dan tombol.
  final List<Widget> children;

  /// Tinggi panel di komputer menurut mockup. Bertambah kalau isinya lebih.
  final double panelHeight;

  @override
  State<AccountPage> createState() => _AccountPageState();
}

class _AccountPageState extends State<AccountPage> {
  /// Isian dan posisi kursornya tetap saat jendela melebar atau menyempit.
  final _form = GlobalKey();

  Widget _fields() => FocusTraversalGroup(
    child: AutofillGroup(
      key: _form,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: widget.children,
      ),
    ),
  );

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        fit: StackFit.expand,
        children: [
          const RelicBackground(),
          wideLayout(context) ? _wide(context) : _narrow(context),
        ],
      ),
    );
  }

  Widget _wide(BuildContext context) {
    // 560 dari 1280 seperti di mockup.
    final width = (MediaQuery.sizeOf(context).width * 0.4375).clamp(
      440.0,
      760.0,
    );
    return Stack(
      children: [
        Positioned(
          left: 0,
          top: 0,
          bottom: 0,
          width: width * 600 / 560,
          child: FocusTraversalGroup(
            child: _SidePanel(width: width, child: widget.side(width)),
          ),
        ),
        Positioned(
          left: width + 8,
          right: 0,
          top: 0,
          bottom: 0,
          child: MovingPart(
            child: LayoutBuilder(
              builder: (context, box) => SingleChildScrollView(
                child: ConstrainedBox(
                  constraints: BoxConstraints(minHeight: box.maxHeight),
                  child: Center(
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: ConstrainedBox(
                        constraints: BoxConstraints(
                          maxWidth: widget.panelWidth,
                        ),
                        child: RelicPanel(
                          padding: const EdgeInsets.symmetric(horizontal: 37),
                          child: ConstrainedBox(
                            constraints: BoxConstraints(
                              minHeight: widget.panelHeight,
                            ),
                            child: _fields(),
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
      ],
    );
  }

  Widget _narrow(BuildContext context) {
    Widget column(double side, Widget child) => Center(
      child: ConstrainedBox(
        // Kolomnya paling lebar 400, di tablet atau jendela sedang.
        constraints: BoxConstraints(maxWidth: 400 + 2 * (side + accountInset)),
        child: Padding(
          padding: EdgeInsets.symmetric(horizontal: side),
          child: SizedBox(width: double.infinity, child: child),
        ),
      ),
    );

    final scroll = SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          widget.header,
          SafeArea(
            top: false,
            child: MovingPart(
              child: Column(
                children: [
                  if (widget.card case final card?)
                    // Kartunya sedikit menimpa tepi cat air.
                    Transform.translate(
                      offset: const Offset(0, -6),
                      child: column(16, card),
                    ),
                  column(21, _fields()),
                  const SizedBox(height: 24),
                ],
              ),
            ),
          ),
        ],
      ),
    );

    final status = MediaQuery.paddingOf(context).top;
    return Stack(
      fit: StackFit.expand,
      children: [
        scroll,
        // Cat air tetap di belakang jam dan baterai, supaya isi yang digulir
        // tidak menimpanya.
        if (status > 0)
          Positioned(
            left: 0,
            right: 0,
            top: 0,
            height: status,
            child: ClipRect(
              child: OverflowBox(
                alignment: Alignment.topCenter,
                minHeight: RelicHeader.heightOf(context),
                maxHeight: RelicHeader.heightOf(context),
                child: const RelicWash(),
              ),
            ),
          ),
      ],
    );
  }
}

/// Cat air di sisi kiri, dengan isinya di tengah.
class _SidePanel extends StatelessWidget {
  const _SidePanel({required this.width, required this.child});

  final double width;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final c = context.relic;

    // Gambarnya menutupi bidang tanpa ditarik, tepi kanannya selalu utuh.
    Widget wash(String theme) => Image.asset(
      'assets/images/akun-samping-$theme.webp',
      fit: BoxFit.cover,
      alignment: Alignment.centerRight,
      gaplessPlayback: true,
      excludeFromSemantics: true,
    );

    return Stack(
      fit: StackFit.expand,
      children: [
        if (c.darkness < 1) wash('terang'),
        if (c.darkness > 0) Opacity(opacity: c.darkness, child: wash('gelap')),
        Positioned(
          left: 0,
          top: 0,
          bottom: 0,
          width: width + 4,
          child: Center(
            child: FittedBox(fit: BoxFit.scaleDown, child: child),
          ),
        ),
      ],
    );
  }
}

enum NoteKind {
  /// Keterangan biasa, latar biru pucat.
  info,

  /// Peringatan bergaris emas.
  warning,

  /// Gagal, bergaris merah.
  error,
}

/// Kotak bersudut potong berisi keterangan, dengan ikon di kiri.
class NoteBox extends StatelessWidget {
  const NoteBox({
    super.key,
    required this.text,
    this.kind = NoteKind.info,
    this.icon = Icons.info_outline,
    this.action,
  });

  final String text;
  final NoteKind kind;
  final IconData icon;
  final Widget? action;

  @override
  Widget build(BuildContext context) {
    final c = context.relic;
    final (fill, line, mark) = switch (kind) {
      NoteKind.info => (c.glow, null, c.accent),
      NoteKind.warning => (c.panel, c.gold, c.goldTitle),
      NoteKind.error => (c.panel, c.danger, c.danger),
    };
    return Semantics(
      container: true,
      liveRegion: kind == NoteKind.error,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: accountInset),
        child: CustomPaint(
          painter: CutBoxPainter(fill: fill, line: line, width: 1.4),
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 58),
            child: Padding(
              // Di komputer barisnya patah di tempat yang sama dengan mockup.
              padding: EdgeInsets.fromLTRB(
                17,
                10,
                wideLayout(context) ? 34 : 14,
                10,
              ),
              child: Row(
                children: [
                  Icon(icon, size: 20, color: mark),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          text,
                          style: TextStyle(
                            color: c.text,
                            fontSize: wideLayout(context) ? 14.5 : 14,
                            height: 1.28,
                            fontWeight: kind == NoteKind.info
                                ? FontWeight.w400
                                : FontWeight.w500,
                          ),
                        ),
                        ?action,
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Pesan gagal yang tidak terkait satu kolom, misalnya tidak ada internet.
class FailureBox extends StatelessWidget {
  const FailureBox({super.key, required this.failure, required this.onRetry});

  final AuthFailure failure;
  final VoidCallback? onRetry;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final offline = failure == AuthFailure.noConnection;
    return NoteBox(
      kind: NoteKind.error,
      icon: offline ? Icons.wifi_off : Icons.error_outline,
      text: switch (failure) {
        AuthFailure.noConnection => l10n.errorNoConnection,
        AuthFailure.tooManyAttempts => l10n.errorTooManyAttempts,
        _ => l10n.errorUnknown,
      },
      action: offline
          ? TextButton(
              style: TextButton.styleFrom(
                padding: EdgeInsets.zero,
                minimumSize: const Size(48, 48),
              ),
              onPressed: onRetry,
              child: Text(l10n.retry),
            )
          : null,
    );
  }
}

/// Tombol utama yang bertuliskan "Sedang memuat" selama menunggu server.
class SubmitButton extends StatelessWidget {
  const SubmitButton({
    super.key,
    required this.label,
    required this.busy,
    required this.onPressed,
  });

  final String label;
  final bool busy;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) => RelicButton(
    label: label,
    onPressed: onPressed,
    minHeight: wideLayout(context) ? 50 : 48,
    busyChild: busy ? const LoadingDots() : null,
  );
}

/// Baris "Belum punya akun? Daftar".
class SwitchPageLink extends StatelessWidget {
  const SwitchPageLink({
    super.key,
    required this.question,
    required this.label,
    required this.onPressed,
  });

  final String question;
  final String label;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final c = context.relic;
    return Wrap(
      alignment: WrapAlignment.center,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        Text(question, style: TextStyle(color: c.textSecondary, fontSize: 15)),
        TextButton(
          style: TextButton.styleFrom(
            foregroundColor: c.accent,
            padding: const EdgeInsets.symmetric(horizontal: 4),
            minimumSize: const Size(48, 48),
            visualDensity: VisualDensity.standard,
          ),
          onPressed: onPressed,
          child: Text(
            label,
            style: TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.w700,
              decoration: TextDecoration.underline,
              decorationColor: c.accent,
            ),
          ),
        ),
      ],
    );
  }
}
