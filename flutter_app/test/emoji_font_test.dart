import 'dart:io';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';

/// Every character in the font's format 12 character map.
Set<int> charsIn(ByteData f) {
  final tables = f.getUint16(4);
  for (var t = 0; t < tables; t++) {
    final rec = 12 + 16 * t;
    if (f.getUint32(rec) != 0x636D6170) continue; // 'cmap'
    final cmap = f.getUint32(rec + 8);
    final chars = <int>{};
    for (var i = 0; i < f.getUint16(cmap + 2); i++) {
      final sub = cmap + f.getUint32(cmap + 4 + 8 * i + 4);
      if (f.getUint16(sub) != 12) continue;
      for (var g = 0; g < f.getUint32(sub + 12); g++) {
        final at = sub + 16 + 12 * g;
        for (var c = f.getUint32(at); c <= f.getUint32(at + 4); c++) {
          chars.add(c);
        }
      }
    }
    return chars;
  }
  return {};
}

void main() {
  test('every emoji in the app is in the bundled font', () {
    final font = charsIn(ByteData.sublistView(File('assets/fonts/MinnuEmoji.ttf').readAsBytesSync()));
    // Plain symbols, drawn as text in the colour around them.
    const symbols = '→−★✓';
    final missing = <String>{};
    for (final f in Directory('lib').listSync(recursive: true).whereType<File>().where((f) => f.path.endsWith('.dart'))) {
      for (final c in f.readAsStringSync().runes) {
        final s = String.fromCharCode(c);
        if (c == 0xFE0F) continue; // invisible: asks for the picture form
        if (c >= 0x2190 && !symbols.contains(s) && !font.contains(c)) missing.add('$s ${f.path}');
      }
    }
    expect(missing, isEmpty, reason: 'run tool/make_emoji_font.py');
  });
}
