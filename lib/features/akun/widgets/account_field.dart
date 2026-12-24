import 'package:flutter/material.dart';

import '../../../core/l10n/app_localizations.dart';
import '../../../core/theme/relic_colors.dart';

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

  @override
  Widget build(BuildContext context) {
    final c = context.relic;
    final l10n = AppLocalizations.of(context);
    final error = widget.error;

    OutlineInputBorder border(Color color, double width) => OutlineInputBorder(
      borderRadius: BorderRadius.circular(8),
      borderSide: BorderSide(color: color, width: width),
    );

    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          ExcludeSemantics(
            child: Text(
              widget.label,
              style: TextStyle(color: c.text, fontWeight: FontWeight.w500),
            ),
          ),
          const SizedBox(height: 6),
          Focus(
            canRequestFocus: false,
            skipTraversal: true,
            onFocusChange: (focused) {
              if (!focused) widget.onLeave?.call();
            },
            child: Semantics(
              label: widget.label,
              child: TextField(
                controller: widget.controller,
                obscureText: _hidden,
                autocorrect: false,
                enableSuggestions: !widget.isPassword,
                keyboardType: widget.keyboardType,
                autofillHints: widget.autofillHints,
                textInputAction: widget.textInputAction,
                onSubmitted: (_) => widget.onSubmitted?.call(),
                decoration: InputDecoration(
                  filled: true,
                  fillColor: c.panel,
                  hintText: widget.hint,
                  hintStyle: TextStyle(color: c.textSecondary),
                  prefixIcon: Icon(widget.icon, color: c.textSecondary),
                  suffixIcon: widget.isPassword
                      ? IconButton(
                          tooltip: _hidden
                              ? l10n.showPassword
                              : l10n.hidePassword,
                          color: c.textSecondary,
                          icon: Icon(
                            _hidden
                                ? Icons.visibility_outlined
                                : Icons.visibility_off_outlined,
                          ),
                          onPressed: () => setState(() => _hidden = !_hidden),
                        )
                      : null,
                  enabledBorder: border(error == null ? c.gold : c.danger, 1),
                  focusedBorder: border(error == null ? c.accent : c.danger, 2),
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

/// Popup gelap dengan panah kecil yang menunjuk ke kolomnya.
class _ErrorBubble extends StatelessWidget {
  const _ErrorBubble(this.message);

  final String message;

  @override
  Widget build(BuildContext context) {
    final c = context.relic;
    return Semantics(
      liveRegion: true,
      child: Padding(
        padding: const EdgeInsets.only(top: 4),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Align(
              alignment: Alignment.centerLeft,
              child: Padding(
                padding: const EdgeInsets.only(left: 40),
                child: CustomPaint(
                  size: const Size(12, 6),
                  painter: _ArrowPainter(c.text),
                ),
              ),
            ),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              decoration: BoxDecoration(
                color: c.text,
                borderRadius: BorderRadius.circular(8),
              ),
              child: Row(
                children: [
                  Icon(Icons.info_outline, size: 18, color: c.background),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      message,
                      style: TextStyle(color: c.background, fontSize: 13),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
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
