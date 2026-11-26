"""Genera fuentes bitmap para GZDoom (fonts/<nombre>/XXXX.png) desde un TTF.
Cada fuente normal tiene una gemela *glow* (desenfocada) con métricas idénticas."""
import os, sys
from PIL import Image, ImageDraw, ImageFont, ImageFilter

HERE = os.path.dirname(os.path.abspath(__file__))
OUT = os.path.join(HERE, '..', 'mod', 'fonts')

def build(name, ttf, size, pad, blur, kerning, scale=None, upper=False, chars=None, glow=True):
    f = ImageFont.truetype(os.path.join(HERE, ttf), size)
    asc, desc = f.getmetrics()
    H = asc + desc + 2 * pad
    chars = chars or list(range(32, 127))
    variants = ((name, 0), (name + 'glow', blur)) if glow else ((name, 0),)
    for variant, rad in variants:
        d = os.path.join(OUT, variant); os.makedirs(d, exist_ok=True)
        for c in chars:
            ch = chr(c).upper() if upper and chr(c).isalpha() and chr(c).upper() != chr(c) and len(chr(c).upper()) == 1 else chr(c)
            adv = int(round(f.getlength(ch)))
            img = Image.new('RGBA', (max(adv, 1) + 2 * pad, H), (255, 255, 255, 0))
            ImageDraw.Draw(img).text((pad, pad), ch, font=f, fill=(255, 255, 255, 255))
            if rad:
                a = img.getchannel('A').filter(ImageFilter.GaussianBlur(rad))
                a = a.point(lambda v: min(255, int(v * 1.8)))
                img.putalpha(a)
            img.save(os.path.join(d, '%04X.png' % c))
        with open(os.path.join(d, 'font.inf'), 'w') as fi:
            fi.write('Kerning %d\n' % kerning)
            if scale: fi.write('Scale %s\n' % scale)
    print(name, 'H=%d' % H)

LAT1 = list(range(32, 127)) + list(range(160, 256))
build('cybernum',   'Rajdhani-Bold.ttf',   112, 14, 9, -28)
build('cyberlabel', 'Rajdhani-Medium.ttf',  40,  6, 4, -12)
# Menús (escaladas: se dibujan nítidas a resolución real)
build('cybermenu',  'Rajdhani-Bold.ttf',    72,  6, 6, 0, scale=6, upper=True, chars=LAT1)
build('bigupper',   'Rajdhani-Bold.ttf',    72,  6, 0, 0, scale=6, upper=True, chars=LAT1, glow=False)
build('bigfont',    'Rajdhani-Bold.ttf',    72,  6, 0, 0, scale=6, chars=LAT1, glow=False)
build('smallfont',  'Rajdhani-Medium.ttf',  48,  3, 0, 0, scale=6, chars=LAT1, glow=False)
build('newsmallfont','Rajdhani-Medium.ttf', 48,  3, 0, 0, scale=5, chars=LAT1, glow=False)
