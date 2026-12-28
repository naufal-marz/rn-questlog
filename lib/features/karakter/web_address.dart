import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../core/device/copy_text.dart';
import '../../core/l10n/app_localizations.dart';
import '../../core/theme/relic_colors.dart';
import '../../core/widgets/relic_badge.dart';
import '../../core/widgets/relic_button.dart';
import '../../core/widgets/relic_panel.dart';

/// Alamat tanpa `https://`, supaya mudah diketik ulang di laptop.
String shortAddress(String url) => url.replaceFirst(RegExp('^https?://'), '');

/// Membuka [url] di browser. Kalau gagal, alamatnya tetap diberitahukan.
Future<void> openAddress(BuildContext context, String url) async {
  final messenger = ScaffoldMessenger.of(context);
  final failed = AppLocalizations.of(context).openFailed(shortAddress(url));
  var ok = false;
  try {
    ok = await launchUrl(Uri.parse(url), mode: LaunchMode.externalApplication);
  } on PlatformException {
    ok = false; // Tidak ada browser di perangkatnya.
  }
  if (ok) return;
  messenger
    ..hideCurrentSnackBar()
    ..showSnackBar(SnackBar(content: Text(failed)));
}

/// Panel "Lanjutkan di web" di bawah Pengaturan, khusus Android. Alamatnya
/// disalin dengan menekannya.
class ContinueOnWeb extends StatelessWidget {
  const ContinueOnWeb({super.key, required this.url});

  final String url;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final c = context.relic;
    return RelicPanel(
      padding: const EdgeInsets.fromLTRB(18, 8, 12, 8),
      child: Row(
        children: [
          const RelicBadge.icon(Icons.language),
          const SizedBox(width: 12),
          Expanded(
            child: Semantics(
              button: true,
              onTapHint: l10n.copyAddress,
              child: InkWell(
                onTap: () => copyText(url, message: l10n.addressCopied),
                child: ConstrainedBox(
                  constraints: const BoxConstraints(minHeight: 48),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        l10n.continueOnWeb,
                        style: TextStyle(
                          color: c.textSecondary,
                          fontSize: 13.5,
                        ),
                      ),
                      // Selalu satu baris, mengecil kalau tidak muat.
                      FittedBox(
                        fit: BoxFit.scaleDown,
                        child: Text(
                          shortAddress(url),
                          maxLines: 1,
                          style: TextStyle(
                            color: c.accent,
                            fontSize: 14.5,
                            height: 1.25,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(width: 8),
          RelicChip(
            label: l10n.open,
            selected: false,
            onTap: () => openAddress(context, url),
          ),
        ],
      ),
    );
  }
}
