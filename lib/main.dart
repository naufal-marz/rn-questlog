import 'dart:math';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'app.dart';
import 'core/config/app_config.dart';
import 'core/device/device_preferences.dart';
import 'core/theme/theme_choice.dart';
import 'core/widgets/relic_images.dart';
import 'features/awal/first_open.dart';
import 'features/awal/splash.dart';
import 'features/easter_egg/egg_state.dart';
import 'features/karakter/tentang_screen.dart';
import 'features/pengingat/reminder_service.dart';
// Web memakai versi kosongnya, jadi paket notifikasinya tidak ikut.
import 'features/pengingat/reminder_service_android.dart'
    if (dart.library.js_interop) 'features/pengingat/reminder_service_web.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  registerFontLicences();
  final preferences = await DevicePreferences.open();
  await loadRelicImages();
  runApp(
    // Layar pembuka tampil dulu, sisanya disiapkan di belakangnya.
    AppBoot(
      themeMode: savedThemeMode(preferences),
      // Sekaligus memuat sesi yang tersimpan, supaya pengguna tetap masuk.
      start: () => Supabase.initialize(
        url: AppConfig.supabaseUrl,
        publishableKey: AppConfig.supabasePublishableKey,
      ),
      app: () => ProviderScope(
        overrides: [
          devicePreferencesProvider.overrideWithValue(preferences),
          reminderServiceProvider.overrideWithValue(createReminderService()),
          eggRandomProvider.overrideWithValue(Random()),
          introEnabledProvider.overrideWithValue(!kIsWeb),
        ],
        child: const QuestLogApp(),
      ),
    ),
  );
}
