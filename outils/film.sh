# Les images clés de la fuite (après « node test_film.mjs ») : bash film.sh sortie.png [numéros…]. Deux Blender à la fois.
o=$1; shift; k=0; F=()
for n in "${@:-0 1 2 3 4 5 6 7 8}"; do for i in $n; do set -- $(grep "^film_$i " ecrans/film.txt); F+=(ecrans/film_$i.png); bash rendre.sh ecrans/film_$i.png ecrans/film_$i.json $2 $3 14.5 eevee terre & k=$((k+1)); [ $((k%2)) = 0 ] && wait; done; done; wait
python - "$o" "${F[@]}" <<'P'
import sys
from PIL import Image
L=[Image.open(x).convert('RGB').resize((800,450)) for x in sys.argv[2:]];n=min(3,len(L));s=Image.new('RGB',(800*n,450*((len(L)+n-1)//n)))
for k,i in enumerate(L): s.paste(i,(k%n*800,k//n*450))
s.save(sys.argv[1])
P
