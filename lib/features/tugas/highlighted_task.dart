import 'package:flutter/foundation.dart';

/// Tugas yang sedang dibuka di panel kanan, atau yang baru ditambahkan lewat
/// panel itu. Di tampilan komputer barisnya diberi bingkai biru.
final ValueNotifier<String?> highlightedTask = ValueNotifier(null);
