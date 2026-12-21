"""Draws three app-icon options around the bee Minnu (needs cairosvg and Pillow).

python3 tool/make_icon_options.py BEE_SVG_DIR OUT_DIR
BEE_SVG_DIR holds bee_happy.svg and bee_cheer.svg, saved from minnu() in web/app.js.
"""
import os, sys
ART, OUT = sys.argv[1], sys.argv[2]
os.makedirs(OUT, exist_ok=True)
import re, cairosvg
from PIL import Image
def bee(m):
    s=open(os.path.join(ART, f'bee_{m}.svg')).read()
    inner=s[s.index('>',s.index('<svg'))+1:s.rindex('</svg>')]
    return inner
def nest(m,x,y,w):
    return f'<svg x="{x}" y="{y}" width="{w}" height="{w}" viewBox="0 0 120 120" overflow="visible">{bee(m)}</svg>'
def hexpts(cx,cy,r,rot=0):
    import math
    return ' '.join(f'{cx+r*math.cos(math.radians(60*i+rot)):.1f},{cy+r*math.sin(math.radians(60*i+rot)):.1f}' for i in range(6))
def honey(cx0,cy0,r,cols,rows,op,stroke):
    import math
    out=[]
    w=r*math.sqrt(3)
    for j in range(rows):
        for i in range(cols):
            cx=cx0+i*w+(w/2 if j%2 else 0); cy=cy0+j*r*1.5
            out.append(f'<polygon points="{hexpts(cx,cy,r,30)}" fill="none" stroke="{stroke}" stroke-opacity="{op}" stroke-width="3"/>')
    return ''.join(out)
opts={}
# A: deep teal badge with a soft halo and faint honeycomb
opts['A']=f'''<svg xmlns="http://www.w3.org/2000/svg" width="512" height="512" viewBox="0 0 512 512">
<defs><radialGradient id="bg" cx="50%" cy="42%" r="70%"><stop offset="0" stop-color="#17a399"/><stop offset=".6" stop-color="#0b6e69"/><stop offset="1" stop-color="#053f3c"/></radialGradient>
<radialGradient id="halo"><stop offset="0" stop-color="#ffe680" stop-opacity=".55"/><stop offset="1" stop-color="#ffe680" stop-opacity="0"/></radialGradient></defs>
<rect width="512" height="512" fill="url(#bg)"/>
{honey(-20,-10,46,8,9,.07,'#ffffff')}
<circle cx="256" cy="270" r="210" fill="url(#halo)"/>
{nest('happy',36,30,440)}
</svg>'''
# B: warm sunrise with sparkles, cheering Minnu
opts['B']=f'''<svg xmlns="http://www.w3.org/2000/svg" width="512" height="512" viewBox="0 0 512 512">
<defs><linearGradient id="bg" x1="0" y1="0" x2="0" y2="1"><stop offset="0" stop-color="#6a3fd1"/><stop offset=".55" stop-color="#ff6f61"/><stop offset="1" stop-color="#ffb547"/></linearGradient>
<radialGradient id="sun" cx="50%" cy="100%" r="60%"><stop offset="0" stop-color="#fff3b0" stop-opacity=".9"/><stop offset="1" stop-color="#fff3b0" stop-opacity="0"/></radialGradient></defs>
<rect width="512" height="512" fill="url(#bg)"/>
<rect width="512" height="512" fill="url(#sun)"/>
<circle cx="90" cy="110" r="5" fill="#fff" opacity=".7"/><circle cx="430" cy="80" r="4" fill="#fff" opacity=".6"/><circle cx="445" cy="400" r="5" fill="#fff" opacity=".5"/><circle cx="70" cy="420" r="3" fill="#fff" opacity=".5"/>
{nest('cheer',36,40,440)}
</svg>'''
# C: golden honeycomb badge on navy
opts['C']=f'''<svg xmlns="http://www.w3.org/2000/svg" width="512" height="512" viewBox="0 0 512 512">
<defs><linearGradient id="bg" x1="0" y1="0" x2="1" y2="1"><stop offset="0" stop-color="#1d2b5c"/><stop offset="1" stop-color="#0c1430"/></linearGradient>
<linearGradient id="gold" x1="0" y1="0" x2="0" y2="1"><stop offset="0" stop-color="#ffe27a"/><stop offset="1" stop-color="#f0a500"/></linearGradient>
<radialGradient id="in" cx="50%" cy="45%" r="60%"><stop offset="0" stop-color="#2b4fa3"/><stop offset="1" stop-color="#16285a"/></radialGradient></defs>
<rect width="512" height="512" fill="url(#bg)"/>
<polygon points="{hexpts(256,262,214,30)}" fill="url(#gold)"/>
<polygon points="{hexpts(256,262,192,30)}" fill="url(#in)"/>
{nest('happy',91,100,330)}
</svg>'''
for k,s in opts.items():
    open(os.path.join(OUT, f'opt{k}.svg'),'w').write(s)
    cairosvg.svg2png(bytestring=s.encode(),write_to=os.path.join(OUT, f'opt{k}.png'),output_width=512,output_height=512)
# side-by-side preview with Play's round-corner mask
from PIL import ImageDraw
W=512; pad=40
sheet=Image.new('RGB',(3*W+4*pad,W+2*pad),(245,245,245))
for i,k in enumerate('ABC'):
    im=Image.open(os.path.join(OUT, f'opt{k}.png')).convert('RGBA')
    m=Image.new('L',(W,W),0); ImageDraw.Draw(m).rounded_rectangle([0,0,W-1,W-1],radius=int(W*0.2),fill=255)
    sheet.paste(im,(pad+i*(W+pad),pad),m)
sheet.save(os.path.join(OUT, 'options.png'))
