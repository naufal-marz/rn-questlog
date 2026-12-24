import 'dart:js_interop';

@JS('questLogLoading')
external JSNumber? get _progress;

/// Sampai mana garis loading di web/index.html, 0 sampai 1.
double get pageLoadingProgress => _progress?.toDartDouble ?? 0;
