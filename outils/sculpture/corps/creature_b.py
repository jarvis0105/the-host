import os
os.environ['VERSION']='B'
from creature import *
import creature as _c
for _k in dir(_c):
    if not _k.startswith('__'):globals()[_k]=getattr(_c,_k)
