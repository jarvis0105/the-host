# Tous les contrôles, quatre à la fois. bash batterie.sh : tout (deux minutes environ) ; bash batterie.sh 2 : le deuxième quart seulement.
# Chaque ligne en échec est écrite ; son journal est dans /tmp/batterie. Un test échoue par son code de retour, ou s'il écrit RATE, ECART ou ERREUR.
cd "$(dirname "$0")"; mkdir -p /tmp/batterie; node verif.mjs | grep -v ^ok
un() { n=$(echo "$1" | tr ' /=."' '_____'); timeout 170 bash -c "$1" > "/tmp/batterie/$n.log" 2>&1; r=$?; b=$(grep -c "ECART\|RATE\|ERREUR\|ECHEC\|Error" "/tmp/batterie/$n.log"); [ $r = 0 ] && [ $b = 0 ] && echo "ok $1" || echo "ECHEC $1 (/tmp/batterie/$n.log)"; }
export -f un
awk -v q="${1:-0}" 'q == 0 || (NR - 1) % 4 == q - 1' <<'L' | xargs -P4 -d'\n' -I{} bash -c 'un "$1"' _ {} > "/tmp/batterie/bilan${1:-0}.txt"
RATONS=1 RATON=Carry MAX=.26 node mesure_pas.mjs
SCULPTURES=1 QUI=bouffon MAX=.12 node mesure_pas.mjs
SCULPTURES=1 QUI=cerf MAX=.12 node mesure_pas.mjs
SCULPTURES=1 QUI=creature MAX=.12 node mesure_pas.mjs
QUI=cerf SCULPTURES=1 STRICT=2 node --import ./strict.mjs test_griffes.mjs
QUI=creature SCULPTURES=1 STRICT=2 node --import ./strict.mjs test_griffes.mjs
QUI=bouffon SCULPTURES=1 STRICT=2 node --import ./strict.mjs test_griffes.mjs
STRICT=2 node --import ./strict.mjs test_boucle.mjs
STRICT=2 node --import ./strict.mjs test_choix.mjs
STRICT=2 node --import ./strict.mjs test_guide.mjs
LIGNE=1 node test_dits.mjs
STRICT=2 node --import ./strict.mjs test_surprises.mjs
node test_mue_corps.mjs
QUI=bouffon node test_mue_corps.mjs
QUI=creature node test_mue_corps.mjs
node test_double_saut.mjs
STRICT=2 node --import ./strict.mjs test_superpose.mjs
DOIGT=1 STRICT=2 node --import ./strict.mjs test_superpose.mjs
RATONS=1 STRICT=2 node --import ./strict.mjs test_client.mjs
STRICT=2 node --import ./strict.mjs test_client.mjs
STRICT=2 node --import ./strict.mjs test_derive.mjs
STRICT=2 node --import ./strict.mjs test_eco.mjs
STRICT=2 node --import ./strict.mjs test_roue.mjs
node test_plongeon.mjs
node test_relief.mjs
node test_relief_client.mjs
node test_matieres.mjs
MEUBLES=1 STRICT=2 node --import ./strict.mjs test_ascenseur.mjs
MEUBLES=1 PLAN=hotel node test_ascenseur.mjs
node test_roulette.mjs
node test_mue.mjs
node test_depart.mjs
STRICT=2 node --import ./strict.mjs test_frayeur.mjs
SCULPTURES=1 QUI=bouffon STRICT=2 node --import ./strict.mjs test_gestes.mjs
SCULPTURES=1 QUI=cerf STRICT=2 node --import ./strict.mjs test_gestes.mjs
SCULPTURES=1 QUI=creature STRICT=2 node --import ./strict.mjs test_gestes.mjs
STRICT=2 node --import ./strict.mjs test_gestes.mjs
STRICT=2 node --import ./strict.mjs test_hud.mjs
STRICT=2 node --import ./strict.mjs test_immersion.mjs
node test_langue.mjs
SCULPTURES=1 STRICT=2 node --import ./strict.mjs test_mains.mjs
SCULPTURES=1 STRICT=2 node --import ./strict.mjs test_capture.mjs
STRICT=2 node --import ./strict.mjs test_secours.mjs
STRICT=2 node --import ./strict.mjs test_tete.mjs
STRICT=1 PARTIES="1 2 3" node test_manche.mjs
STRICT=1 PARTIES="11 12" node test_manche.mjs
STRICT=1 PARTIES="13 14 15" node test_manche.mjs
STRICT=1 SCULPTURES=1 PARTIES="16 17 18 19" node test_manche.mjs
STRICT=1 PARTIES="20" node test_manche.mjs
STRICT=1 PARTIES="4" node test_manche.mjs
STRICT=1 PARTIES="5 6 7" node test_manche.mjs
STRICT=1 PARTIES="8" node test_manche.mjs
STRICT=1 PARTIES="10" node test_manche.mjs
STRICT=1 PARTIES="9" CONTRATS="commande longue panne oreilles" node test_manche.mjs
STRICT=1 PARTIES="9" CONTRATS="videe presse" node test_manche.mjs
SCULPTURES=1 QUI=bouffon STRICT=2 node --import ./strict.mjs test_manies.mjs
SCULPTURES=1 QUI=cerf STRICT=2 node --import ./strict.mjs test_manies.mjs
SCULPTURES=1 QUI=creature STRICT=2 node --import ./strict.mjs test_manies.mjs
STRICT=2 node --import ./strict.mjs test_monstres.mjs
STRICT=2 node --import ./strict.mjs test_orage.mjs
STRICT=2 node --import ./strict.mjs test_pnj.mjs
STRICT=2 node --import ./strict.mjs test_regard.mjs
STRICT=2 node --import ./strict.mjs test_sang.mjs
STRICT=2 node --import ./strict.mjs test_saut.mjs
STRICT=2 node --import ./strict.mjs test_scenettes.mjs
STRICT=2 node --import ./strict.mjs test_morts.mjs
STRICT=2 node --import ./strict.mjs test_sons.mjs backrooms
STRICT=2 node --import ./strict.mjs test_tenues.mjs
STRICT=2 node --import ./strict.mjs test_touches.mjs
STRICT=2 node --import ./strict.mjs test_vie.mjs
GRAINES="1 2" PLAN=bassins node test_plans.mjs backrooms
GRAINES="1 2" PLAN=dedale node test_plans.mjs backrooms
GRAINES="1 2" PLAN=hotel node test_plans.mjs backrooms
GRAINES="1 2" PLAN=cloitre node test_plans.mjs chateau
GRAINES="1 2" PLAN=colonnes node test_plans.mjs chateau
GRAINES="1 2" PLAN=nef node test_plans.mjs chateau
GRAINES="1 2" PLAN=bibliotheque node test_plans.mjs manoir
GRAINES="1 2" PLAN=reception node test_plans.mjs manoir
GRAINES="1 2" PLAN=sejour node test_plans.mjs manoir
SCULPTURES=1 MEUBLES=1 PLAN=bassins node test_lieux.mjs backrooms
SCULPTURES=1 MEUBLES=1 PLAN=dedale node test_lieux.mjs backrooms
SCULPTURES=1 MEUBLES=1 PLAN=hotel node test_lieux.mjs backrooms
SCULPTURES=1 MEUBLES=1 PLAN=cloitre node test_lieux.mjs chateau
SCULPTURES=1 MEUBLES=1 PLAN=colonnes node test_lieux.mjs chateau
SCULPTURES=1 MEUBLES=1 PLAN=nef node test_lieux.mjs chateau
SCULPTURES=1 MEUBLES=1 PLAN=bibliotheque node test_lieux.mjs manoir
SCULPTURES=1 MEUBLES=1 PLAN=reception node test_lieux.mjs manoir
SCULPTURES=1 MEUBLES=1 PLAN=sejour node test_lieux.mjs manoir
STRICT=2 node --import ./strict.mjs portraits.mjs
STRICT=2 node --import ./strict.mjs test_armes.mjs
STRICT=2 node --import ./strict.mjs test_corps.mjs
STRICT=2 node --import ./strict.mjs test_skins.mjs
STRICT=2 node --import ./strict.mjs test_ko.mjs
QUI=cerf node test_ko.mjs
QUI=bouffon node test_ko.mjs
QUI=creature node test_ko.mjs
SKIN=peste SCULPTURES=1 STRICT=2 node --import ./strict.mjs test_mains.mjs
DIFFERE=1 STRICT=2 node --import ./strict.mjs test_hud.mjs
DIFFERE=1 SCULPTURES=1 STRICT=2 node --import ./strict.mjs test_capture.mjs
DIFFERE=1 STRICT=2 node --import ./strict.mjs test_superpose.mjs
DIFFERE=1 STRICT=2 node --import ./strict.mjs test_client.mjs
PLAN=sejour MEUBLES=1 node test_faces.mjs manoir
PLAN=nef MEUBLES=1 node test_faces.mjs chateau
PLAN=dedale MEUBLES=1 node test_faces.mjs backrooms
L
grep ^ECHEC "/tmp/batterie/bilan${1:-0}.txt"; echo "$(grep -c ^ok "/tmp/batterie/bilan${1:-0}.txt") bons, $(grep -c ^ECHEC "/tmp/batterie/bilan${1:-0}.txt") en échec"
