import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/device/wide_layout.dart';
import '../../core/l10n/app_localizations.dart';
import '../../core/sync/pending_change.dart';
import '../../core/sync/sync_service.dart';
import '../../core/theme/app_theme.dart';
import '../../core/theme/relic_colors.dart';
import '../../core/widgets/relic_button.dart';
import '../../core/widgets/relic_header.dart';
import '../../core/widgets/relic_medallion.dart';
import '../../core/widgets/relic_page.dart';
import '../../core/widgets/relic_panel.dart';
import '../../core/widgets/relic_shapes.dart';
import '../akun/auth_repository.dart';
import '../kategori/category.dart';
import 'karakter_screen.dart';
import 'sign_out.dart';
import 'xp_repository.dart';

/// Layar 20 Akun dan Sinkronisasi. Di komputer menjadi bagian dari Karakter.
class AkunScreen extends StatelessWidget {
  const AkunScreen({super.key});

  @override
  Widget build(BuildContext context) {
    if (wideLayout(context)) {
      return const KarakterScreen(page: SettingsPage.account);
    }
    final l10n = AppLocalizations.of(context);
    return RelicPage(
      title: l10n.accountAndSync,
      showStatus: false,
      leading: RelicRoundButton(
        icon: Icons.chevron_left,
        tooltip: l10n.back,
        onPressed: () => backToCharacter(context),
      ),
      footer: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 12),
          child: Center(
            heightFactor: 1,
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: RelicPage.maxWidth),
              child: const SizedBox(
                width: double.infinity,
                child: SignOutButton(),
              ),
            ),
          ),
        ),
      ),
      slivers: const [SliverToBoxAdapter(child: AccountDetails())],
    );
  }
}

/// Kembali ke halaman sebelumnya, atau ke Karakter kalau alamatnya dibuka
/// langsung.
void backToCharacter(BuildContext context) =>
    context.canPop() ? context.pop() : context.go('/karakter');

class SignOutButton extends ConsumerWidget {
  const SignOutButton({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) => RelicButton(
    label: AppLocalizations.of(context).signOut,
    primary: false,
    onPressed: () => signOut(context, ref),
  );
}

/// Nama, email, keadaan sinkronisasi, dan perubahan yang belum terkirim.
class AccountDetails extends ConsumerWidget {
  const AccountDetails({super.key, this.boxed = true});

  /// Namanya di dalam panel sendiri. Dimatikan kalau sudah di dalam panel.
  final bool boxed;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final c = context.relic;
    final auth = ref.watch(authRepositoryProvider);
    final profile = ref.watch(profileProvider).value;
    final sync = switch (ref.watch(syncStateProvider)) {
      AsyncData(:final value) => value,
      _ => null,
    };
    final name = (profile?.name.isNotEmpty ?? false)
        ? profile!.name
        : auth.characterName ?? '';

