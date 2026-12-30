import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'core/l10n/app_localizations.dart';
import 'core/navigation/router.dart';
import 'core/theme/app_theme.dart';
import 'core/theme/theme_choice.dart';
import 'core/widgets/relic_sheet.dart';
import 'features/easter_egg/egg_host.dart';
import 'features/karakter/level_up.dart';
import 'features/pengingat/reminder_host.dart';
import 'features/petunjuk/hint_host.dart';

class QuestLogApp extends ConsumerWidget {
  const QuestLogApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final noAnimation = WidgetsBinding
        .instance
        .platformDispatcher
        .accessibilityFeatures
        .disableAnimations;

    return MaterialApp.router(
      title: 'RN Quest Log',
      debugShowCheckedModeBanner: false,
      theme: buildAppTheme(Brightness.light),
      darkTheme: buildAppTheme(Brightness.dark),
      themeMode: ref.watch(themeChoiceProvider),
      themeAnimationDuration: noAnimation
          ? Duration.zero
          : const Duration(milliseconds: 400),
      themeAnimationCurve: Curves.easeInOut,
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      // Layar tanpa header cat air (Masuk, Daftar) butuh ikon bilah status
      // yang kontras dengan latarnya. Layar berheader menimpa nilai ini.
      builder: (context, child) => AnnotatedRegion<SystemUiOverlayStyle>(
        value: Theme.of(context).brightness == Brightness.dark
            ? SystemUiOverlayStyle.light
            : SystemUiOverlayStyle.dark,
        child: ReminderHost(
          child: LevelUpWatcher(
            child: HintHost(
              child: EggHost(child: SidePanelDismisser(child: child!)),
            ),
          ),
        ),
      ),
      routerConfig: ref.watch(routerProvider),
    );
  }
}
