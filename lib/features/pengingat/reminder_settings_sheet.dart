import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/l10n/app_localizations.dart';
import '../../core/theme/app_theme.dart';
import '../../core/theme/relic_colors.dart';
import '../../core/widgets/relic_shapes.dart';
import '../../core/widgets/relic_sheet.dart';
import '../karakter/settings_parts.dart';
import 'reminder_parts.dart';
import 'reminder_plan.dart';
import 'reminder_service.dart';
import 'reminder_state.dart';

/// Layar 17-4 Notifikasi sebagai lembar bawah.
Future<void> showReminderSettings(BuildContext context) =>
    showRelicSheet<void>(context, builder: (_) => const ReminderSheet());

class ReminderSheet extends ConsumerStatefulWidget {
  const ReminderSheet({super.key});

  @override
  ConsumerState<ReminderSheet> createState() => _ReminderSheetState();
}

class _ReminderSheetState extends ConsumerState<ReminderSheet>
    with WidgetsBindingObserver {
  /// Kosong selama izinnya belum diperiksa.
  bool? _allowed;

  /// Sudah diminta tetapi tetap mati, jadi perlu lewat pengaturan HP.
  var _blocked = false;
  var _busy = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _check();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  /// Izinnya mungkin baru diubah di pengaturan HP.
  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) _check();
  }

  Future<void> _check() async {
    final allowed = await ref.read(reminderServiceProvider)?.allowed() ?? false;
    if (!mounted) return;
    setState(() {
      _allowed = allowed;
      if (allowed) _blocked = false;
    });
  }

  Future<void> _switch(ReminderKind kind, bool on) async {
    final settings = ref.read(reminderSettingsProvider.notifier);
    if (!on) return settings.change(kind, on: false);
    if (_busy) return;
    _busy = true;
    try {
      var allowed = _allowed ?? false;
      if (!allowed) {
        final wasOn = {
          for (final MapEntry(:key, :value)
              in ref.read(reminderSettingsProvider).entries)
            if (value.on) key,
        };
        allowed =
            await ref.read(reminderServiceProvider)?.requestPermission() ??
            false;
        if (!mounted) return;
        // Sakelar lain yang tampak mati selama tanpa izin tetap mati.
        if (allowed) {
          for (final other in wasOn) {
            if (other != kind) settings.change(other, on: false);
          }
        }
        setState(() {
          _allowed = allowed;
          _blocked = !allowed;
        });
      }
      if (allowed) settings.change(kind, on: true);
    } finally {
      _busy = false;
    }
  }

  Future<void> _pick(ReminderKind kind, ReminderTime time) async {
    final picked = await showTimePicker(
      context: context,
      initialTime: TimeOfDay(hour: time.hour, minute: time.minute),
      // Tanpa ini, sebagian warnanya ungu bawaan, bukan warna aplikasi.
      builder: (context, child) {
        final theme = Theme.of(context);
        final c = context.relic;
        return Theme(
          data: theme.copyWith(
            colorScheme: theme.colorScheme.copyWith(
              primaryContainer: c.glow,
              onPrimaryContainer: c.accent,
              tertiaryContainer: c.glow,
              onTertiaryContainer: c.accent,
              surfaceContainerHigh: c.panel,
              surfaceContainerHighest: c.background,
            ),
          ),
          child: child!,
        );
      },
    );
    if (picked == null || !mounted) return;
    ref
        .read(reminderSettingsProvider.notifier)
        .change(kind, minutes: picked.hour * 60 + picked.minute);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final c = context.relic;
    final settings = ref.watch(reminderSettingsProvider);
    final allowed = _allowed ?? false;
    final blocked =
        _blocked || _allowed == false && settings.values.any((time) => time.on);
    final note = TextStyle(color: c.textSecondary, fontSize: 14, height: 1.45);
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SheetTitle(l10n.notifications),
        const SizedBox(height: 8),
        for (final kind in ReminderKind.values) ...[
          if (kind.index > 0) Divider(height: 1, color: c.divider),
          _SettingRow(
            kind: kind,
            time: settings[kind]!,
            on: allowed && settings[kind]!.on,
            onSwitch: (on) => _switch(kind, on),
            onPick: () => _pick(kind, settings[kind]!),
          ),
        ],
        const SizedBox(height: 10),
        Divider(height: 1, color: c.goldPale),
        const SizedBox(height: 16),
        if (blocked) ...[
          Semantics(
            liveRegion: true,
            child: Text(
              l10n.notificationsBlocked,
              textAlign: TextAlign.center,
              style: note.copyWith(color: c.danger),
            ),
          ),
          Center(
            child: TextButton(
              onPressed: () =>
                  ref.read(reminderServiceProvider)?.openSettings(),
              style: TextButton.styleFrom(minimumSize: const Size(96, 48)),
              child: Text(
                l10n.openPhoneSettings,
                style: const TextStyle(
                  fontFamily: bodyFont,
                  fontSize: 15,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ),
        ],
        Text(
          '${l10n.notificationsHint}\n${l10n.notificationsLocal}',
          textAlign: TextAlign.center,
          style: note,
        ),
      ],
    );
  }
}

