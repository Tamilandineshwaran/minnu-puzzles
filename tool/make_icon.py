"""Draws Minnu Puzzles' app icon and Play Store art: the bee Minnu on deep teal
with a faint honeycomb (the icon Dinesh picked on Dec 21).

python3 tool/make_icon.py   -> android mipmaps, store/icon-512.png, store/feature-graphic.png
Needs cairosvg and Pillow. store/art/minnu-*.svg are saved from minnu() in web/app.js;
save them again if Minnu's drawing changes there.
"""
import io, math, os, re
import cairosvg
from PIL import Image, ImageDraw, ImageFont

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
GLOW = (255, 216, 77)


def bee(mood='happy'):
    s = open(os.path.join(ROOT, 'store', 'art', f'minnu-{mood}.svg'), encoding='utf8').read()
    s = re.sub(r'<metadata>.*?</metadata>', '', s, flags=re.S)  # drop provenance data some stores add
    return s[s.index('>', s.index('<svg')) + 1:s.rindex('</svg>')]


def nest(x, y, w, mood='happy'):
    return f'<svg x="{x}" y="{y}" width="{w}" height="{w}" viewBox="0 0 120 120" overflow="visible">{bee(mood)}</svg>'


def honeycomb(w, h, r=46, opacity=.07):
    out, cw = [], r * math.sqrt(3)
    for j in range(int(h / (r * 1.5)) + 2):
        for i in range(int(w / cw) + 2):
            cx, cy = -20 + i * cw + (cw / 2 if j % 2 else 0), -10 + j * r * 1.5
            pts = ' '.join(f'{cx + r * math.cos(math.radians(60 * k + 30)):.1f},{cy + r * math.sin(math.radians(60 * k + 30)):.1f}' for k in range(6))
            out.append(f'<polygon points="{pts}" fill="none" stroke="#ffffff" stroke-opacity="{opacity}" stroke-width="3"/>')
    return ''.join(out)


def scene(w, h, bee_x, bee_y, bee_w, halo):
    hx, hy, hr = halo
    return f'''<svg xmlns="http://www.w3.org/2000/svg" width="{w}" height="{h}" viewBox="0 0 {w} {h}">
<defs><radialGradient id="bg" cx="{hx / w:.3f}" cy="{(hy - 30) / h:.3f}" r="0.9"><stop offset="0" stop-color="#17a399"/><stop offset=".6" stop-color="#0b6e69"/><stop offset="1" stop-color="#053f3c"/></radialGradient>
<radialGradient id="halo"><stop offset="0" stop-color="#ffe680" stop-opacity=".55"/><stop offset="1" stop-color="#ffe680" stop-opacity="0"/></radialGradient></defs>
<rect width="{w}" height="{h}" fill="url(#bg)"/>{honeycomb(w, h)}
<circle cx="{hx}" cy="{hy}" r="{hr}" fill="url(#halo)"/>{nest(bee_x, bee_y, bee_w)}</svg>'''


def render(svg, w, h):
    return Image.open(io.BytesIO(cairosvg.svg2png(bytestring=svg.encode(), output_width=w, output_height=h))).convert('RGBA')


def icon(px):
    return render(scene(512, 512, 36, 30, 440, (256, 270, 210)), px, px)


def main():
    res = os.path.join(ROOT, 'flutter_app', 'android', 'app', 'src', 'main', 'res')
    big = icon(1024)
    for folder, px in {'mdpi': 48, 'hdpi': 72, 'xhdpi': 96, 'xxhdpi': 144, 'xxxhdpi': 192}.items():
        big.resize((px, px), Image.LANCZOS).save(os.path.join(res, f'mipmap-{folder}', 'ic_launcher.png'))
    store = os.path.join(ROOT, 'store')
    big.resize((512, 512), Image.LANCZOS).convert('RGB').save(os.path.join(store, 'icon-512.png'))  # Play rounds the corners
    fg = render(scene(1024, 500, 40, 20, 460, (270, 270, 230)), 1024, 500)
    d = ImageDraw.Draw(fg)
    font_paths = ['/usr/share/fonts/truetype/dejavu/DejaVuSans-Bold.ttf', '/System/Library/Fonts/Supplemental/Arial Bold.ttf']
    font = next((ImageFont.truetype(p, 76) for p in font_paths if os.path.exists(p)), ImageFont.load_default())
    small = next((ImageFont.truetype(p, 30) for p in font_paths if os.path.exists(p)), ImageFont.load_default())
    d.text((540, 150), 'Minnu', font=font, fill=GLOW + (255,))
    d.text((540, 235), 'Puzzles', font=font, fill=(255, 255, 255, 255))
    for line, y in (('Think and play', 330), ('in Tamil & English', 372)):
        d.text((544, y), line, font=small, fill=(255, 233, 168, 255))
    fg.convert('RGB').save(os.path.join(store, 'feature-graphic.png'))


if __name__ == '__main__':
    main()
