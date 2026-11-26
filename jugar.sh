#!/bin/zsh
# Lanza Freedoom con CyberDoom.  Uso: ./jugar.sh [freedoom1|freedoom2]
# Requiere (no incluidos en el repo):
#   - GZDoom 4.14.x  -> GZDOOM=/ruta/al/ejecutable  (por defecto ./GZDoom.app en macOS)
#   - Freedoom 0.13  -> ./wads/freedoom2.wad (o freedoom1.wad)
D="${0:A:h}"; W="${1:-freedoom2}"
GZ="${GZDOOM:-$D/GZDoom.app/Contents/MacOS/gzdoom}"
[ -x "$GZ" ] || { echo "No encuentro GZDoom en $GZ (define GZDOOM=/ruta/a/gzdoom)"; exit 1; }
[ -f "$D/wads/$W.wad" ] || { echo "Falta $D/wads/$W.wad (descarga Freedoom: https://freedoom.github.io/)"; exit 1; }
FIRST=()
if [ ! -f "$D/gzdoom.ini" ]; then
  # 1ª ejecución: luces dinámicas y brightmaps se leen al arrancar, antes de cualquier -exec
  printf '[GlobalSettings]\nautoloadlights=true\nautoloadbrightmaps=true\n' > "$D/gzdoom.ini"
  FIRST=(-exec "$D/config/recommended.cfg")
fi
"$D/build.sh" >/dev/null && exec "$GZ" -iwad "$D/wads/$W.wad" -file "$D/cyberdoom.pk3" -config "$D/gzdoom.ini" $FIRST
