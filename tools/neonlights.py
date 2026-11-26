"""Convierte las luces de Freedoom (lights.pk3) a paleta neón: cálidos->rosa/magenta, verdes->cian, azules->violeta; tamaño x1.3."""
import re, os, sys, colorsys
src, dst = sys.argv[1], sys.argv[2]
s = open(src).read()
def neon(m):
    r, g, b = (float(v) for v in m.group(1, 2, 3))
    v = max(r, g, b)
    if v <= 0: return m.group(0)
    h, sat, _ = colorsys.rgb_to_hsv(r / v, g / v, b / v)
    hd = h * 360
    if sat < 0.25:            nr, ng, nb = 0.55, 0.95, 1.00   # blanco -> cian hielo
    elif hd < 75 or hd >= 300: nr, ng, nb = 1.00, 0.18, 0.68  # rojo/naranja/amarillo -> rosa neón
    elif hd < 170:             nr, ng, nb = 0.10, 0.92, 1.00  # verde -> cian
    else:                      nr, ng, nb = 0.55, 0.30, 1.00  # azul -> violeta eléctrico
    return "color %.2f %.2f %.2f" % (nr * v, ng * v, nb * v)
s = re.sub(r"color\s+([\d.]+)\s+([\d.]+)\s+([\d.]+)", neon, s)
s = re.sub(r"(\b(?:size|secondarySize)\s+)(\d+)", lambda m: m.group(1) + str(int(int(m.group(2)) * 1.3)), s)
# Las armas del jugador: plasma cian, cohete magenta intenso
open(dst, "w").write("// CyberDoom — luces dinámicas en paleta neón (generado desde lights.pk3 de Freedoom)\n" + s)
print("OK", len(re.findall(r"color ", s)), "colores")
