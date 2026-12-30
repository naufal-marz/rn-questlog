import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../../core/config/app_config.dart';
import '../../core/device/phone_design.dart';
import '../../core/device/wide_layout.dart';
import '../../core/l10n/app_localizations.dart';
import '../../core/sync/sync_service.dart';
import '../../core/theme/app_theme.dart';
import '../../core/theme/relic_colors.dart';
import '../../core/theme/theme_choice.dart';
import '../../core/time/current_day.dart';
import '../../core/widgets/relic_badge.dart';
import '../../core/widgets/relic_page.dart';
import '../../core/widgets/relic_panel.dart';
import '../../core/widgets/relic_shapes.dart';
import '../../game/level.dart';
import '../akun/auth_repository.dart';
import '../easter_egg/egg_state.dart';
import '../easter_egg/egg_title.dart';
import '../kategori/category.dart';
import '../kategori/category_repository.dart';
import '../kategori/class_badge.dart';
import '../kategori/kategori_screen.dart';
import 'account_page.dart';
import 'character_stats.dart';
import 'character_view.dart';
import 'class_picker.dart';
import 'daily_quest_panel.dart';
import 'settings_parts.dart';
import '../pengingat/reminder_service.dart';
import '../pengingat/reminder_settings_sheet.dart';
import '../pengingat/reminder_state.dart';
import '../petunjuk/hint.dart';
import 'theme_picker.dart';
import 'web_address.dart';
import 'xp_repository.dart';

/// Isi Pengaturan. Di komputer terbuka di dalam kotak Pengaturan, kecuali
/// Tentang Aplikasi yang punya halaman sendiri.
enum SettingsPage { questClass, categories, appearance, account, about }

/// Layar 17 Karakter. Di komputer terbagi dua: karakter dan Daily Quest di
/// kiri, Pengaturan di kanan.
class KarakterScreen extends ConsumerWidget {
  const KarakterScreen({super.key, this.page, this.webUrl = AppConfig.webUrl});

  /// Bagian Pengaturan yang langsung terbuka, untuk alamat `/kategori` dan
  /// `/akun` di komputer. Tombol kembalinya menutup halaman ini.
  final SettingsPage? page;
  final String webUrl;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final game = ref.watch(gameStateProvider);
    final profile = game?.profile;
    final name = (profile?.name.isNotEmpty ?? false)
        ? profile!.name
        : ref.watch(authRepositoryProvider).characterName ?? '';
    final wide = wideLayout(context);
    // Tanpa gelar tidak ada apa-apa, juga tidak ada ruang kosong.
    final titled = ref.watch(mapFriendProvider).value ?? false;

    return RelicPage(
      eggs: true,
      note: titled && !wide ? const EggTitle(onHeader: true) : null,
      tab: 3,
      wide: const WidePage(maxWidth: 1240),
      title: wide || name.isEmpty ? l10n.tabCharacter : name,
      subtitle: wide
          ? DateFormat(
              'EEEE, d MMMM',
              l10n.localeName,
            ).format(ref.watch(currentDayProvider))
          : classLabelOf(profile),
      slivers: [
        if (wide)
          SliverLayoutBuilder(
            builder: (context, box) {
              // Mengisi layar sampai bawah, dikurangi jarak dari RelicPage.
              final height = math.max(
                600.0,
                box.viewportMainAxisExtent - box.precedingScrollExtent - 36,
              );
              final split = box.crossAxisExtent >= 700;
              final settings = _SettingsBox(page: page);
              final character = _BigCharacter(game, titled: titled);
              return SliverToBoxAdapter(
                child: split
                    ? SizedBox(
                        height: height,
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            Expanded(flex: 53, child: character),
                            const SizedBox(width: 30),
                            Expanded(flex: 47, child: settings),
                          ],
                        ),
                      )
                    // Sempit karena ada panel di kanan.
                    : Column(
                        children: [
                          SizedBox(height: 520, child: character),
                          const SizedBox(height: 24),
                          SizedBox(height: 600, child: settings),
                        ],
                      ),
              );
            },
          )
        else
          SliverToBoxAdapter(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (game != null) ...[
                  const SizedBox(height: 6),
                  Center(
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 400),
                      child: CharacterStats(game),
                    ),
                  ),
                  const SizedBox(height: 16),
                  DailyQuestPanel(done: game.doneToday, gap: 4),
                  const SizedBox(height: 18),
                ],
                RelicPanel(
                  padding: const EdgeInsets.fromLTRB(16, 14, 10, 8),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      RelicSectionTitle(l10n.settings),
                      const SizedBox(height: 4),
                      _SettingsList(onOpen: (page) => _open(context, page)),
                    ],
                  ),
                ),
                if (phoneDesign && webUrl.isNotEmpty) ...[
                  const SizedBox(height: 18),
                  ContinueOnWeb(url: webUrl),
                ],
                const SizedBox(height: 20),
                const SignOutButton(),
              ],
            ),
          ),
      ],
    );
  }

  static void _open(BuildContext context, SettingsPage page) => switch (page) {
    SettingsPage.questClass => showClassPicker(context),
    SettingsPage.appearance => showThemePicker(context),
    SettingsPage.categories => context.push('/kategori'),
    SettingsPage.account => context.push('/akun'),
    SettingsPage.about => context.push('/tentang'),
  };
}

