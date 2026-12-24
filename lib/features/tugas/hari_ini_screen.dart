import 'package:flutter/material.dart';

import '../../core/l10n/app_localizations.dart';
import '../../core/widgets/placeholder_page.dart';

class HariIniScreen extends StatelessWidget {
  const HariIniScreen({super.key});

  @override
  Widget build(BuildContext context) =>
      PlaceholderPage(title: AppLocalizations.of(context).tabToday);
}
