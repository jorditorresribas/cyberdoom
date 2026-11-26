#!/bin/zsh
# Convierte musica/wav/*.wav -> mod/music/*.ogg (estéreo ensanchado, -16 LUFS, fundidos) y escribe SNDINFO con alias.
D="${0:A:h:h:h}"; W="$D/musica/wav"; M="$D/mod/music"; mkdir -p "$M"
typeset -A short=(t01_neon_assault CY01 t02_chrome_hunt CY02 t03_night_chase CY03 t04_reese_district CY04 t05_overdrive CY05
  t06_glitch_core CY06 t07_black_ice CY07 t08_kill_switch CY08 t09_rain_protocol CY09 t10_data_storm CY10
  title_skyline CYTITLE inter_afterglow CYINTER)
for f in "$W"/*.wav(N); do
  b=${f:t:r}; s=${short[$b]}; [ -z "$s" ] && continue
  dur=$(ffprobe -v error -show_entries format=duration -of csv=p=0 "$f")
  st=$(python3 -c "print(max(0,$dur-3))")
  ffmpeg -hide_banner -loglevel error -y -i "$f" -af "pan=stereo|c0=c0|c1=c0,stereowiden=delay=18:feedback=0.25:crossfeed=0.25:drymix=0.85,bass=g=-4:f=140,equalizer=f=1800:t=q:w=1:g=2,treble=g=3:f=4000,loudnorm=I=-16:TP=-1.5:LRA=11,afade=t=in:d=1,afade=t=out:st=$st:d=3" -ar 44100 -c:a libvorbis -q:a 5 "$M/$s.ogg" && echo "$s <- $b ($(printf %.0f $dur)s)"
done
# Alias: pistas de nivel repartidas en rotación entre CY01..CY10
levels=(D_RUNNIN D_STALKS D_COUNTD D_BETWEE D_DOOM D_THE_DA D_SHAWN D_DDTBLU D_IN_CIT D_DEAD D_STLKS2 D_THEDA2 D_DOOM2 D_DDTBL2 D_RUNNI2 D_DEAD2 D_STLKS3 D_ROMERO D_SHAWN2 D_MESSAG D_COUNT2 D_DDTBL3 D_AMPIE D_THEDA3 D_ADRIAN D_MESSG2 D_ROMER2 D_TENSE D_SHAWN3 D_OPENIN D_EVIL D_ULTIMA)
{
  echo "// CyberDoom — música darksynth generada con MusicGen (uso personal)"
  i=0; for l in $levels; do n=$(( i % 10 + 1 )); printf '$musicalias %s CY%02d\n' $l $n; i=$((i+1)); done
  echo '$musicalias D_DM2TTL CYTITLE'
  echo '$musicalias D_DM2INT CYINTER'
  echo '$musicalias D_READ_M CYINTER'
} > "$D/mod/SNDINFO.txt"
echo "SNDINFO: $(grep -c musicalias "$D/mod/SNDINFO.txt") alias"; du -sh "$M"
