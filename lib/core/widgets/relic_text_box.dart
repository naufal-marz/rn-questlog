import 'package:flutter/material.dart';

import '../theme/relic_colors.dart';
import 'relic_shapes.dart';

/// Kotak isian bersudut potong. Garisnya menyala saat sedang diisi.
class RelicTextBox extends StatefulWidget {
  const RelicTextBox({
    super.key,
    required this.controller,
    this.label,
    this.hint,
    this.autofocus = false,
    this.textInputAction = TextInputAction.done,
    this.onSubmitted,
  });

  final TextEditingController controller;

  /// Nama isian di atas kotaknya.
  final String? label;
  final String? hint;
  final bool autofocus;
  final TextInputAction textInputAction;
  final VoidCallback? onSubmitted;

  @override
  State<RelicTextBox> createState() => _RelicTextBoxState();
}

class _RelicTextBoxState extends State<RelicTextBox> {
  late final _focus = FocusNode()..addListener(() => setState(() {}));

  @override
  void dispose() {
    _focus.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final c = context.relic;
    final active = _focus.hasFocus;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (widget.label case final label?)
          Padding(
            padding: const EdgeInsets.only(left: 5, bottom: 5),
            child: ExcludeSemantics(
              child: Text(
                label,
                style: TextStyle(color: c.textSecondary, fontSize: 14),
              ),
            ),
          ),
        DecoratedBox(
          decoration: ShapeDecoration(
            color: c.panel,
            shape: cutCorners(
              12,
              color: active ? c.accent : c.chipBorder,
              width: active ? 1.8 : 1.3,
            ),
          ),
          child: Semantics(
            label: widget.label,
            child: TextField(
              controller: widget.controller,
              focusNode: _focus,
              autofocus: widget.autofocus,
              textCapitalization: TextCapitalization.sentences,
              textInputAction: widget.textInputAction,
              onSubmitted: (_) => widget.onSubmitted?.call(),
              style: TextStyle(
                color: c.text,
                fontSize: 16,
                fontWeight: FontWeight.w500,
              ),
              decoration: InputDecoration(
                hintText: widget.hint,
                border: InputBorder.none,
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 13,
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}
