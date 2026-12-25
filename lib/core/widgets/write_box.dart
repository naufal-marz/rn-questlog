import 'package:flutter/material.dart';

import '../theme/relic_colors.dart';
import 'dashed_box.dart';

/// Tombol garis putus-putus dengan tanda tambah.
class DashedButton extends StatelessWidget {
  const DashedButton({super.key, required this.label, required this.onTap});

  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.relic;
    return Semantics(
      button: true,
      child: DashedBox(
        color: c.gold,
        fill: c.panel,
        onTap: onTap,
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 48),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.add, size: 20, color: c.accent),
                const SizedBox(width: 6),
                Flexible(
                  child: Text(
                    label,
                    style: TextStyle(
                      color: c.accent,
                      fontSize: 15,
                      fontWeight: FontWeight.w700,
                    ),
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

/// [DashedButton] yang menjadi isian saat diketuk. Setelah satu nama ditambah,
/// isiannya tetap terbuka untuk nama berikutnya.
class WriteBox extends StatefulWidget {
  const WriteBox({
    super.key,
    required this.label,
    required this.onAdd,
    this.controller,
  });

  final String label;

  /// Hanya dipanggil kalau tulisannya tidak kosong.
  final ValueChanged<String> onAdd;

  /// Diisi kalau layarnya perlu tahu tulisan yang belum ditambahkan.
  final TextEditingController? controller;

  @override
  State<WriteBox> createState() => _WriteBoxState();
}

class _WriteBoxState extends State<WriteBox> {
  TextEditingController? _own;
  late final _focus = FocusNode()..addListener(_onFocus);
  late var _open = _text.text.isNotEmpty;

  TextEditingController get _text =>
      widget.controller ?? (_own ??= TextEditingController());

  @override
  void dispose() {
    _own?.dispose();
    _focus.dispose();
    super.dispose();
  }

  void _onFocus() {
    if (_focus.hasFocus || !mounted) return;
    _add();
    setState(() => _open = false);
  }

  void _add() {
    final text = _text.text.trim();
    _text.clear();
    if (text.isNotEmpty) widget.onAdd(text);
  }

  void _submit() {
    if (_text.text.trim().isEmpty) return _focus.unfocus();
    _add();
    // Kotaknya bergeser ke bawah, jadi digulir supaya tetap terlihat.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        Scrollable.ensureVisible(
          context,
          alignment: 0.6,
          duration: MediaQuery.disableAnimationsOf(context)
              ? Duration.zero
              : const Duration(milliseconds: 200),
        );
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final c = context.relic;
    if (!_open) {
      return DashedButton(
        label: widget.label,
        onTap: () => setState(() => _open = true),
      );
    }
    return DashedBox(
      color: c.accent,
      fill: c.panel,
      child: Semantics(
        label: widget.label,
        child: TextField(
          controller: _text,
          focusNode: _focus,
          autofocus: true,
          textCapitalization: TextCapitalization.sentences,
          textInputAction: TextInputAction.done,
          onEditingComplete: _submit,
          style: TextStyle(
            color: c.text,
            fontSize: 15.5,
            fontWeight: FontWeight.w500,
          ),
          decoration: InputDecoration(
            hintText: widget.label,
            border: InputBorder.none,
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 16,
              vertical: 13,
            ),
          ),
        ),
      ),
    );
  }
}
