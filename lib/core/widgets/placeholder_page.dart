import 'package:flutter/material.dart';

import '../l10n/app_localizations.dart';
import '../theme/relic_colors.dart';
import 'relic_page.dart';
import 'relic_panel.dart';

/// Halaman sementara untuk fitur yang belum dibuat.
class PlaceholderPage extends StatelessWidget {
  const PlaceholderPage({super.key, required this.title});

  final String title;

  @override
  Widget build(BuildContext context) {
    return RelicPage(
      tab: 2, // Baru dipakai Habit.
      title: title,
      slivers: [
        SliverToBoxAdapter(
          child: RelicPanel(
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 48),
            child: Text(
              AppLocalizations.of(context).emptyPage,
              textAlign: TextAlign.center,
              style: TextStyle(
                color: context.relic.textSecondary,
                fontSize: 16,
              ),
            ),
          ),
        ),
      ],
    );
  }
}
