import 'dart:math' as math;

import '../features/kategori/category.dart';
import '../features/tugas/task.dart';

/// Angka XP yang disetujui di docs/rancangan-aplikasi/fitur.md.
const dailyQuestXp = 30;
const weeklyReviewXp = 50;

/// Batas XP dari tugas dan habit dalam sehari. Bonus tidak ikut dibatasi.
const dailyXpCap = 200;

/// Asal XP. [key] adalah nama yang disimpan di database.
enum XpSource {
  task('task', capped: true),
  dailyQuest('daily_quest'),
  habit('habit', capped: true),
  habitBonus('habit_bonus'),
  weeklyReview('weekly_review');

  const XpSource(this.key, {this.capped = false});

  final String key;

  /// Ikut dihitung ke [dailyXpCap].
  final bool capped;
}

/// Satu baris riwayat XP. Besarnya ditentukan saat didapat dan tidak berubah
/// lagi, walau tugas asalnya diubah atau dihapus.
class XpEvent {
  const XpEvent({
    required this.source,
    required this.day,
    required this.amount,
    this.sourceId,
  });

  final XpSource source;

  /// ID tugas atau habit asalnya.
  final String? sourceId;

  /// Hari didapat, menurut jam perangkat.
  final DateTime day;
  final int amount;
}

int totalXp(Iterable<XpEvent> events) =>
    events.fold(0, (sum, event) => sum + event.amount);

/// XP sebuah tugas sebelum dibatasi. Class yang cocok dengan kategorinya
/// memberi tambahan 20%. Novice, yaitu [playerClass] kosong, tidak mendapatnya.
int taskXp(
  Difficulty difficulty, {
  QuestClass? categoryClass,
  QuestClass? playerClass,
}) {
  final base = switch (difficulty) {
    Difficulty.easy => 10,
    Difficulty.medium => 25,
    Difficulty.hard => 50,
  };
  final matches = playerClass != null && playerClass == categoryClass;
  return matches ? base + base ~/ 5 : base;
}

/// Bagian dari [xp] yang masih muat di batas harian [day].
int withinDailyCap(int xp, Iterable<XpEvent> events, DateTime day) {
  final earned = totalXp(
    events.where((event) => event.source.capped && event.day == day),
  );
  return math.min(xp, math.max(0, dailyXpCap - earned));
}
