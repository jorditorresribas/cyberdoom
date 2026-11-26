"""TITLEPIC cyberpunk: extrae el de Freedoom 2, lo pasa a 16:10, gradación neón y rótulo. Salida HD (x4) + TEXTURES."""
import struct, os
import numpy as np
from PIL import Image, ImageFilter, ImageDraw, ImageFont
HERE = os.path.dirname(os.path.abspath(__file__)); ROOT = os.path.join(HERE, '..')
wad = open(os.path.join(ROOT, 'wads', 'freedoom2.wad'), 'rb').read()
n, off = struct.unpack('<ii', wad[4:12])
lumps = {}
for i in range(n):
    p, s, nm = struct.unpack('<ii8s', wad[off + 16 * i: off + 16 * i + 16])
    lumps.setdefault(nm.rstrip(b'\0').decode(), (p, s))
def lump(name): p, s = lumps[name]; return wad[p:p + s]
pal = np.frombuffer(lump('PLAYPAL')[:768], np.uint8).reshape(256, 3)
def patch(name):
    d = lump(name); w, h = struct.unpack('<hh', d[:4])
    cols = struct.unpack('<%di' % w, d[8:8 + 4 * w])
    img = np.zeros((h, w, 4), np.uint8)
    for x, co in enumerate(cols):
        while d[co] != 0xFF:
            top, ln = d[co], d[co + 1]
            for j in range(ln): img[top + j, x, :3] = pal[d[co + 3 + j]]; img[top + j, x, 3] = 255
            co += ln + 4
    return Image.fromarray(img)

import sys
LUMP = sys.argv[1] if len(sys.argv) > 1 else 'TITLEPIC'
OUTN = sys.argv[2] if len(sys.argv) > 2 else 'titlehd'
CAPTION = (sys.argv[3] if len(sys.argv) > 3 else 'C Y B E R   E D I T I O N')
src = patch(LUMP).convert('RGB')               # 320x200
S = 4; W, H = 384 * S, 200 * S                        # 384x200 doom-px = 16:10 real
base = src.resize((320 * S, 200 * S), Image.LANCZOS)
# Laterales: versión ampliada y muy desenfocada del propio fondo
bg = src.resize((W, H), Image.LANCZOS).filter(ImageFilter.GaussianBlur(28))
canvas = bg.copy(); canvas.paste(base, (32 * S, 0))
# fundido suave entre centro y laterales
mask = Image.new('L', (W, H), 0); md = ImageDraw.Draw(mask)
md.rectangle([32 * S + 40, 0, 352 * S - 40, H], fill=255); mask = mask.filter(ImageFilter.GaussianBlur(30))
img = Image.composite(canvas, bg, mask)

# Gradación neón (misma lógica que el shader del juego)
a = np.asarray(img).astype(np.float32) / 255
a = np.power(np.clip(a * 1.15, 0, 1), 0.85)
L = (a @ np.array([0.299, 0.587, 0.114], np.float32))[..., None]
warm = np.clip((a[..., :1] - a[..., 2:3] + 0.01) / 0.11, 0, 1)
cS = np.array([0.06, 0.14, 0.42]); cCy = np.array([0.10, 0.85, 0.95]); cMg = np.array([0.80, 0.14, 0.90]); cH = np.array([0.40, 1.0, 1.0])
cM = cCy * (1 - warm) + cMg * warm
t1 = np.clip(L / 0.40, 0, 1); t2 = np.clip((L - 0.40) / 0.45, 0, 1)
tint = np.where(L < 0.40, cS * (1 - t1) + cM * t1, cM * (1 - t2) + cH * t2)
graded = tint * L * 1.7
sat = a.max(-1, keepdims=True) - a.min(-1, keepdims=True)
out = a * 0.12 + graded * 0.88
out = out + (out - 0.5) * 0.25
# viñeta
yy, xx = np.mgrid[0:H, 0:W]; d = np.sqrt(((xx / W - 0.5) * 1.0) ** 2 + ((yy / H - 0.5) * 1.15) ** 2)
out *= (0.55 + 0.45 * np.clip((0.85 - d) / 0.6, 0, 1))[..., None]
out = np.clip(out, 0, 1)
im = Image.fromarray((out * 255).astype(np.uint8))
# bloom suave
br = im.point(lambda v: max(0, v - 150) * 2).filter(ImageFilter.GaussianBlur(18))
im = Image.fromarray(np.clip(np.asarray(im).astype(np.int16) + np.asarray(br).astype(np.int16) * 0.8, 0, 255).astype(np.uint8))

# Rótulo neón "CYBER EDITION" bajo el logo
f = ImageFont.truetype(os.path.join(HERE, 'Rajdhani-Bold.ttf'), 30 * S // 2)
txt = CAPTION
tw = f.getlength(txt); x = (W - tw) / 2; y = 52 * S
im = im.convert('RGBA')
if txt:
  glow = Image.new('RGBA', (W, H), (0, 0, 0, 0)); gd = ImageDraw.Draw(glow)
  gd.text((x, y), txt, font=f, fill=(255, 43, 214, 255)); glow = glow.filter(ImageFilter.GaussianBlur(10))
  im.alpha_composite(glow); im.alpha_composite(glow)
  td = ImageDraw.Draw(im); td.text((x, y), txt, font=f, fill=(255, 210, 245, 255))
  ly = y + 30 * S // 2 + 14; td.line([(x, ly), (x + tw, ly)], fill=(34, 240, 255, 230), width=3)
if LUMP != 'TITLEPIC':   # fondos de texto/estadísticas: más oscuros y suaves para leer encima
    from PIL import ImageEnhance
    im = ImageEnhance.Brightness(im.convert('RGB').filter(ImageFilter.GaussianBlur(3))).enhance(0.42).convert('RGBA')
im.convert('RGB').save(os.path.join(ROOT, 'mod', 'graphics', OUTN + '.png'), optimize=True)
tx = os.path.join(ROOT, 'mod', 'TEXTURES.txt')
cur = open(tx).read() if os.path.exists(tx) else ''
import re as _re
cur = _re.sub(r'graphic %s, .*?\n}\n' % LUMP, '', cur, flags=_re.S)
cur += 'graphic %s, %d, %d\n{\n\tXScale %d.0\n\tYScale %d.0\n\tPatch "graphics/%s.png", 0, 0\n}\n' % (LUMP, W, H, S, S, OUTN)
open(tx, 'w').write(cur)
print('OK', LUMP, im.size)
