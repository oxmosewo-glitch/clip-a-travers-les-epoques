#!/usr/bin/env bash
# Décline une prise vidéo en trois époques (Aujourd'hui, 1970, 1920)
# et les assemble en une mosaïque 3 × 1 lue par index.html.
# Usage : ./build-mosaique.sh source.mp4 [sortie.mp4]
set -euo pipefail

SRC="${1:?Indique la vidéo source}"
OUT="${2:-mosaique-3-epoques.mp4}"
FRAMES=$(ffprobe -v error -select_streams v:0 -count_packets -show_entries stream=nb_read_packets -of csv=p=0 "$SRC")

ffmpeg -y -i "$SRC" -filter_complex "\
[0:v]scale=960:540,split=3[a][b][c];\
[a]setsar=1,format=yuv420p[e0];\
[b]colorchannelmixer=rr=1.08:rg=0.14:rb=0:gr=0.06:gg=0.92:gb=0.02:br=0.02:bg=0.12:bb=0.70,\
eq=saturation=1.15:contrast=1.02:gamma=1.08,\
curves=r='0/0.10 0.5/0.58 1/0.98':g='0/0.06 0.5/0.50 1/0.92':b='0/0.03 0.5/0.38 1/0.78',\
gblur=sigma=0.6,noise=alls=8:allf=t,vignette=PI/5,setsar=1,format=yuv420p[e1];\
[c]fps=16,fps=24000/1001,crop=w=932:h=524:x='12+3*random(1)':y='7+3*random(2)',scale=960:540,\
hue=s=0,eq=eval=frame:contrast=1.35:gamma=1.2:brightness='0.04+0.05*random(3)',\
colorchannelmixer=.95:.05:0:0:.9:.1:0:0:.8:.12:.08:0,\
gblur=sigma=0.9,noise=alls=18:allf=t+u,vignette=PI/3.8,setsar=1,format=yuv420p[e2];\
[e0][e1][e2]hstack=inputs=3[v]" \
  -map "[v]" -frames:v "$FRAMES" -c:v libx264 -crf 22 -preset slow -pix_fmt yuv420p \
  -movflags +faststart -an "$OUT"

echo "Mosaïque prête : $OUT"