    final person = Row(
      children: [
        const RelicMedallion(icon: Icons.person_outline, size: 56),
        const SizedBox(width: 14),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                name,
                style: TextStyle(
                  fontFamily: titleFont,
                  color: c.goldTitle,
                  fontSize: 21,
                  height: 1.2,
                  fontWeight: FontWeight.w700,
                ),
              ),
              Text(
                auth.email ?? '',
                style: TextStyle(color: c.textSecondary, fontSize: 14.5),
              ),
            ],
          ),
        ),
      ],
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (boxed)
          RelicPanel(
            padding: const EdgeInsets.fromLTRB(18, 16, 18, 16),
            child: person,
          )
        else
          person,
        const SizedBox(height: 20),
        _SyncFrame(sync),
        const SizedBox(height: 20),
        if (sync != null && sync.pending > 0 && !sync.online)
          _Waiting(sync)
        else
          DecoratedBox(
            decoration: ShapeDecoration(color: c.glow, shape: cutCorners(12)),
            child: Padding(
              padding: const EdgeInsets.fromLTRB(18, 12, 16, 12),
              child: Row(
                children: [
                  Icon(Icons.lock_outline, size: 22, color: c.accent),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          l10n.onlyYouTitle,
                          style: TextStyle(
                            color: c.text,
                            fontSize: 15,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        Text(
                          l10n.onlyYouBody,
                          style: TextStyle(color: c.text, fontSize: 13.5),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        const SizedBox(height: 8),
      ],
    );
  }
}

/// Gambar HP dan laptop yang tersambung atau terputus, dengan penjelasannya.
class _SyncFrame extends StatelessWidget {
  const _SyncFrame(this.sync);

  /// Kosong selama databasenya belum terbuka.
  final SyncState? sync;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final c = context.relic;
    final offline = sync?.offline ?? false;
    final saved = (sync?.online ?? false) && sync!.pending == 0;
    final (title, info) = switch (sync) {
      SyncState(offline: true, pending: 0) => (l10n.offline, l10n.offlineInfo),
      SyncState(offline: true, :final pending) => (
        l10n.offlinePending(pending),
        l10n.offlineInfo,
      ),
      _ when saved => (l10n.syncSaved, '${l10n.syncedInfo}\n${l10n.syncedNow}'),
      _ => (l10n.syncing, l10n.syncingInfo),
    };
    final small = TextStyle(color: c.textSecondary, fontSize: 13);

    return CustomPaint(
      painter: _FramePainter(c),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 26, 20, 18),
        child: Column(
          children: [
            Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 300),
                child: ExcludeSemantics(
                  child: AspectRatio(
                    aspectRatio: 300 / 100,
                    child: CustomPaint(
                      painter: _DevicesPainter(c, saved: saved),
                      child: Align(
                        // Di antara kedua gambar, bukan di tengah bingkai.
                        alignment: const Alignment(-0.15, 0),
                        child: _Link(offline: offline, saved: saved),
                      ),
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 6),
            ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 300),
              child: Row(
                children: [
                  Expanded(
                    flex: 64,
                    child: Text(
                      'Android',
                      textAlign: TextAlign.center,
                      style: small,
                    ),
                  ),
                  const Spacer(flex: 128),
                  Expanded(
                    flex: 108,
                    child: Text(
                      'Web',
                      textAlign: TextAlign.center,
                      style: small,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),
            Text(
              title,
              textAlign: TextAlign.center,
              style: saved
                  ? TextStyle(
                      fontFamily: titleFont,
                      color: c.goldTitle,
                      fontSize: 20,
                      height: 1.25,
                      fontWeight: FontWeight.w700,
                    )
                  : TextStyle(
                      color: c.text,
                      fontSize: 18,
                      height: 1.25,
                      fontWeight: FontWeight.w700,
                    ),
            ),
            const SizedBox(height: 4),
            Text(
              info,
              textAlign: TextAlign.center,
              style: TextStyle(
                color: c.textSecondary,
                fontSize: 14,
                height: 1.35,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Lambang di tengah garis: tercentang, sedang berjalan, atau terputus.
class _Link extends StatelessWidget {
  const _Link({required this.offline, required this.saved});

  final bool offline;
  final bool saved;

  @override
  Widget build(BuildContext context) {
    final c = context.relic;
    if (offline) {
      return RelicMedallion(icon: Icons.cloud_off, size: 50, color: c.danger);
    }
    if (!saved) {
      return RelicMedallion(icon: Icons.sync, size: 50, color: c.accent);
    }
    return Container(
      width: 48,
      height: 48,
      decoration: ShapeDecoration(
        color: c.accent,
        shape: cutCorners(14, color: c.gold, width: 1.6),
      ),
      child: Icon(Icons.check, color: c.panel, size: 28),
    );
  }
}

class _FramePainter extends CustomPainter {
  _FramePainter(this.colors);

  final RelicColors colors;

  @override
  void paint(Canvas canvas, Size size) {
    final c = colors;
    final frame = Offset.zero & size;
    Path cut(double by, double corner) =>
        cutCorners(corner).getOuterPath(frame.deflate(by));
    Paint line(double width) => Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = width
      ..color = c.gold;
    canvas
      ..drawPath(cut(-4, 18), Paint()..color = c.glow)
      ..drawPath(cut(0, 16), Paint()..color = c.panel)
      ..drawPath(cut(0, 16), line(1.8))
      ..drawPath(cut(5, 13), line(0.8));
  }

  @override
  bool shouldRepaint(_FramePainter old) => old.colors != colors;
}

/// HP di kiri, jendela web di kanan, dan garis penghubungnya, di bidang
/// 300 x 100.
class _DevicesPainter extends CustomPainter {
  _DevicesPainter(this.colors, {required this.saved});

  final RelicColors colors;

  /// Garisnya menyala. Kalau tidak, putus-putus.
  final bool saved;

  @override
  void paint(Canvas canvas, Size size) {
    final c = colors;
    canvas.scale(size.width / 300);
    Paint line(Color color, double width) => Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = width
      ..color = color;

    const start = Offset(64, 50);
    const end = Offset(192, 50);
    if (saved) {
      canvas
        ..drawLine(start, end, line(c.glow, 7))
        ..drawLine(start, end, line(c.accent, 2.4));
    } else {
      for (var x = start.dx; x < end.dx; x += 9) {
        canvas.drawLine(Offset(x, 50), Offset(x + 5, 50), line(c.gold, 1.6));
      }
    }
    for (final (box, head, rows) in const [
      (Rect.fromLTWH(4, 2, 60, 96), 21.0, 3),
      (Rect.fromLTWH(192, 9, 104, 82), 20.0, 3),
    ]) {
      final shape = cutCorners(9).getOuterPath(box);
      canvas
        ..drawPath(shape, Paint()..color = c.background)
        ..save()
        ..clipPath(shape)
        ..drawRect(
          Rect.fromLTWH(box.left, box.top, box.width, head),
          Paint()..color = c.header,
        )
        ..restore()
        ..drawPath(shape, line(c.gold, 1.6));
      for (var i = 0; i < rows; i++) {
        final y = box.top + head + (box.height - head) * (i + 1) / (rows + 1);
        canvas.drawLine(
          Offset(box.left + 12, y),
          Offset(box.right - 12, y),
          line(c.goldPale, 3)..strokeCap = StrokeCap.round,
        );
      }
    }
  }

  @override
  bool shouldRepaint(_DevicesPainter old) =>
      old.colors != colors || old.saved != saved;
}

/// Perubahan yang belum sampai di server, dengan kalimat biasa.
class _Waiting extends StatelessWidget {
  const _Waiting(this.sync);

  final SyncState sync;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final c = context.relic;
    final more = sync.pending - sync.changes.length;
    return RelicPanel(
      padding: const EdgeInsets.fromLTRB(18, 14, 18, 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          RelicSectionTitle(l10n.waitingToSend, info: '${sync.pending}'),
          const SizedBox(height: 4),
          for (final (i, change) in sync.changes.indexed) ...[
            if (i > 0) Divider(height: 1, indent: 36, color: c.divider),
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 10),
              child: Row(
                children: [
                  Icon(_icon(change), size: 20, color: c.accent),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Text(
                      describeChange(change, l10n),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(color: c.text, fontSize: 15),
                    ),
                  ),
                ],
              ),
            ),
          ],
          if (more > 0 && sync.changes.isNotEmpty)
            Padding(
              padding: const EdgeInsets.only(left: 36, top: 2, bottom: 6),
              child: Text(
                l10n.andMore(more),
                style: TextStyle(color: c.textSecondary, fontSize: 14),
              ),
            ),
        ],
      ),
    );
  }

  static IconData _icon(PendingChange change) => switch (change) {
    PendingChange(table: 'habit_logs') => Icons.autorenew,
    PendingChange(kind: ChangeKind.done) => Icons.check,
    PendingChange(kind: ChangeKind.added) => Icons.add,
    PendingChange(kind: ChangeKind.removed) => Icons.delete_outline,
    _ => Icons.edit_outlined,
  };
}

/// Misalnya "Tugas baru: Beli token listrik".
String describeChange(PendingChange change, AppLocalizations l10n) {
  final PendingChange(:table, :kind, :name, :value) = change;
  switch (table) {
    case 'xp_events':
      return l10n.changeReview;
    case 'profiles':
      final questClass = QuestClass.values.asNameMap()[value];
      return questClass == null
          ? l10n.changeOther
          : l10n.changeClass(questClass.label);
    case 'habit_logs':
      return name == null
          ? l10n.changeHabitCleared
          : value == 'plus'
          ? l10n.changeHabitKept(name)
          : l10n.changeHabitLog(name);
  }
  final label = switch (table) {
    'tasks' => l10n.kindTask,
    'habits' => l10n.kindHabit,
    'questlines' => l10n.kindQuestline,
    'categories' => l10n.kindCategory,
    _ => null,
  };
  if (label == null) return l10n.changeOther;
  if (kind == ChangeKind.removed) return l10n.changeRemoved(label);
  if (name == null) return l10n.changeOther;
  return switch (kind) {
    ChangeKind.added => l10n.changeAdded(label, name),
    ChangeKind.done => l10n.changeDone(name),
    _ => l10n.changeEdited(label, name),
  };
}
