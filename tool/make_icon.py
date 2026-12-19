"""Draws Minnu Puzzles' app icon and Play Store art with Pillow (no outside images).

python3 tool/make_icon.py   -> android mipmaps, store/icon-512.png, store/feature-graphic.png
"""
import math, os, random
from PIL import Image, ImageDraw, ImageFilter, ImageFont

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
SEA, SEA_DARK, GLOW = (11, 110, 105), (8, 90, 86), (255, 216, 77)


def minnu(size):
    """Minnu on a transparent square, drawn at 4x and scaled down for smooth edges."""
    S = size * 4
    k = S / 140  # 120-unit drawing with a 10-unit margin so the glow is never cut off
    img = Image.new('RGBA', (S, S), (0, 0, 0, 0))
    glow = Image.new('RGBA', (S, S), (0, 0, 0, 0))
    ImageDraw.Draw(glow).ellipse([(60 - 34) * k, (88 - 34) * k, (60 + 34) * k, (88 + 34) * k], fill=(255, 216, 77, 170))
    img = Image.alpha_composite(img, glow.filter(ImageFilter.GaussianBlur(6 * k)))
    for side in (-1, 1):  # wings
        w = Image.new('RGBA', (S, S), (0, 0, 0, 0))
        d = ImageDraw.Draw(w)
        cx, cy = (60 + 26 * side) * k, 48 * k
        d.ellipse([cx - 20 * k, cy - 13 * k, cx + 20 * k, cy + 13 * k], fill=(217, 244, 255, 255), outline=(124, 198, 230, 255), width=int(2 * k))
        img = Image.alpha_composite(img, w.rotate(-side * 25, center=(cx, cy), resample=Image.BICUBIC))
    d = ImageDraw.Draw(img)
    d.ellipse([40 * k, 64 * k, 80 * k, 108 * k], fill=(255, 230, 128, 255), outline=(226, 164, 0, 255), width=int(3 * k))
    d.line([44 * k, 80 * k, 76 * k, 80 * k], fill=(226, 164, 0, 255), width=int(3 * k))
    d.line([43 * k, 90 * k, 77 * k, 90 * k], fill=(226, 164, 0, 255), width=int(3 * k))
    for sx, ex in ((50, 36), (70, 84)):  # antennae as short curves
        pts = [((sx + (ex - sx) * t + (-6 if ex < sx else 6) * math.sin(math.pi * t) * 0) * k, (36 - 20 * math.sin(math.pi / 2 * t)) * k) for t in [i / 12 for i in range(13)]]
        d.line(pts, fill=(58, 42, 0, 255), width=int(3 * k), joint='curve')
        d.ellipse([(ex - 5) * k, 11 * k, (ex + 5) * k, 21 * k], fill=GLOW + (255,))
    d.ellipse([38 * k, 34 * k, 82 * k, 78 * k], fill=(255, 138, 92, 255), outline=(201, 74, 47, 255), width=int(3 * k))
    for x in (52, 68):
        d.ellipse([(x - 6) * k, 47 * k, (x + 6) * k, 59 * k], fill=(255, 255, 255, 255))
        d.ellipse([(x + 1 - 3.4) * k, (54 - 3.4) * k, (x + 1 + 3.4) * k, (54 + 3.4) * k], fill=(29, 43, 42, 255))
    for x in (45, 75):
        d.ellipse([(x - 3) * k, 59 * k, (x + 3) * k, 65 * k], fill=(255, 92, 138, 150))
    d.arc([52 * k, 56 * k, 68 * k, 70 * k], 20, 160, fill=(58, 42, 0, 255), width=int(3 * k))
    framed = Image.new('RGBA', (S, S), (0, 0, 0, 0))
    framed.alpha_composite(img, (int(10 * k), int(10 * k)))
    return framed.resize((size, size), Image.LANCZOS)


def background(w, h, rounded=0):
    bg = Image.new('RGBA', (w, h), SEA + (255,))
    d = ImageDraw.Draw(bg)
    for y in range(h):  # soft top-to-bottom gradient
        t = y / max(1, h - 1)
        c = tuple(int(SEA[i] * (1 - t) + SEA_DARK[i] * t) for i in range(3))
        d.line([0, y, w, y], fill=c + (255,))
    rnd = random.Random(7)
    for _ in range(int(w * h / 9000)):  # little sparkles
        x, y, r = rnd.randrange(w), rnd.randrange(h), rnd.choice([1, 1, 2, 3]) * max(1, w // 512)
        d.ellipse([x - r, y - r, x + r, y + r], fill=(255, 233, 168, rnd.randrange(90, 200)))
    if rounded:
        mask = Image.new('L', (w, h), 0)
        ImageDraw.Draw(mask).rounded_rectangle([0, 0, w - 1, h - 1], radius=rounded, fill=255)
        bg.putalpha(mask)
    return bg


def icon(size, rounded=True):
    bg = background(size, size, rounded=int(size * 0.22) if rounded else 0)
    m = minnu(int(size * 0.96))
    bg.alpha_composite(m, (int(size * 0.02), int(size * 0.0)))
    return bg


def main():
    res = os.path.join(ROOT, 'flutter_app', 'android', 'app', 'src', 'main', 'res')
    for folder, px in {'mdpi': 48, 'hdpi': 72, 'xhdpi': 96, 'xxhdpi': 144, 'xxxhdpi': 192}.items():
        icon(px * 4).resize((px, px), Image.LANCZOS).save(os.path.join(res, f'mipmap-{folder}', 'ic_launcher.png'))
    store = os.path.join(ROOT, 'store')
    os.makedirs(store, exist_ok=True)
    icon(512, rounded=False).convert('RGB').save(os.path.join(store, 'icon-512.png'))  # Play rounds the corners itself
    fg = background(1024, 500)
    fg.alpha_composite(minnu(480), (40, 0))
    d = ImageDraw.Draw(fg)
    font_paths = ['/usr/share/fonts/truetype/dejavu/DejaVuSans-Bold.ttf']
    font = next((ImageFont.truetype(p, 76) for p in font_paths if os.path.exists(p)), ImageFont.load_default())
    small = next((ImageFont.truetype(p, 30) for p in font_paths if os.path.exists(p)), ImageFont.load_default())
    d.text((520, 150), 'Minnu', font=font, fill=GLOW + (255,))
    d.text((520, 235), 'Puzzles', font=font, fill=(255, 255, 255, 255))
    for line, y in (('Think and play', 330), ('in Tamil & English', 372)):
        d.text((524, y), line, font=small, fill=(255, 233, 168, 255))
    fg.convert('RGB').save(os.path.join(store, 'feature-graphic.png'))


if __name__ == '__main__':
    main()
