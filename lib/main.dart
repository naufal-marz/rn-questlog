import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'app.dart';
import 'core/config/app_config.dart';
import 'core/widgets/relic_images.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  // Sekaligus memuat sesi yang tersimpan, supaya pengguna tetap masuk.
  await Supabase.initialize(
    url: AppConfig.supabaseUrl,
    publishableKey: AppConfig.supabasePublishableKey,
  );
  await loadRelicImages();
  runApp(const ProviderScope(child: QuestLogApp()));
}
