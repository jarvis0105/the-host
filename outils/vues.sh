# Plusieurs vues d'un coup, deux Blender à la fois, collées en une image : bash vues.sh sortie.png fichier.json "oeil visée focale options" ...
o=$1; f=$2; shift 2; k=0; L=()
for v in "$@"; do set -- $v; n=ecrans/v$k.png; L+=($n); bash rendre.sh $n ${F:-$f} $1 $2 $3 eevee ${@:4} & k=$((k+1)); [ $((k%2)) = 0 ] && wait; done; wait
python - "$o" "${L[@]}" <<'P'
import sys
from PIL import Image
L=[Image.open(x).convert('RGB').resize((960,540)) for x in sys.argv[2:]];s=Image.new('RGB',(960*min(2,len(L)),540*((len(L)+1)//2)))
for k,i in enumerate(L): s.paste(i,(k%2*960,k//2*540))
s.save(sys.argv[1])
P
