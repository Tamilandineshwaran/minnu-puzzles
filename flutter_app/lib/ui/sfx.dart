import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/services.dart';

/// Short bundled sound effects (assets/sounds, made by tool/make_sounds.py).
class Sfx {
  /// Tests switch this off because there is no audio plugin there.
  static bool enabled = true;
  static final Map<String, AudioPlayer> _players = {};

  static Future<void> play(String name, {required bool soundOn}) async {
    if (!soundOn) return;
    if (!enabled) return;
    try {
      final p = _players.putIfAbsent(name, () => AudioPlayer()..setPlayerMode(PlayerMode.lowLatency));
      await p.stop();
      await p.play(AssetSource('sounds/$name.wav'));
    } catch (_) {
      await SystemSound.play(SystemSoundType.click); // fall back quietly
    }
  }

  static void good(bool on) => play('good', soundOn: on);
  static void step(bool on) => play('step', soundOn: on);
  static void oops(bool on) {
    if (on) HapticFeedback.lightImpact();
    play('oops', soundOn: on);
  }

  static void combo(bool on) => play('combo', soundOn: on);
  static void win(bool on) => play('win', soundOn: on);
  static void sticker(bool on) => play('sticker', soundOn: on);
}
