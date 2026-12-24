import 'package:flutter/material.dart';

/// Tulisan yang bisa langsung diubah di tempatnya. Tersimpan saat pengguna
/// selesai mengetik; tulisan kosong dikembalikan ke isi semula.
class InlineTextField extends StatefulWidget {
  const InlineTextField({
    super.key,
    required this.value,
    required this.label,
    required this.onChanged,
    required this.style,
    this.onFocusChanged,
  });

  final String value;

  /// Dibacakan oleh pembaca layar.
  final String label;

  /// Hanya dipanggil kalau isinya memang berubah dan tidak kosong.
  final ValueChanged<String> onChanged;
  final TextStyle style;
  final ValueChanged<bool>? onFocusChanged;

  @override
  State<InlineTextField> createState() => _InlineTextFieldState();
}

class _InlineTextFieldState extends State<InlineTextField> {
  late final _text = TextEditingController(text: widget.value);
  late final _focus = FocusNode()..addListener(_onFocus);

  @override
  void didUpdateWidget(InlineTextField old) {
    super.didUpdateWidget(old);
    // Perubahan dari perangkat lain tidak menimpa yang sedang diketik.
    if (old.value != widget.value && !_focus.hasFocus) {
      _text.text = widget.value;
    }
  }

  @override
  void dispose() {
    _text.dispose();
    _focus.dispose();
    super.dispose();
  }

  void _onFocus() {
    if (!_focus.hasFocus) {
      final text = _text.text.trim();
      if (text.isEmpty) {
        _text.text = widget.value;
      } else if (text != widget.value) {
        widget.onChanged(text);
      }
    }
    widget.onFocusChanged?.call(_focus.hasFocus);
  }

  @override
  Widget build(BuildContext context) => Semantics(
    label: widget.label,
    child: TextField(
      controller: _text,
      focusNode: _focus,
      style: widget.style,
      // Tulisan panjang turun ke baris baru, tetapi Enter berarti selesai.
      minLines: 1,
      maxLines: 4,
      keyboardType: TextInputType.text,
      textInputAction: TextInputAction.done,
      textCapitalization: TextCapitalization.sentences,
      decoration: const InputDecoration(
        border: InputBorder.none,
        isDense: true,
        contentPadding: EdgeInsets.symmetric(vertical: 12),
      ),
    ),
  );
}
