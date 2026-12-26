import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

final scanFeedbackProvider = Provider<ScanFeedback>((ref) => const ScanFeedback());

/// Beep and vibration after each read, so whoever scans knows it counted
/// without looking at the screen. The tones are Android's own
/// (MainActivity.kt).
class ScanFeedback {
  const ScanFeedback();

  static const _channel = MethodChannel('pe.navexpress.app/feedback');

  void succeeded() => _play('success');

  void failed() => _play('error');

  // A phone without sound must not stop the scan.
  void _play(String tone) => unawaited(_channel.invokeMethod<void>(tone).catchError((Object _) {}));
}
