import 'package:flutter/material.dart';

import '../l10n/app_localizations.dart';
import '../theme/app_theme.dart';
import '../theme/relic_colors.dart';
import 'relic_button.dart';
import 'relic_medallion.dart';
import 'relic_panel.dart';

/// Popup peringatan sebelum menghapus. Yang ditonjolkan justru Batal. Hasilnya
/// `true` hanya kalau tombol hapusnya yang ditekan.
Future<bool> showRelicConfirm(
  BuildContext context, {
  required String title,
  String? question,
  String? note,
  required String confirmLabel,
  String? cancelLabel,
  IconData icon = Icons.delete_outline,
}) async {
  final yes = await showDialog<bool>(
    context: context,
    builder: (context) {
      final c = context.relic;
      return Dialog(
        backgroundColor: Colors.transparent,
        elevation: 0,
        shape: const RoundedRectangleBorder(),
        insetPadding: const EdgeInsets.all(22),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 420),
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(6),
            child: RelicPanel(
              padding: const EdgeInsets.fromLTRB(20, 24, 20, 16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Center(
                    child: RelicMedallion(
                      icon: icon,
                      size: 64,
                      color: c.danger,
                    ),
                  ),
                  const SizedBox(height: 16),
                  Semantics(
                    header: true,
                    child: Text(
                      title,
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontFamily: titleFont,
                        color: c.goldTitle,
                        fontSize: 20,
                        height: 1.25,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                  if (question != null) ...[
                    const SizedBox(height: 4),
                    Text(
                      question,
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: c.text,
                        fontSize: 15.5,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                  if (note != null) ...[
                    const SizedBox(height: 10),
                    Text(
                      note,
                      textAlign: TextAlign.center,
                      style: TextStyle(color: c.textSecondary, fontSize: 14),
                    ),
                  ],
                  const SizedBox(height: 16),
                  RelicButton(
                    label: cancelLabel ?? AppLocalizations.of(context).cancel,
                    onPressed: () => Navigator.pop(context, false),
                  ),
                  const SizedBox(height: 4),
                  RelicButton(
                    label: confirmLabel,
                    primary: false,
                    danger: true,
                    onPressed: () => Navigator.pop(context, true),
                  ),
                ],
              ),
            ),
          ),
        ),
      );
    },
  );
  return yes ?? false;
}
