import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../features/minggu/viewed_week.dart';
import '../../features/tugas/quick_add_sheet.dart';
import '../l10n/app_localizations.dart';
import '../time/dates.dart';

/// Yang terjadi saat tombol tambah ditekan di tab ke-[tab].
void openAdd(BuildContext context, WidgetRef ref, {required int tab}) {
  switch (tab) {
    case 1:
      showQuickAddSheet(context, week: _weekToAddTo(ref));
    case 2:
      // Tambah Habit dibuat di tahap 9.
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          SnackBar(content: Text(AppLocalizations.of(context).comingSoon)),
        );
    case _:
      showQuickAddSheet(context);
  }
}

/// Minggu yang sedang dilihat, kecuali minggu itu sudah lewat.
DateTime _weekToAddTo(WidgetRef ref) {
  final viewed = ref.read(viewedWeekProvider);
  final thisWeek = mondayOf(today());
  return viewed.isBefore(thisWeek) ? thisWeek : viewed;
}
