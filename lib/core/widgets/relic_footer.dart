import 'package:flutter/material.dart';

import '../device/wide_layout.dart';
import '../navigation/page_transitions.dart';
import '../theme/relic_colors.dart';
import 'relic_button.dart';
import 'relic_page.dart';

/// Satu atau dua tombol yang tetap di bawah layar. Yang kanan tombol utama.
class RelicFooter extends StatelessWidget {
  const RelicFooter({
    super.key,
    required this.label,
    required this.onPressed,
    this.secondaryLabel,
    this.onSecondary,
    this.above,
  });

  /// Tetap terlihat di atas tombol, dipisah garis emas tipis.
  final Widget? above;

  final String label;

  /// Kosong berarti tombol belum bisa ditekan.
  final VoidCallback? onPressed;
  final String? secondaryLabel;
  final VoidCallback? onSecondary;

  @override
  Widget build(BuildContext context) => DecoratedBox(
    decoration: BoxDecoration(
      color: context.relic.background,
      border: above == null
          ? null
          : Border(top: BorderSide(color: context.relic.goldPale)),
    ),
    child: MovingPart(
      child: SafeArea(
        top: false,
        child: Padding(
          padding: EdgeInsets.fromLTRB(
            20,
            8,
            20,
            wideLayout(context) ? 26 : 12,
          ),
          child: _withAbove(
            context,
            Center(
              heightFactor: 1,
              child: ConstrainedBox(
                constraints: BoxConstraints(
                  maxWidth: !wideLayout(context)
                      ? RelicPage.maxWidth
                      : secondaryLabel == null
                      ? 250
                      : 420,
                ),
                child: Row(
                  children: [
                    if (secondaryLabel case final secondary?) ...[
                      Expanded(
                        flex: 2,
                        child: RelicButton(
                          label: secondary,
                          primary: false,
                          oneLine: true,
                          onPressed: onSecondary,
                        ),
                      ),
                      const SizedBox(width: 8),
                    ],
                    Expanded(
                      flex: 3,
                      child: RelicButton(
                        label: label,
                        oneLine: true,
                        onPressed: onPressed,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    ),
  );

  Widget _withAbove(BuildContext context, Widget buttons) {
    final above = this.above;
    if (above == null) return buttons;
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [above, const SizedBox(height: 10), buttons],
    );
  }
}
