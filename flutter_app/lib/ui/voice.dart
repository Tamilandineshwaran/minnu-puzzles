import 'package:flutter_tts/flutter_tts.dart';

/// Reads questions aloud with the phone's own text-to-speech voice.
/// Tamil needs the phone's Google voice data for Tamil; it works offline once installed.
class Voice {
  static bool enabled = true; // tests switch this off: no speech plugin there
  static FlutterTts? _tts;
  static String? _lang;

  static String _code(bool english) => english ? 'en-IN' : 'ta-IN';

  /// Whether the phone can speak this language. Asked afresh every time, as a
  /// grown-up may have just installed the voice.
  static Future<bool> available({required bool english}) async {
    if (!enabled) return true;
    try {
      return await (_tts ??= FlutterTts()).isLanguageAvailable(_code(english)) == true;
    } catch (_) {
      return false;
    }
  }

  /// Returns false when the phone has no voice for the language. It then stays
  /// quiet, rather than reading Tamil with another language's voice.
  static Future<bool> say(String text, {required bool english, required bool on}) async {
    if (!enabled || !on || text.isEmpty) return true;
    try {
      final tts = _tts ??= FlutterTts();
      final lang = _code(english);
      if (_lang != lang) {
        if (!await available(english: english)) {
          await tts.stop();
          return false;
        }
        await tts.setLanguage(lang);
        await tts.setSpeechRate(.45);
        _lang = lang;
      }
      await tts.stop();
      await tts.speak(text);
      return true;
    } catch (_) {
      return false;
    }
  }

  static Future<void> stop() async {
    if (!enabled) return;
    try {
      await _tts?.stop();
    } catch (_) {}
  }
}
