import 'package:flutter/material.dart';

import '../theme/relic_colors.dart';

/// Kotak petunjuk berlampu di bawah isian.
class RelicTip extends StatelessWidget {
  const RelicTip(this.text, {super.key, this.title});

  final String? title;
  final String text;

  @override
  Widget build(BuildContext context) {
    final c = context.relic;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: c.glow,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 11, 16, 11),
        child: Row(
          mainAxisAlignment: title == null
              ? MainAxisAlignment.center
              : MainAxisAlignment.start,
          children: [
            Icon(Icons.lightbulb_outline, size: 21, color: c.accent),
            const SizedBox(width: 14),
            Flexible(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (title case final title?)
                    Text(
                      title,
                      style: TextStyle(
                        color: c.text,
                        fontSize: 14.5,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  Text(
                    text,
                    style: TextStyle(color: c.text, fontSize: 14, height: 1.3),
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
