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
  });

  final String label;

  /// Kosong berarti tombol belum bisa ditekan.
  final VoidCallback? onPressed;
  final String? secondaryLabel;
  final VoidCallback? onSecondary;

  @override
  Widget build(BuildContext context) => ColoredBox(
    color: context.relic.background,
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
          child: Center(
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
  );
}
