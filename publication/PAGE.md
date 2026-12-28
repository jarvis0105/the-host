# Page Roblox

Textes et images de la version 113.2, à recopier dans le Creator Hub. Images calculées avec les vrais modèles et les vrais lieux du jeu, mais **hors de Roblox** : dès qu'une partie a été jouée, ajouter de vraies captures.

## Nom
**À choisir par le créateur.** « Don't Wake the Deer » ne dit plus vrai (il ne dort plus), et ressemble à une dizaine de « Don't Wake… » déjà sur Roblox. Le créateur veut un seul mot, à la façon de « The Goof ». Recherche faite sur Roblox le 28 décembre 2026, premiers résultats seulement : à revérifier juste avant de renommer.

| Nom | Pour | Contre |
|---|---|---|
| **The Stag** (conseillé) | Le grand cerf mâle. Une syllabe, se crie et se retient ; aucun jeu de ce nom trouvé | Met en avant un seul des trois chasseurs |
| The Host | L'hôte, celui qui reçoit : vaut pour les trois chasseurs ; aucun jeu trouvé | Déjà un film et un roman connus |
| The Antler | « Le bois » du cerf, bizarre et reconnaissable ; aucun jeu trouvé | Mot moins connu des jeunes joueurs |

Titre à écrire : `The Stag [HORROR]`. Écartés : « The Grin », « The Landlord » (déjà pris).

## Description en anglais (langue principale)
```
He lives here. You broke in.

1 hunter vs up to 4 thieves. Survive until 0:00, steal what you can, and don't let him touch you.

THIEVES
- Hold out until 0:00: staying alive pays the most
- Grab cash, watches and jewel boxes hidden around the house
- Running is loud. Hide, or dive under his arm
- Every 30 seconds, he sees where you are. Move.
- One touch and he has you. You can come back once

HUNTER
- One of you turns into the monster, in front of everyone
- Every 30 seconds, see where the thieves are, through the walls
- Catch them all before 0:00

3 hunters: the Deer, the Jester, the Creature
3 places, 9 layouts: a manor, a haunted castle, the Backrooms
You keep your own avatar's head

Solo or few players? The computer fills the team.
1 to 5 players. PC and phone. English and French.

My first game, still in testing: tell me what's wrong!
```

## Description en français (Localisation → Français)
```
Il est chez lui. Pas toi.

1 chasseur contre 4 voleurs au plus. Tiens jusqu'à 0:00, vole ce que tu peux, et ne le laisse pas te toucher.

VOLEURS
- Tiens jusqu'à 0:00 : rester en vie rapporte le plus
- Prends billets, montres et coffrets cachés dans la maison
- Courir s'entend. Cache-toi, ou plonge sous son bras
- Toutes les 30 secondes, il voit où tu es. Bouge.
- S'il te touche, il t'a. Tu peux revenir une fois

CHASSEUR
- L'un de vous devient le monstre, devant tous les autres
- Toutes les 30 secondes, vois où sont les voleurs, à travers les murs
- Attrape-les tous avant 0:00

3 chasseurs : le Cerf, le Bouffon, la Créature
3 lieux, 9 architectures : un manoir, un château hanté, les Backrooms
Tu gardes la tête de ton avatar

Seul ou peu nombreux ? L'ordinateur complète l'équipe.
De 1 à 5 joueurs. PC et téléphone. En français et en anglais.

Mon premier jeu, encore en test : dis-moi ce qui cloche !
```

## Texte à partager
```
4 thieves. 1 house. And the owner has antlers.
Survive until 0:00… or be the one who hunts. Which side are you on?
```
```
4 voleurs. 1 maison. Et le propriétaire a des bois.
Tiens jusqu'à 0:00… ou sois celui qui chasse. Tu choisis quel camp ?
```

## Images
| Fichier | Où le mettre (Creator Hub, page du jeu) |
|---|---|
| `icone.png` (1024 × 1024, sans texte, donc valable quel que soit le nom) | Icône |
| `miniature-1-the-stag.jpg`, `miniature-1-the-deer-is-home.jpg` ou `miniature-1-dont-wake-the-deer.jpg` | Première miniature |
| `miniature-2.jpg`, `-3`, `-4` (`-fr` : en français) | Les suivantes, dans cet ordre |
| `logo-….png` (fond transparent) | Vidéos, TikTok, Discord, groupe Roblox |
| `video.mp4` | **Ne pas la mettre** : ancien nom, anciennes règles |

Refaire les images (dans `outils/`) : `MEUBLES=1 PLAN=reception node lieux.mjs manoir` (de même `bassins` aux `backrooms`, `nef` au `chateau`), `SCULPTURES=1 node page.mjs`, `bash fins.sh 1 40 icone logo page1 page2 page3 page4`, puis `node publication.mjs`. Un autre nom : `NOMS` dans `publication.mjs`.
