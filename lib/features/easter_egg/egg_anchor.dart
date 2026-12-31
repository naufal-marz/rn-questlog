import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

/// Bagian layar yang letaknya perlu diketahui easter egg.
enum EggSpot {
  /// Header HP, untuk tahu apakah sedang mengecil.
  header,

  /// Judul dan tombol di header: balon tidak boleh menutupinya.
  obstacle,

  /// Menu bawah dan kartu akun: tempat siluet mengintip.
  menuTop,
  account,

  /// Ujung isi halaman dan kartu mengambang: siluet hanya muncul kalau
  /// tempatnya kosong.
  end,
  floating,
}

/// Mencatat letak [child]. Tidak mengubah tampilannya.
class EggAnchor extends StatefulWidget {
  const EggAnchor(this.spot, {super.key, required this.child});

  final EggSpot spot;
  final Widget child;

  static final _all = <_EggAnchorState>{};

  /// Letak semua [spot] di halaman yang sedang tampil, dalam koordinat layar.
  /// Tab lain yang tersimpan tidak ikut.
  static List<Rect> rectsOf(EggSpot spot) => [
    for (final anchor in _all)
      if (anchor.widget.spot == spot) ?anchor.rect,
  ];

  @override
  State<EggAnchor> createState() => _EggAnchorState();
}

class _EggAnchorState extends State<EggAnchor> {
  ValueListenable<TickerModeData>? _ticking;

  Rect? get rect {
    if (!mounted || !(_ticking?.value.enabled ?? true)) return null;
    final box = context.findRenderObject();
    if (box is! RenderBox || !box.attached || !box.hasSize) return null;
    final rect = MatrixUtils.transformRect(
      box.getTransformTo(null),
      Offset.zero & box.size,
    );
    // Deretan tombol yang kosong menghasilkan angka NaN, yang dianggap
    // menutupi apa saja.
    final empty = rect.isEmpty && widget.spot != EggSpot.end;
    return rect.isFinite && !empty ? rect : null;
  }

  @override
  void initState() {
    super.initState();
    EggAnchor._all.add(this);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _ticking = TickerMode.getValuesNotifier(context);
  }

  @override
  void dispose() {
    EggAnchor._all.remove(this);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => widget.child;
}