class _SettingRow extends StatelessWidget {
  const _SettingRow({
    required this.kind,
    required this.time,
    required this.on,
    required this.onSwitch,
    required this.onPick,
  });

  final ReminderKind kind;
  final ReminderTime time;
  final bool on;
  final ValueChanged<bool> onSwitch;
  final VoidCallback onPick;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final c = context.relic;
    final name = reminderName(kind, l10n);
    final clock = reminderClock(context, time);
    final info = switch (kind) {
      ReminderKind.plan => l10n.reminderDaily,
      ReminderKind.quest => l10n.reminderIfNotDone,
      ReminderKind.review => l10n.reminderEverySunday,
    };
    return ConstrainedBox(
      constraints: const BoxConstraints(minHeight: 87),
      child: Row(
        children: [
          ReminderIcon(kind),
          const SizedBox(width: 10),
          Expanded(
            child: MergeSemantics(
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 8),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      name,
                      style: TextStyle(
                        color: c.text,
                        fontSize: 17,
                        height: 1.25,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      info,
                      style: TextStyle(
                        color: c.textSecondary,
                        fontSize: 13.5,
                        height: 1.25,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
          const SizedBox(width: 6),
          Semantics(
            button: true,
            label: '${l10n.changeTimeOf(name)}, $clock',
            excludeSemantics: true,
            onTap: onPick,
            child: InkWell(
              onTap: onPick,
              child: ConstrainedBox(
                constraints: const BoxConstraints(minHeight: 48, minWidth: 60),
                child: Center(
                  widthFactor: 1,
                  child: Container(
                    constraints: const BoxConstraints(
                      minHeight: 30,
                      minWidth: 60,
                    ),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 4,
                    ),
                    decoration: ShapeDecoration(
                      color: c.panel,
                      shape: cutCorners(8, color: c.gold, width: 1.2),
                    ),
                    child: Text(
                      clock,
                      textAlign: TextAlign.center,
                      // Dibatasi supaya nama pengingatnya tetap terbaca.
                      textScaler: MediaQuery.textScalerOf(context)
                          .clamp(maxScaleFactor: 1.4),
                      style: TextStyle(
                        color: c.accent,
                        fontSize: 15,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(width: 8),
          Semantics(
            container: true,
            toggled: on,
            label: name,
            excludeSemantics: true,
            onTap: () => onSwitch(!on),
            child: InkWell(
              onTap: () => onSwitch(!on),
              child: SizedBox(
                width: 52,
                height: 48,
                child: Center(
                  child: AnimatedContainer(
                    duration: MediaQuery.disableAnimationsOf(context)
                        ? Duration.zero
                        : const Duration(milliseconds: 180),
                    width: 48,
                    height: 26,
                    padding: const EdgeInsets.all(3),
                    alignment: on
                        ? Alignment.centerRight
                        : Alignment.centerLeft,
                    decoration: ShapeDecoration(
                      color: on ? c.button : c.divider,
                      shape: cutCorners(8, color: c.gold, width: 1.2),
                    ),
                    child: DecoratedBox(
                      decoration: ShapeDecoration(
                        color: c.panel,
                        shape: cutCorners(6, color: c.gold, width: 1),
                      ),
                      child: const SizedBox.square(dimension: 20),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
