import 'package:flutter_tts/flutter_tts.dart';

/// Reads questions aloud with the phone's own text-to-speech voice.
/// Tamil needs the phone's Google voice data for Tamil; it works offline once installed.
class Voice {
  static bool enabled = true; // tests switch this off: no speech plugin there
  static FlutterTts? _tts;
  static String? _lang;

  static Future<void> say(String text, {required bool english, required bool on}) async {
    if (!enabled || !on || text.isEmpty) return;
    try {
      final tts = _tts ??= FlutterTts();
      final lang = english ? 'en-IN' : 'ta-IN';
      if (_lang != lang) {
        await tts.setLanguage(lang);
        await tts.setSpeechRate(.45);
        _lang = lang;
      }
      await tts.stop();
      await tts.speak(text);
    } catch (_) {
      // no voice for this language on the phone: stay quiet
    }
  }

  static Future<void> stop() async {
    if (!enabled) return;
    try {
      await _tts?.stop();
    } catch (_) {}
  }
}
