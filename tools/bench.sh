#!/bin/zsh
# ./tools/bench.sh etiqueta MAPA [mod|nomod] [cvars extra...]  -> imprime fps medios
D="${0:A:h:h}"; L="$1"; M="$2"; MODE="$3"; shift 3
"$D/build.sh" >/dev/null
TMPINI=$(mktemp -t cyberini); cp "$D/gzdoom.ini" "$TMPINI"
F=(-file "$D/tools/bench.pk3"); [ "$MODE" = mod ] && F=(-file "$D/cyberdoom.pk3" "$D/tools/bench.pk3")
LOG=$(mktemp -t cyberbench)
"$D/GZDoom.app/Contents/MacOS/gzdoom" -iwad "$D/wads/freedoom2.wad" $F -config "$TMPINI" -nosound +vid_fullscreen 0 "$@" +map $M > "$LOG" 2>&1 &
P=$!; for i in {1..40}; do sleep 1; grep -q "BENCH" "$LOG" && break; done; kill $P 2>/dev/null; wait $P 2>/dev/null
printf "%-28s %-6s %s\n" "$L" "$M" "$(grep -o 'BENCH.*' "$LOG" || echo 'SIN DATO'; grep -i -E 'script error|error' "$LOG" | grep -v mvk | head -2)"
rm -f "$TMPINI" "$LOG"