/// Karakter besar tanpa bingkai, dan Daily Quest di bawahnya.
class _BigCharacter extends StatelessWidget {
  const _BigCharacter(this.game, {required this.titled});

  final GameState? game;
  final bool titled;

  @override
  Widget build(BuildContext context) {
    final game = this.game;
    // Tempatnya tetap ada selama datanya belum terbaca.
    if (game == null) return const SizedBox.expand();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Expanded(
          child: FittedBox(
            fit: BoxFit.scaleDown,
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 16),
              child: Column(
                children: [
                  SizedBox(
                    width: 360,
                    child: CharacterTitle(game.profile, scale: 1.5),
                  ),
                  if (titled) ...const [SizedBox(height: 12), EggTitle()],
                  const SizedBox(height: 26),
                  SizedBox(width: 530, child: CharacterStats(game)),
                ],
              ),
            ),
          ),
        ),
        DailyQuestPanel(done: game.doneToday, gap: 18),
      ],
    );
  }
}

/// Baris menu Pengaturan.
class _SettingsList extends ConsumerWidget {
  const _SettingsList({required this.onOpen, this.wide = false});

  final ValueChanged<SettingsPage> onOpen;

  /// Barisnya lebih tinggi, dan keterangannya di bawah namanya.
  final bool wide;

  /// Semua petunjuk akan muncul lagi, masing-masing di tempatnya.
  Future<void> _replayHints(BuildContext context, WidgetRef ref) async {
    final messenger = ScaffoldMessenger.of(context);
    final text = AppLocalizations.of(context).hintsReplayed;
    await (await ref.read(hintRepositoryProvider.future)).replay();
    messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(text)));
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final c = context.relic;
    final game = ref.watch(gameStateProvider);
    final questClass = game?.profile.questClass;
    final categories = ref.watch(categoriesProvider).value;
    final sync = switch (ref.watch(syncStateProvider)) {
      AsyncData(:final value) => value,
      _ => null,
    };

    Widget row(SettingsPage page) {
      final (badge, title, value) = switch (page) {
        SettingsPage.questClass => (
          RelicBadge.symbol(
            ClassSymbol(questClass ?? QuestClass.warrior, size: 16),
          ),
          l10n.chooseClass,
          questClass?.label ??
              ((game?.classUnlocked ?? false)
                  ? classLabelOf(null)
                  : l10n.classAtLevel(classLevel)),
        ),
        SettingsPage.categories => (
          const RelicBadge.icon(Icons.sell_outlined),
          l10n.categoriesTitle,
          categories == null ? null : l10n.categoryCount(categories.length),
        ),
        SettingsPage.appearance => (
          const RelicBadge.icon(Icons.contrast),
          l10n.appearance,
          themeLabel(ref.watch(themeChoiceProvider), l10n),
        ),
        SettingsPage.account => (
          const RelicBadge.icon(Icons.sync),
          l10n.accountAndSync,
          switch (sync) {
            SyncState(offline: true) => l10n.offline,
            SyncState(online: true, pending: 0) => l10n.syncSaved,
            _ => l10n.syncing,
          },
        ),
        SettingsPage.about => (
          const RelicBadge.icon(Icons.info_outline),
          l10n.aboutApp,
          l10n.versionLabel(AppConfig.version),
        ),
      };
      return SettingsRow(
        badge: badge,
        title: title,
        value: value,
        below: wide,
        end: Icons.chevron_right,
        onTap: () => onOpen(page),
      );
    }

    // Pengingat hanya ada di Android.
    final reminders = ref.watch(reminderServiceProvider) == null
        ? null
        : ref
              .watch(reminderSettingsProvider)
              .values
              .where((time) => time.on)
              .length;
    final divider = Divider(
      height: wide ? 41 : 1,
      indent: 46,
      color: c.divider,
    );
    return Column(
      children: [
        for (final (i, page) in SettingsPage.values.indexed) ...[
          if (i > 0) divider,
          row(page),
          if (page == SettingsPage.appearance && reminders != null) ...[
            divider,
            SettingsRow(
              badge: const RelicBadge.icon(Icons.notifications_none),
              title: l10n.notifications,
              value: reminders == 0
                  ? l10n.notificationsOff
                  : l10n.notificationsOnCount(reminders),
              below: wide,
              end: Icons.chevron_right,
              onTap: () => showReminderSettings(context),
            ),
          ],
          // Di antara Tampilan dan Akun, setelah Notifikasi di Android.
          if (page == SettingsPage.appearance) ...[
            divider,
            SettingsRow(
              badge: const RelicBadge.icon(Icons.lightbulb_outline),
              title: l10n.hintsRow,
              value: l10n.hintsReplay,
              below: wide,
              end: Icons.chevron_right,
              onTap: () => _replayHints(context, ref),
            ),
          ],
        ],
      ],
    );
  }
}

