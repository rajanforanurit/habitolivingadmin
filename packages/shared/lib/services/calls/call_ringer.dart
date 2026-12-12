import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_ringtone_player/flutter_ringtone_player.dart';

/// Rings inside the app while an incoming call is on screen and the app is in
/// front (Android). Plays the phone's default ringtone on the ring stream, so
/// it follows the ringer volume and silent mode like any phone call.
///
/// When the app is in the background or closed, or on iOS, the native call
/// screen (NativeCallUi) rings instead.
class CallRinger {
  CallRinger._();
  static final CallRinger instance = CallRinger._();

  final FlutterRingtonePlayer _player = FlutterRingtonePlayer();
  bool _ringing = false;
  Timer? _buzz;

  bool get isRinging => _ringing;

  Future<void> start() async {
    if (_ringing) return;
    _ringing = true;
    try {
      await _player.playRingtone(looping: true, asAlarm: false);
    } catch (e) {
      debugPrint('[call] ringtone failed: $e');
    }
    // Short vibration pulses alongside the ringtone.
    unawaited(HapticFeedback.vibrate());
    _buzz?.cancel();
    _buzz = Timer.periodic(const Duration(milliseconds: 1800), (_) {
      if (_ringing) unawaited(HapticFeedback.vibrate());
    });
  }

  Future<void> stop() async {
    _buzz?.cancel();
    _buzz = null;
    if (!_ringing) return;
    _ringing = false;
    try {
      await _player.stop();
    } catch (_) {}
  }
}
