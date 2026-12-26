import 'dart:async';

import 'package:rn_questlog/features/karakter/xp_repository.dart';
import 'package:rn_questlog/features/kategori/category.dart';
import 'package:rn_questlog/game/xp.dart';

/// Pengganti riwayat XP untuk tes tampilan. Aturan pencatatannya diuji dengan
/// database sungguhan di tugas_test.dart.
class FakeXp implements XpRepository {
  final events = <XpEvent>[];
  Profile profile = (name: 'Arka', questClass: null);
  final _changed = StreamController<void>.broadcast();

  void add(int amount, {required DateTime day, String id = ''}) {
    events.add(
      XpEvent(
        source: XpSource.task,
        sourceId: '$id${events.length}',
        day: day,
        amount: amount,
      ),
    );
    _changed.add(null);
  }

  @override
  Future<void> choose(QuestClass questClass) async {
    profile = (name: profile.name, questClass: questClass);
    _changed.add(null);
  }

  @override
  Stream<List<XpEvent>> watchEvents() async* {
    yield [...events];
    yield* _changed.stream.map((_) => [...events]);
  }

  @override
  Stream<Profile> watchProfile() async* {
    yield profile;
    yield* _changed.stream.map((_) => profile);
  }

  @override
  Future<void> addQuests(List<XpEvent> quests) async {
    events.addAll(quests);
    _changed.add(null);
  }
}
