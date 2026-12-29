import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'app.dart';
import 'core/config/app_config.dart';
import 'core/device/device_preferences.dart';
import 'core/widgets/relic_images.dart';
import 'features/easter_egg/egg_state.dart';
import 'features/karakter/tentang_screen.dart';
import 'features/pengingat/reminder_service.dart';
// Web memakai versi kosongnya, jadi paket notifikasinya tidak ikut.
import 'features/pengingat/reminder_service_android.dart'
    if (dart.library.js_interop) 'features/pengingat/reminder_service_web.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  // Sekaligus memuat sesi yang tersimpan, supaya pengguna tetap masuk.
  await Supabase.initialize(
    url: AppConfig.supabaseUrl,
    publishableKey: AppConfig.supabasePublishableKey,
  );
  registerFontLicences();
  await loadRelicImages();
  final preferences = await DevicePreferences.open();
  runApp(
    ProviderScope(
      overrides: [
        devicePreferencesProvider.overrideWithValue(preferences),
        reminderServiceProvider.overrideWithValue(createReminderService()),
        eggRandomProvider.overrideWithValue(Random()),
      ],
      child: const QuestLogApp(),
    ),
  );
}
