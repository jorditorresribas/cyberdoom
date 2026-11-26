#!/bin/zsh
# Captura de menús: ./tools/snapmenu.sh nombre "comandos de consola" (sin mapa: pantalla de título)
setopt nullglob
D="${0:A:h:h}"; N="$1"; C="$2"
"$D/build.sh" >/dev/null
TMPINI=$(mktemp -t cyberini); cp "$D/gzdoom.ini" "$TMPINI"
rm -f "$D"/shots/Screenshot_*.png
"$D/GZDoom.app/Contents/MacOS/gzdoom" -iwad "$D/wads/freedoom2.wad" -file "$D/cyberdoom.pk3" -config "$TMPINI" -nosound +screenshot_dir "$D/shots/" +"wait 20; $C; wait 25; screenshot; wait 20; quit" > "$D/shots/log_$N.txt" 2>&1 &
P=$!; for i in {1..40}; do sleep 1; f=("$D"/shots/Screenshot_*.png); (( ${#f} )) && break; done; sleep 2; kill $P 2>/dev/null
f=("$D"/shots/Screenshot_*.png); (( ${#f} )) && mv "$f[1]" "$D/shots/$N.png" && echo "$D/shots/$N.png" || echo "SIN CAPTURA $N"
grep -v mvk "$D/shots/log_$N.txt" | grep -i -E "error|warning|unknown" | head -10
rm -f "$TMPINI"
