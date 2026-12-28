---
name: economie-tokens
description: Travailler dans ce dépôt en consommant peu de tokens. À charger avant de lire, chercher ou modifier un script .luau, de lancer les tests ou de regarder des aperçus, et quand l'utilisateur parle de tokens, de quota ou de limite d'usage.
---

# Économie de tokens

Tout ce qui est lu reste dans le contexte et est relu à chaque échange. Économiser sur la lecture et le bavardage, jamais sur les contrôles.

## Lire
- Jamais un script en entier : la plupart font 120 à 200 Ko (jusqu'à 50 000 tokens environ), `Config.luau` compris.
- Plan d'un script, puis seulement la bonne fonction (`Read` avec `offset` et `limit`) :
  `grep -nP '^\t?(local )?function |^\t?[A-Za-z_.]+ *= *function' Partie.luau | cut -c1-90`
- Nom déjà connu : `grep -n 'nom' *.luau | cut -c1-160 | head -30`. Beaucoup de noms utiles sont dans CONTEXTE.md, déjà chargé.
- Ne pas relire CONTEXTE.md ni README.md s'ils sont déjà dans le contexte, ni un fichier qu'on vient de modifier.
- `git diff --stat` d'abord, puis le diff d'un seul fichier.

## Modifier
- `Edit` ciblé, jamais de réécriture complète. Grouper les appels indépendants.
- Réglage simple : chercher d'abord son nom dans `Config.luau` avec `grep`.

## Contrôler
- `verif.mjs` toujours, puis les tests de ce qui a changé ; la série complète une fois, avant de publier. Lancer ensemble ceux qui sont indépendants.
- Dans `outils/`, ne montrer la sortie qu'en cas d'échec, sans perdre le code de retour :
  `for t in verif test_eco; do node $t.mjs >/tmp/$t.log 2>&1 && echo "ok $t" || { echo "ECHEC $t"; tail -40 /tmp/$t.log; }; done`
- Images : une seule planche, et seulement si le rendu a changé.

## Répondre
- Résultat, ce qui n'est pas vérifié, action attendue. Pas de code recopié ni de récit des étapes.
- Pas de sous-agent sans demande : il repart de zéro.
- Sujet nouveau ou conversation longue : conseiller une nouvelle session, après commit.
- CONTEXTE.md est chargé à chaque session : une nouvelle étape y tient en trois lignes, le détail va dans le message de commit.
