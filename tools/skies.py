"""Cielos nocturnos de ciudad: compone SKY1..3 de Freedoom 2 desde TEXTURE1/PNAMES y los gradúa a noche neón (x4)."""
import struct, os, re
import numpy as np
from PIL import Image, ImageFilter
HERE = os.path.dirname(os.path.abspath(__file__)); ROOT = os.path.join(HERE, '..')
wad = open(os.path.join(ROOT, 'wads', 'freedoom2.wad'), 'rb').read()
n, off = struct.unpack('<ii', wad[4:12]); L = {}
for i in range(n):
    p, s, nm = struct.unpack('<ii8s', wad[off + 16 * i: off + 16 * i + 16]); L.setdefault(nm.rstrip(b'\0').decode().upper(), (p, s))
def lump(nm): p, s = L[nm]; return wad[p:p + s]
pal = np.frombuffer(lump('PLAYPAL')[:768], np.uint8).reshape(256, 3)
def patch(nm):
    d = lump(nm); w, h = struct.unpack('<hh', d[:4]); cols = struct.unpack('<%di' % w, d[8:8 + 4 * w])
    img = np.zeros((h, w, 4), np.uint8)
    for x, co in enumerate(cols):
        while d[co] != 0xFF:
            top, ln = d[co], d[co + 1]
            for j in range(ln):
                if 0 <= top + j < h: img[top + j, x, :3] = pal[d[co + 3 + j]]; img[top + j, x, 3] = 255
            co += ln + 4
    return img
pn = lump('PNAMES'); np_ = struct.unpack('<i', pn[:4])[0]
pnames = [pn[4 + 8 * i: 12 + 8 * i].rstrip(b'\0').decode().upper() for i in range(np_)]
t1 = lump('TEXTURE1'); nt = struct.unpack('<i', t1[:4])[0]; offs = struct.unpack('<%di' % nt, t1[4:4 + 4 * nt])
tex = {}
for o in offs:
    name = t1[o:o + 8].rstrip(b'\0').decode().upper(); w, h = struct.unpack('<hh', t1[o + 12:o + 16]); pc = struct.unpack('<h', t1[o + 20:o + 22])[0]
    ps = [struct.unpack('<hhh', t1[o + 22 + 10 * k: o + 28 + 10 * k]) for k in range(pc)]
    tex[name] = (w, h, ps)
S = 4; defs = []
for sky in ('SKY1', 'SKY2', 'SKY3'):
    w, h, ps = tex[sky]; img = np.zeros((h, w, 4), np.uint8)
    for (ox, oy, pi) in ps:
        p = patch(pnames[pi]); ph, pw = p.shape[:2]
        x0, y0 = max(ox, 0), max(oy, 0); x1, y1 = min(ox + pw, w), min(oy + ph, h)
        sub = p[y0 - oy:y1 - oy, x0 - ox:x1 - ox]; m = sub[..., 3:] > 0
        img[y0:y1, x0:x1] = np.where(m, sub, img[y0:y1, x0:x1])
    rgb = Image.fromarray(img[..., :3]).resize((w * S, h * S), Image.LANCZOS).filter(ImageFilter.GaussianBlur(1.2))
    a = np.asarray(rgb).astype(np.float32) / 255
    Lm = a @ np.array([0.2126, 0.7152, 0.0722], np.float32)
    Lm = (Lm - Lm.min()) / (np.ptp(Lm) + 1e-6)                    # estructura de nubes normalizada
    y = np.linspace(0, 1, h * S)[:, None]                         # 0 = arriba, 1 = horizonte
    top = np.array([0.030, 0.036, 0.105]); mid = np.array([0.110, 0.060, 0.240]); hor = np.array([0.55, 0.10, 0.42])
    base = np.where(y[..., None] < 0.6, top + (mid - top) * (y[..., None] / 0.6), mid + (hor - mid) * np.clip((y[..., None] - 0.6) / 0.4, 0, 1) ** 1.6)
    clouds = Lm[..., None] * (0.30 + 0.70 * y[..., None] ** 2) * np.array([0.55, 0.45, 1.0])   # nubes iluminadas desde abajo
    out = np.clip(base + clouds * 0.75, 0, 1)
    Image.fromarray((out * 255).astype(np.uint8)).save(os.path.join(ROOT, 'mod', 'graphics', sky.lower() + 'hd.png'), optimize=True)
    defs.append('texture %s, %d, %d\n{\n\tXScale %d.0\n\tYScale %d.0\n\tPatch "graphics/%shd.png", 0, 0\n}\n' % (sky, w * S, h * S, S, S, sky.lower()))
    print(sky, w, h)
tx = os.path.join(ROOT, 'mod', 'TEXTURES.txt'); cur = open(tx).read()
for sky in ('SKY1', 'SKY2', 'SKY3'): cur = re.sub(r'texture %s, .*?\n}\n' % sky, '', cur, flags=re.S)
open(tx, 'w').write(cur + ''.join(defs))
