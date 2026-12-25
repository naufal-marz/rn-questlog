import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../core/l10n/app_localizations.dart';
import '../../core/widgets/relic_header.dart';

/// Ikon cari di kanan atas Hari Ini dan Weekly.
class SearchButton extends StatelessWidget {
  const SearchButton({super.key});

  @override
  Widget build(BuildContext context) => RelicRoundButton(
    icon: Icons.search,
    tooltip: AppLocalizations.of(context).search,
    onPressed: () => context.push('/cari'),
  );
}
