#!/bin/zsh
# Captura automática: ./snap.sh nombre [mapa] [tics]
setopt nullglob
D="${0:A:h}"; N="$1"; M="${2:-MAP01}"; T="${3:-140}"
"$D/build.sh" >/dev/null
MODARG=(-file "$D/cyberdoom.pk3"); [ -n "$NOMOD" ] && MODARG=(); TMPINI=$(mktemp -t cyberini); cp "$D/gzdoom.ini" "$TMPINI"
rm -f "$D"/shots/Screenshot_*.png
"$D/GZDoom.app/Contents/MacOS/gzdoom" -iwad "$D/wads/freedoom2.wad" ${MODARG[@]} -config "$TMPINI" -nosound ${=EXTRA} +screenshot_dir "$D/shots/" +vid_fps 1 +map $M +"wait $T; screenshot; wait 35; quit" > "$D/shots/log_$N.txt" 2>&1 &
P=$!; for i in {1..45}; do sleep 1; f=("$D"/shots/Screenshot_*.png); (( ${#f} )) && break; done; sleep 2; kill $P 2>/dev/null
f=("$D"/shots/Screenshot_*.png); (( ${#f} )) && mv "$f[1]" "$D/shots/$N.png" && echo "$D/shots/$N.png" || echo "SIN CAPTURA $N"
grep -v mvk "$D/shots/log_$N.txt" | grep -i -E "error|warning|unknown|fail" | head -20
rm -f "$TMPINI"
