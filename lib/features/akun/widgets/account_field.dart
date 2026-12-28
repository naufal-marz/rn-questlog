import 'package:flutter/material.dart';

import '../../../core/device/phone_design.dart';
import '../../../core/device/wide_layout.dart';
import '../../../core/l10n/app_localizations.dart';
import '../../../core/theme/relic_colors.dart';
import '../../../core/widgets/relic_shapes.dart';
import 'account_page.dart';

/// Kolom isian dengan judul di atas dan popup pesan di bawahnya.
class AccountField extends StatefulWidget {
  const AccountField({
    super.key,
    required this.label,
    required this.icon,
    required this.controller,
    this.hint,
    this.error,
    this.isPassword = false,
    this.keyboardType,
    this.autofillHints,
    this.textInputAction = TextInputAction.next,
    this.onLeave,
    this.onSubmitted,
  });

  final String label;
  final IconData icon;
  final TextEditingController controller;
  final String? hint;
  final String? error;
  final bool isPassword;
  final TextInputType? keyboardType;
  final Iterable<String>? autofillHints;
  final TextInputAction textInputAction;

  /// Dipanggil saat pengguna pindah ke kolom lain.
  final VoidCallback? onLeave;
  final VoidCallback? onSubmitted;

  @override
  State<AccountField> createState() => _AccountFieldState();
}

class _AccountFieldState extends State<AccountField> {
  late bool _hidden = widget.isPassword;
  bool _focused = false;

  @override
  Widget build(BuildContext context) {
    final c = context.relic;
    final l10n = AppLocalizations.of(context);
    final error = widget.error;
    final wide = wideLayout(context);
    final height = wide ? 48.0 : 46.0;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: accountInset),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          ExcludeSemantics(
            child: Padding(
              padding: const EdgeInsets.only(left: 4),
              child: Text(
                widget.label,
                style: TextStyle(
                  color: c.text,
                  fontSize: wide ? 14.5 : 14,
                  height: 1.25,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
          ),
          const SizedBox(height: 6),
          Focus(
            canRequestFocus: false,
            skipTraversal: true,
            onFocusChange: (focused) {
              setState(() => _focused = focused);
              if (!focused) widget.onLeave?.call();
            },
            child: CustomPaint(
              painter: CutBoxPainter(
                fill: c.panel,
                line: error != null
                    ? c.danger
                    : _focused
                    ? c.accent
                    : c.chipBorder,
                width: _focused || error != null ? 1.8 : 1.3,
                glow: !_focused && error == null
                    ? null
                    : error != null
                    ? c.dangerSoft
                    : c.glow,
              ),
              child: ConstrainedBox(
                constraints: BoxConstraints(minHeight: height),
                child: Semantics(
                  label: widget.label,
                  child: ListenableBuilder(
                    listenable: widget.controller,
                    builder: (context, _) {
                      // Titik password lebih besar, sebesar di mockup. Huruf
                      // yang lebih besar membuat titiknya naik, jadi isinya
                      // diturunkan sedikit supaya tetap di tengah.
                      final dots = _hidden && widget.controller.text.isNotEmpty;
                      final padding = (height - 20) / 2;
                      final down = !dots
                          ? 0.0
                          : phoneDesign
                          ? 6.0
                          : 3.0;
                      return TextField(
                        controller: widget.controller,
                        obscureText: _hidden,
                        autocorrect: false,
                        enableSuggestions: !widget.isPassword,
                        keyboardType: widget.keyboardType,
                        autofillHints: widget.autofillHints,
                        textInputAction: widget.textInputAction,
                        onSubmitted: (_) => widget.onSubmitted?.call(),
                        cursorColor: error == null ? c.accent : c.danger,
                        style: TextStyle(
                          color: c.text,
                          fontSize: dots ? 28 : 16,
                          height: 1.25,
                          letterSpacing: dots ? 1 : null,
                          fontWeight: FontWeight.w500,
                        ),
                        strutStyle: const StrutStyle(
                          fontSize: 16,
                          height: 1.25,
                          forceStrutHeight: true,
                        ),
                        decoration: InputDecoration(
                          isDense: true,
                          filled: false,
                          visualDensity: VisualDensity.standard,
                          border: InputBorder.none,
                          enabledBorder: InputBorder.none,
                          focusedBorder: InputBorder.none,
                          contentPadding: EdgeInsets.only(
                            top: padding + down,
                            bottom: padding - down,
                          ),
                          hintText: widget.hint,
                          // Petunjuk yang panjang turun ke baris kedua.
                          hintMaxLines: 2,
                          hintStyle: TextStyle(
                            color: c.textSecondary,
                            fontSize: 15.5,
                            height: 1.25,
                            letterSpacing: 0,
                            fontWeight: FontWeight.w400,
                          ),
                          prefixIconConstraints: BoxConstraints(
                            minWidth: 47,
                            minHeight: height,
                          ),
                          prefixIcon: Align(
                            widthFactor: 1,
                            heightFactor: 1,
                            alignment: Alignment.centerLeft,
                            child: Padding(
                              padding: const EdgeInsets.only(
                                left: 15.5,
                                right: 12.5,
                              ),
                              child: Icon(
                                widget.icon,
                                size: 19,
                                color: c.goldTitle,
                              ),
                            ),
                          ),
                          suffixIconConstraints: BoxConstraints(
                            minWidth: widget.isPassword ? 48 : 12,
                            minHeight: height,
                          ),
                          suffixIcon: widget.isPassword
                              ? IconButton(
                                  tooltip: _hidden
                                      ? l10n.showPassword
                                      : l10n.hidePassword,
                                  color: c.textSecondary,
                                  iconSize: 20,
                                  visualDensity: VisualDensity.standard,
                                  icon: Icon(
                                    _hidden
                                        ? Icons.visibility_outlined
                                        : Icons.visibility_off_outlined,
                                  ),
                                  onPressed: () =>
                                      setState(() => _hidden = !_hidden),
                                )
                              : const SizedBox(width: 12),
                        ),
                      );
                    },
                  ),
                ),
              ),
            ),
          ),
          if (error != null) _ErrorBubble(error),
        ],
      ),
    );
  }
}

