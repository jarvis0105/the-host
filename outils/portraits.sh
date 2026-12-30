#!/bin/bash
# bash portraits.sh sortie.jpg noms… : après « node portraits.mjs », chaque portrait sous la lumière d'un ViewportFrame, sur le fond d'une carte (TAILLE=360,460).
o=$1;shift;export T=${TAILLE:-360,460}
printf '%s\n' "$@"|OMP_NUM_THREADS=2 xargs -P 3 -I{} bash -c 'read n e c f a l d < <(grep "^{} " ecrans/portraits.txt);python3 scenes.py p_$n $e $c $f $a $l ${T%,*} ${T#*,} $d >/tmp/portrait_$n.log 2>&1 || tail -3 /tmp/portrait_$n.log'
python3 - "$o" "$@" <<'P'
import sys
from PIL import Image,ImageDraw
L=[Image.open(f'ecrans/S_p_{n}.png').convert('RGBA') for n in sys.argv[2:]];w,h=L[0].size;S=Image.new('RGB',(w*len(L),h),(24,26,31));d=ImageDraw.Draw(S)
for i,m in enumerate(L):
    for y in range(h):d.line([(i*w,y),(i*w+w-4,y)],fill=tuple(int(a+(b-a)*y/h) for a,b in zip((46,50,58),(24,26,31))))
    halo=Image.new('RGBA',(w,h));q=ImageDraw.Draw(halo)
    S.paste(m,(i*w,0),m);d.text((i*w+8,8),sys.argv[2+i],fill=(220,220,220))
S.save(sys.argv[1],quality=92)
P
