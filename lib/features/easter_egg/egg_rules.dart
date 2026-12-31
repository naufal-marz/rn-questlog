import 'dart:math';

/// Dua easter egg. Aturannya ada di docs/rancangan-aplikasi/tema-ui.md.
enum Egg { balloon, silhouette }

/// Hasil undian satu kali buka aplikasi.
typedef EggRoll = ({bool balloon, bool silhouette});

/// Peluang tiap easter egg: 1 dari [eggOdds].
const eggOdds = 30;

EggRoll rollEggs(Random random) => (
  balloon: random.nextInt(eggOdds) == 0,
  silhouette: random.nextInt(eggOdds) == 0,
);

/// Saklar uji `--dart-define=TINGLE=balon` atau `siluet`. Hanya berlaku di
/// build debug.
EggRoll? forcedRoll(String value, {required bool debug}) => !debug
    ? null
    : switch (value) {
        'balon' => (balloon: true, silhouette: false),
        'siluet' => (balloon: false, silhouette: true),
        _ => null,
      };

/// Yang tampil dari satu undian. Balon menang, dan tidak muncul lagi setelah
/// gelarnya didapat.
Egg? pickEgg(EggRoll roll, {required bool hasTitle}) {
  if (roll.balloon && !hasTitle) return Egg.balloon;
  return roll.silhouette ? Egg.silhouette : null;
}
