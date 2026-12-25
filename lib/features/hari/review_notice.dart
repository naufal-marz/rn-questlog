import 'package:flutter/material.dart';
import 'package:flutter/semantics.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/device/device_preferences.dart';
import '../../core/l10n/app_localizations.dart';
import '../../core/theme/relic_colors.dart';
import '../../core/time/current_day.dart';
import '../../core/time/dates.dart';
import '../../core/widgets/notice_card.dart';
import '../../core/widgets/relic_shapes.dart';
import '../minggu/review_repository.dart';
import '../tugas/delete_task.dart';

/// Minggu yang notifikasinya sudah ditutup di perangkat ini.
class _HiddenNotices extends Notifier<List<String>> {
  static const _key = 'week_invite_hidden';

  @override
  List<String> build() => ref.watch(devicePreferencesProvider).read(_key);

  void hide(DateTime monday) {
    state = [toIsoDate(monday)];
    ref.read(devicePreferencesProvider).write(_key, state);
  }
}

final _hiddenProvider = NotifierProvider<_HiddenNotices, List<String>>(
  _HiddenNotices.new,
);

/// Hari Minggu, dan minggunya belum direview.
final sundayReviewProvider = Provider<bool>(
  (ref) =>
      ref.watch(currentDayProvider).weekday == DateTime.sunday &&
      ref.watch(reviewStateProvider).due,
);

/// Notifikasi mengambangnya perlu tampil di Hari Ini.
final reviewNoticeProvider = Provider<bool>(
  (ref) =>
      ref.watch(sundayReviewProvider) &&
      !ref
          .watch(_hiddenProvider)
          .contains(toIsoDate(ref.watch(reviewStateProvider).monday)),
);

/// Notifikasi "Review minggumu sudah siap!" di Hari Ini. Ditutup dengan digeser
/// ke kiri atau ke kanan, dan makin pudar selama digeser.
class ReviewNotice extends ConsumerStatefulWidget {
  const ReviewNotice({super.key});

  @override
  ConsumerState<ReviewNotice> createState() => _ReviewNoticeState();
}

class _ReviewNoticeState extends ConsumerState<ReviewNotice> {
  /// Sejauh mana kartunya sudah digeser, dari 0 sampai 1.
  final _moved = ValueNotifier(0.0);

  @override
  void dispose() {
    _moved.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final monday = ref.watch(reviewStateProvider).monday;
    void hide() => ref.read(_hiddenProvider.notifier).hide(monday);

    return ValueListenableBuilder(
      // Pesan "Tugas dihapus" menempati tempat yang sama.
      valueListenable: undoMessageShowing,
      builder: (_, covered, child) => IgnorePointer(
        ignoring: covered,
        child: ExcludeSemantics(
          excluding: covered,
          child: AnimatedOpacity(
            opacity: covered ? 0 : 1,
            duration: MediaQuery.disableAnimationsOf(context)
                ? Duration.zero
                : const Duration(milliseconds: 200),
            child: child,
          ),
        ),
      ),
      child: Semantics(
        customSemanticsActions: {
          CustomSemanticsAction(label: l10n.hideInvite): hide,
        },
        child: Dismissible(
          key: ValueKey(monday),
          resizeDuration: null,
          onUpdate: (details) => _moved.value = details.progress,
          onDismissed: (_) => hide(),
          child: ValueListenableBuilder(
            valueListenable: _moved,
            builder: (_, moved, child) =>
                Opacity(opacity: 1 - moved.clamp(0.0, 1.0), child: child),
            child: DecoratedBox(
              // Tepi terang, supaya terpisah dari daftar di belakangnya.
              decoration: ShapeDecoration(
                color: context.relic.background,
                shape: cutCorners(14),
              ),
              child: Padding(
                padding: const EdgeInsets.all(3),
                child: NoticeCard(
                  icon: Icons.calendar_today_outlined,
                  title: l10n.reviewReadyTitle,
                  body: l10n.reviewReadyBody,
                  button: l10n.review,
                  onTap: () =>
                      context.push('/review-minggu/${toIsoDate(monday)}'),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
