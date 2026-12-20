import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter_tts/flutter_tts.dart';

/// Singleton voice guidance coach with cooldown control, text captions, and safe fallbacks.
class VoiceCoachService {
  static final VoiceCoachService _instance = VoiceCoachService._internal();
  factory VoiceCoachService() => _instance;

  FlutterTts? _flutterTts;
  bool _isInitialized = false;
  bool _isMuted = false;
  String _lastSpokenPrompt = '';
  DateTime? _lastSpokenTime;

  /// Cooldown between prompts to prevent repetitive/overlapping audio.
  final Duration cooldown = const Duration(seconds: 4);

  /// Notifier for real-time visual subtitles/captions
  final ValueNotifier<String> currentSubtitleNotifier = ValueNotifier<String>(
    '',
  );

  bool get isMuted => _isMuted;
  String get lastSpokenPrompt => _lastSpokenPrompt;

  VoiceCoachService._internal() {
    _initTts();
  }

  Future<void> _initTts() async {
    try {
      _flutterTts = FlutterTts();
      await _flutterTts?.setLanguage('en-US');
      await _flutterTts?.setSpeechRate(
        0.48,
      ); // Gentle, slow pace for older adults
      await _flutterTts?.setVolume(1.0);
      await _flutterTts?.setPitch(1.0);

      _flutterTts?.setErrorHandler((msg) {
        debugPrint('VoiceCoachService TTS error: $msg');
      });

      _isInitialized = true;
    } catch (e) {
      debugPrint('VoiceCoachService initialization fallback: $e');
      _isInitialized = false;
    }
  }

  void toggleMute() {
    _isMuted = !_isMuted;
    if (_isMuted) {
      stop();
    }
  }

  void setMuted(bool muted) {
    _isMuted = muted;
    if (_isMuted) {
      stop();
    }
  }

  /// Speak a guidance cue if cooldown permits and not muted.
  Future<void> speak(String message, {bool force = false}) async {
    final now = DateTime.now();

    // Respect cooldown unless forced
    if (!force && _lastSpokenTime != null) {
      if (now.difference(_lastSpokenTime!) < cooldown) {
        return;
      }
      if (_lastSpokenPrompt == message &&
          now.difference(_lastSpokenTime!) < const Duration(seconds: 8)) {
        return;
      }
    }

    _lastSpokenPrompt = message;
    _lastSpokenTime = now;
    currentSubtitleNotifier.value = message;

    if (_isMuted) return;

    try {
      if (!_isInitialized) {
        await _initTts();
      }
      await _flutterTts?.stop();
      await _flutterTts?.speak(message);
    } catch (e) {
      debugPrint('VoiceCoachService speak suppressed: $e');
    }
  }

  /// Replay the last spoken instruction.
  Future<void> replayLast() async {
    if (_lastSpokenPrompt.isNotEmpty) {
      await speak(_lastSpokenPrompt, force: true);
    }
  }

  /// Stop any active speech.
  Future<void> stop() async {
    try {
      await _flutterTts?.stop();
    } catch (_) {}
  }
}
