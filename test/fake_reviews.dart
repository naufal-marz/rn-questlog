import 'dart:async';

import 'package:rn_questlog/features/minggu/review_repository.dart';

/// Pengganti catatan Review Minggu untuk tes tampilan.
class FakeReviews implements ReviewRepository {
  /// Senin minggunya, dan waktu direview.
  final reviewed = <DateTime, DateTime>{};
  final _changed = StreamController<void>.broadcast();

  @override
  Stream<DateTime?> watch(DateTime monday) async* {
    yield reviewed[monday];
    yield* _changed.stream.map((_) => reviewed[monday]);
  }

  @override
  Future<void> finish(DateTime monday) async {
    reviewed.putIfAbsent(monday, DateTime.now);
    _changed.add(null);
  }
}
