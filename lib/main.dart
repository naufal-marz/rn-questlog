import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'app.dart';
import 'core/config/app_config.dart';
import 'core/device/device_preferences.dart';
import 'core/widgets/relic_images.dart';
import 'features/karakter/tentang_screen.dart';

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
      overrides: [devicePreferencesProvider.overrideWithValue(preferences)],
      child: const QuestLogApp(),
    ),
  );
}
