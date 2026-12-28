import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

const _channel = MethodChannel('rn_questlog/device');

/// Menyalin [text], lalu memberi kabar lewat Android sendiri.
///
/// Android 13 ke atas sudah menampilkan popup salinnya. Untuk versi di
/// bawahnya, MainActivity memunculkan Toast berisi [message].
Future<void> copyText(String text, {required String message}) async {
  await Clipboard.setData(ClipboardData(text: text));
  if (kIsWeb) return;
  try {
    await _channel.invokeMethod<void>('copied', message);
  } on MissingPluginException {
    // Bukan Android. Teksnya tetap tersalin.
  }
}
