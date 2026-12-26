/// Class mulai bisa dipilih di level ini.
const classLevel = 5;

/// XP yang dibutuhkan dari [level] ke level berikutnya: 50 dari level 1, lalu
/// 100 dikali level saat ini.
int xpToNext(int level) => level == 1 ? 50 : 100 * level;

/// Total XP saat baru mencapai [level].
int xpAtLevel(int level) =>
    level == 1 ? 0 : 50 + 50 * (level - 2) * (level + 1);

/// Level dan kemajuannya, dihitung dari total XP.
class LevelProgress {
  const LevelProgress._(this.level, this.current, this.needed);

  factory LevelProgress.of(int total) {
    var level = 1;
    while (total >= xpAtLevel(level + 1)) {
      level++;
    }
    return LevelProgress._(level, total - xpAtLevel(level), xpToNext(level));
  }

  final int level;

  /// XP yang sudah terkumpul di level ini.
  final int current;

  /// XP yang dibutuhkan untuk naik level.
  final int needed;

  double get fraction => current / needed;
}
