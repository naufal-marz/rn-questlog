import 'package:flutter/material.dart';

import '../l10n/app_localizations.dart';
import '../theme/relic_colors.dart';

/// Halaman sementara untuk fitur yang belum dibuat.
class PlaceholderPage extends StatelessWidget {
  const PlaceholderPage({super.key, required this.title});

  final String title;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(title)),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Text(
            AppLocalizations.of(context).emptyPage,
            textAlign: TextAlign.center,
            style: TextStyle(color: context.relic.textSecondary, fontSize: 16),
          ),
        ),
      ),
    );
  }
}
