#!/bin/bash
# bash fins.sh [échelle] [échantillons] noms… : rend les écrans de fin (après « SCULPTURES=1 node fins.mjs ») dans ecrans/fin_*.png, deux à la fois.
e=${1:-1};n=${2:-96};shift 2;printf '%s\n' "$@"|xargs -P ${PAR:-2} -I{} sh -c "python3 affiche.py scene_{}.json ecrans/fin_{}.png $e $n >/tmp/fin_{}.log 2>&1 || tail -3 /tmp/fin_{}.log"
