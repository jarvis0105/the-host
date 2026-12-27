# bash jouer.sh <lieu> : une partie simulée par graine (GRAINES="1 2 3 4"), une ligne de résultats chacune. Voir jouer.mjs.
# Il faut de vrais fils d'exécution : Node 14 et « fibers », installés une fois hors du projet.
B=${BANC:-/tmp/banc-jouer}; cd "$(dirname "$0")"
[ -d $B/node_modules/fibers ] && [ -d $B/node_modules/esbuild ] || { mkdir -p $B; (cd $B && npm init -y >/dev/null && npm i node@14.21.3 fibers@5.0.3 esbuild fzstd --no-audit --no-fund >/dev/null 2>&1); }
[ jouer.mjs -nt $B/jouer.cjs ] || [ monde.mjs -nt $B/jouer.cjs ] || [ luau.mjs -nt $B/jouer.cjs ] && $B/node_modules/.bin/esbuild jouer.mjs --bundle --platform=node --target=node14 --format=cjs --external:fibers --external:fzstd --define:import.meta.url="\"file://$PWD/x\"" --outfile=$B/jouer.cjs --log-level=error --banner:js='if(!Array.prototype.at)Array.prototype.at=function(i){return this[i<0?this.length+i:i]};' 2>&1 | head
for g in ${GRAINES:-1}; do echo $g; done | xargs -P${COEURS:-4} -I{} sh -c "GRAINE={} timeout ${LIMITE:-115} $B/node_modules/.bin/node --stack-size=3000 $B/jouer.cjs $1 2>&1"
