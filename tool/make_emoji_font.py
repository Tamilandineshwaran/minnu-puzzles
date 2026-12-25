"""Builds flutter_app/assets/fonts/MinnuEmoji.ttf: Noto Color Emoji (OFL 1.1),
cut down to the emoji the app shows, so every phone draws the same pictures.
Run it again after adding an emoji; test/emoji_font_test.dart notices a missing one.

Source: the "emoji" 400 .woff file of the @fontsource/noto-color-emoji npm package.
Needs: pip install fonttools
Run from the repo root: python3 tool/make_emoji_font.py <noto-color-emoji-emoji-400-normal.woff>
"""
import glob
import sys

from fontTools import subset
from fontTools.ttLib import TTFont

text = set()
for path in glob.glob('flutter_app/lib/**/*.dart', recursive=True):
    with open(path, encoding='utf-8') as f:
        text |= {c for c in f.read() if ord(c) >= 0x2190}

font = TTFont(sys.argv[1])
if 'SVG ' in font:
    del font['SVG ']  # Flutter draws the COLR pictures
options = subset.Options()
options.layout_features = ['*']
options.name_IDs = ['*']
options.notdef_outline = True
sub = subset.Subsetter(options)
sub.populate(unicodes=[ord(c) for c in text])
sub.subset(font)
font.flavor = None
font.save('flutter_app/assets/fonts/MinnuEmoji.ttf')
print('not in the emoji font:', ' '.join(sorted(c for c in text if ord(c) not in font.getBestCmap())))