/// Kotak bersudut potong di belakang isian dan keterangan. Garisnya sama tebal
/// di semua perangkat. [glow] adalah sinar di sekelilingnya.
class CutBoxPainter extends CustomPainter {
  const CutBoxPainter({
    required this.fill,
    this.line,
    this.width = 1,
    this.glow,
  });

  final Color fill;
  final Color? line;
  final double width;
  final Color? glow;

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;
    final path = cutCorners(11).getOuterPath(rect);
    // Sinarnya di luar kotak, jadi tidak menggeser apa pun.
    if (glow case final glow?) {
      canvas.drawPath(
        cutCorners(12.5).getOuterPath(rect.inflate(3)),
        Paint()..color = glow,
      );
    }
    canvas.drawPath(path, Paint()..color = fill);
    if (line case final line?) {
      canvas.drawPath(
        path,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = width
          ..color = line,
      );
    }
  }

  @override
  bool shouldRepaint(CutBoxPainter old) =>
      old.fill != fill ||
      old.line != line ||
      old.width != width ||
      old.glow != glow;
}

/// Popup merah dengan panah kecil yang menunjuk ke kolomnya.
class _ErrorBubble extends StatelessWidget {
  const _ErrorBubble(this.message);

  final String message;

  @override
  Widget build(BuildContext context) {
    final c = context.relic;
    return Semantics(
      liveRegion: true,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Align(
            alignment: Alignment.centerLeft,
            child: Padding(
              padding: const EdgeInsets.only(left: 43),
              child: CustomPaint(
                size: const Size(20, 9),
                painter: _ArrowPainter(c.danger),
              ),
            ),
          ),
          DecoratedBox(
            decoration: ShapeDecoration(color: c.danger, shape: cutCorners(10)),
            child: ConstrainedBox(
              constraints: const BoxConstraints(minHeight: 40),
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 8,
                ),
                child: Row(
                  children: [
                    Icon(Icons.info_outline, size: 18, color: c.panel),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        message,
                        style: TextStyle(
                          color: c.panel,
                          fontSize: 15,
                          height: 1.25,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _ArrowPainter extends CustomPainter {
  const _ArrowPainter(this.color);

  final Color color;

  @override
  void paint(Canvas canvas, Size size) => canvas.drawPath(
    Path()
      ..moveTo(0, size.height)
      ..lineTo(size.width / 2, 0)
      ..lineTo(size.width, size.height)
      ..close(),
    Paint()..color = color,
  );

  @override
  bool shouldRepaint(_ArrowPainter old) => old.color != color;
}
