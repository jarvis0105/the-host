# buste des skins côte à côte
import sys
from PIL import Image
L=[Image.open(x) for x in sys.argv[2:]];w=L[0].width;R=Image.new('RGB',(w*3,L[0].height*2))
for i,x in enumerate(L):R.paste(x,((i%3)*w,(i//3)*x.height))
R.save(sys.argv[1],quality=88)
