cd "$(dirname "$0")"; for q in "$@"; do node ecrans.mjs $q 2>&1 | grep -v "^$q *$" | cut -c1-400 | head -8; done; bash photo.sh "$@"; python - "$@" <<'P'
import sys
from PIL import Image
P=sys.argv[1:];im=[Image.open('ecrans/'+q+'.png').convert('RGB') for q in P];w,h=im[0].size
s=Image.new('RGB',(w*2,h*((len(P)+1)//2)))
for i,x in enumerate(im): s.paste(x,(i%2*w,i//2*h))
s.save('ecrans/planche.png')
P
