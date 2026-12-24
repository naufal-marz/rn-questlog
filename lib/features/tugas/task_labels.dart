import '../../core/l10n/app_localizations.dart';
import 'task.dart';

extension PriorityLabel on Priority {
  String label(AppLocalizations l10n) => switch (this) {
    Priority.high => l10n.priorityHigh,
    Priority.medium => l10n.priorityMedium,
    Priority.low => l10n.priorityLow,
  };
}

extension DifficultyLabel on Difficulty {
  String label(AppLocalizations l10n) => switch (this) {
    Difficulty.easy => l10n.difficultyEasy,
    Difficulty.medium => l10n.difficultyMedium,
    Difficulty.hard => l10n.difficultyHard,
  };
}