/// Kotak Pengaturan di komputer. Isinya berganti di tempat, jadi bagian lain
/// halaman tidak bergeser.
class _SettingsBox extends StatefulWidget {
  const _SettingsBox({this.page});

  final SettingsPage? page;

  @override
  State<_SettingsBox> createState() => _SettingsBoxState();
}

class _SettingsBoxState extends State<_SettingsBox> {
  late SettingsPage? _page = widget.page;
  final _picked = ValueNotifier<QuestClass?>(null);

  @override
  void dispose() {
    _picked.dispose();
    super.dispose();
  }

  void _open(SettingsPage page) {
    if (page == SettingsPage.about) {
      context.push('/tentang');
      return;
    }
    _picked.value = null;
    setState(() => _page = page);
  }

  void _back() => widget.page == null
      ? setState(() => _page = null)
      : backToCharacter(context);

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final (title, body, footer) = switch (_page) {
      SettingsPage.questClass => (
        l10n.chooseClass,
        ClassCards(_picked),
        ClassButton(_picked),
      ),
      SettingsPage.categories => (
        l10n.categoriesTitle,
        const CategoryList(compact: true),
        null,
      ),
      SettingsPage.appearance => (
        l10n.appearance,
        const ThemePicker(stacked: true),
        null,
      ),
      SettingsPage.account => (
        l10n.accountAndSync,
        const AccountDetails(boxed: false),
        const SignOutButton(),
      ),
      _ => (
        null,
        _SettingsList(wide: true, onOpen: _open),
        const SignOutButton(),
      ),
    };

    return RelicPanel(
      padding: EdgeInsets.zero,
      child: AnimatedSwitcher(
        duration: MediaQuery.disableAnimationsOf(context)
            ? Duration.zero
            : const Duration(milliseconds: 250),
        switchInCurve: const Interval(0.5, 1, curve: Curves.easeInOut),
        switchOutCurve: const Interval(0.5, 1, curve: Curves.easeInOut),
        child: Column(
          key: ValueKey(_page),
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(22, 18, 22, 0),
              child: title == null
                  ? RelicSectionTitle(l10n.settings)
                  : _BoxTitle(title, onBack: _back),
            ),
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(22, 14, 22, 14),
                child: body,
              ),
            ),
            if (footer != null)
              Padding(
                padding: const EdgeInsets.fromLTRB(22, 4, 22, 14),
                child: footer,
              ),
          ],
        ),
      ),
    );
  }
}

class _BoxTitle extends StatelessWidget {
  const _BoxTitle(this.title, {required this.onBack});

  final String title;
  final VoidCallback onBack;

  @override
  Widget build(BuildContext context) {
    final c = context.relic;
    return Row(
      children: [
        IconButton(
          tooltip: AppLocalizations.of(context).back,
          onPressed: onBack,
          style: IconButton.styleFrom(
            fixedSize: const Size.square(38),
            minimumSize: const Size.square(38),
            foregroundColor: c.accent,
            shape: cutCorners(11),
            side: BorderSide(color: c.gold, width: 1.3),
          ),
          icon: const Icon(Icons.chevron_left, size: 20),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: Semantics(
            header: true,
            child: Text(
              title,
              style: TextStyle(
                fontFamily: titleFont,
                color: c.goldTitle,
                fontSize: 22,
                height: 1.2,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ),
      ],
    );
  }
}
