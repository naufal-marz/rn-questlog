import 'package:flutter/material.dart';

import '../../core/l10n/app_localizations.dart';
import '../tugas/task.dart';

typedef PackText = String Function(AppLocalizations l10n);

extension QuestXp on Difficulty {
  /// Lihat docs/rancangan-aplikasi/fitur.md, bagian XP.
  int get xp => switch (this) {
    Difficulty.easy => 10,
    Difficulty.medium => 25,
    Difficulty.hard => 50,
  };
}

/// Satu tugas siap ambil.
class PackQuest {
  const PackQuest(
    this.title,
    this.icon,
    this.category, {
    this.difficulty = Difficulty.easy,
    this.day = 0,
  });

  final PackText title;
  final IconData icon;

  /// `default_key` kategori bawaan yang dipakai tugasnya.
  final String category;
  final Difficulty difficulty;

  /// Hari ke berapa sejak hari mulai. Hanya dipakai Paket Persiapan.
  final int day;
}

class QuestPack {
  const QuestPack(this.name, this.quests, {this.startDay = DateTime.monday});

  final PackText name;
  final List<PackQuest> quests;

  /// Hari mulai yang disarankan.
  final int startDay;

  int get days => quests.last.day + 1;
}

// Paketnya tersimpan di aplikasi, jadi tetap ada saat offline.

final dailyPacks = [
  QuestPack((l) => l.packLight, [
    PackQuest((l) => l.questDesk, Icons.table_restaurant_outlined, 'health'),
    PackQuest((l) => l.questWalk, Icons.directions_walk, 'health'),
    PackQuest((l) => l.questRead, Icons.menu_book_outlined, 'hobby'),
    PackQuest((l) => l.questReply, Icons.mail_outline, 'health'),
    PackQuest((l) => l.questClothes, Icons.checkroom_outlined, 'health'),
    PackQuest((l) => l.questIdea, Icons.lightbulb_outline, 'hobby'),
  ]),
  QuestPack((l) => l.packStudy, [
    PackQuest((l) => l.questNotes, Icons.auto_stories_outlined, 'study'),
    PackQuest((l) => l.questFocus25, Icons.timer_outlined, 'study'),
    PackQuest((l) => l.questSummary, Icons.edit_note, 'study'),
    PackQuest((l) => l.questPractice, Icons.calculate_outlined, 'study'),
    PackQuest((l) => l.questMaterials, Icons.folder_outlined, 'study'),
    PackQuest((l) => l.questAsk, Icons.help_outline, 'study'),
  ]),
  QuestPack((l) => l.packHome, [
    PackQuest((l) => l.questBed, Icons.bed_outlined, 'health'),
    PackQuest((l) => l.questDishes, Icons.countertops_outlined, 'health'),
    PackQuest((l) => l.questSweep, Icons.cleaning_services_outlined, 'health'),
    PackQuest((l) => l.questTrash, Icons.delete_outline, 'health'),
    PackQuest((l) => l.questFold, Icons.dry_cleaning_outlined, 'health'),
    PackQuest((l) => l.questFridge, Icons.kitchen_outlined, 'health'),
  ]),
];

final prepPacks = [
  QuestPack((l) => l.packExam, [
    PackQuest((l) => l.prepCollect, Icons.folder_outlined, 'study'),
    PackQuest(
      (l) => l.prepSummarise,
      Icons.edit_note,
      'study',
      difficulty: Difficulty.hard,
      day: 1,
    ),
    PackQuest(
      (l) => l.prepExercises,
      Icons.calculate_outlined,
      'study',
      difficulty: Difficulty.hard,
      day: 2,
    ),
    PackQuest(
      (l) => l.prepRepeat,
      Icons.replay,
      'study',
      difficulty: Difficulty.medium,
      day: 3,
    ),
    PackQuest((l) => l.prepTools, Icons.backpack_outlined, 'study', day: 4),
  ]),
  QuestPack((l) => l.packDeadline, [
    PackQuest((l) => l.prepSplit, Icons.checklist, 'work'),
    PackQuest(
      (l) => l.prepHardest,
      Icons.terrain_outlined,
      'work',
      difficulty: Difficulty.hard,
      day: 1,
    ),
    PackQuest(
      (l) => l.prepContinue,
      Icons.edit_outlined,
      'work',
      difficulty: Difficulty.hard,
      day: 2,
    ),
    PackQuest(
      (l) => l.prepCheck,
      Icons.search,
      'work',
      difficulty: Difficulty.medium,
      day: 3,
    ),
    PackQuest((l) => l.prepSubmit, Icons.send_outlined, 'work', day: 4),
  ]),
  QuestPack((l) => l.packWeekend, startDay: DateTime.saturday, [
    PackQuest(
      (l) => l.prepLaundry,
      Icons.local_laundry_service_outlined,
      'health',
    ),
    PackQuest(
      (l) => l.prepRoom,
      Icons.cleaning_services_outlined,
      'health',
      difficulty: Difficulty.medium,
    ),
    PackQuest(
      (l) => l.prepShopping,
      Icons.shopping_basket_outlined,
      'health',
      difficulty: Difficulty.medium,
      day: 1,
    ),
    PackQuest((l) => l.prepBag, Icons.backpack_outlined, 'health', day: 1),
  ]),
];
