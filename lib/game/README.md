# Aturan game

Aturan XP, level, dan streak, terpisah dari tampilan dan database. Angkanya
mengikuti docs/rancangan-aplikasi/fitur.md, dan setiap aturan punya tes di
test/game_test.dart.

- `xp.dart`: XP tugas, bonus class, dan batas harian.
- `level.dart`: level dari total XP.
- `daily_quest.dart`: Daily Quest, Api semangat, dan yang berubah saat tugas
  dicentang atau dibatalkan.
