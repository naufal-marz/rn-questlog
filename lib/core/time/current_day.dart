import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'dates.dart';

/// Tanggal hari ini menurut jam perangkat. Berganti sendiri lewat tengah malam,
/// juga kalau aplikasinya sempat ditinggal semalaman.
class CurrentDay extends Notifier<DateTime> {
  Timer? _midnight;

  @override
  DateTime build() {
    final lifecycle = AppLifecycleListener(onResume: _check);
    ref.onDispose(() {
      lifecycle.dispose();
      _midnight?.cancel();
    });
    _waitForMidnight();
    return today();
  }

  void _check() {
    state = today();
    _waitForMidnight();
  }

  void _waitForMidnight() {
    _midnight?.cancel();
    final left = addDays(today(), 1).difference(DateTime.now());
    // Lewat sedikit, supaya tidak terbangun tepat sebelum hari berganti.
    _midnight = Timer(left + const Duration(milliseconds: 200), _check);
  }
}

final currentDayProvider = NotifierProvider<CurrentDay, DateTime>(
  CurrentDay.new,
);
