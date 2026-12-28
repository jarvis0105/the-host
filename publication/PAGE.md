# Page Roblox

Textes et images de la version 115, à recopier dans le Creator Hub. Images calculées avec les vrais modèles et les vrais lieux du jeu, mais **hors de Roblox** : dès qu'une partie a été jouée, ajouter de vraies captures.

## Nom
**The Host**, choisi par le créateur le 28 décembre 2026 : l'hôte, celui qui te reçoit. Il vaut pour les trois chasseurs.

Titre à écrire : `The Host [HORROR]`. Aucun jeu de ce nom dans les premiers résultats de Roblox ce jour-là ; à revérifier juste avant de renommer. Un film et un roman portent aussi ce nom : ne reprendre ni leurs images, ni leur logo, ni leur histoire.

## Description en anglais (langue principale)
```
He loves having guests. They never leave.

1 hunter vs up to 4 thieves. Survive until 0:00, steal what you can, and don't let him touch you.

THIEVES
- Hold out until 0:00: survival pays the most
- Grab cash, watches and jewel boxes
- Running is loud. Hide, or dive under his arm
- Every 30 seconds, he sees where you are. Move.
- One touch and he has you. You can come back once
- Find vials: speed, sight, silence, breath

HUNTER
- One of you turns into the monster, in front of everyone
- Every 30 seconds, see where the thieves are, through the walls
- Catch them all before 0:00

3 hunters: the Deer, the Jester, the Creature
3 places, 9 layouts: a manor, a haunted castle, the Backrooms
You keep your own avatar's head

Every night, something goes wrong: blackout, fog, a phone that rings...

Solo or few players? The computer fills the team.
1 to 5 players.

My first game, still in testing!

The Creature: after SCP-096 by Dr Dan, SCP Foundation, CC BY-SA 3.0
```

## Description en français (Localisation → Français)
```
Il adore recevoir. Personne ne repart.

1 chasseur contre 4 voleurs au plus. Tiens jusqu'à 0:00, vole ce que tu peux, et ne le laisse pas te toucher.

VOLEURS
- Tiens jusqu'à 0:00 : rester en vie rapporte le plus
- Prends billets, montres et coffrets
- Courir s'entend. Cache-toi, ou plonge sous son bras
- Toutes les 30 secondes, il voit où tu es. Bouge.
- S'il te touche, il t'a. Tu peux revenir une fois
- Trouve les flacons : vitesse, vision, silence, souffle

CHASSEUR
- L'un de vous devient le monstre, devant tous les autres
- Toutes les 30 secondes, vois où sont les voleurs, à travers les murs
- Attrape-les tous avant 0:00

3 chasseurs : le Cerf, le Bouffon, la Créature
3 lieux, 9 architectures : un manoir, un château hanté, les Backrooms

Chaque nuit, un imprévu : panne, brume, téléphone qui sonne...

Seul ou peu nombreux ? L'ordinateur complète l'équipe.
De 1 à 5 joueurs.

Mon premier jeu, encore en test !

La Créature : d'après SCP-096 de Dr Dan, SCP Foundation, CC BY-SA 3.0
```

La dernière ligne des deux descriptions est obligatoire : c'est la licence de la Créature, depuis que la page Crédits du jeu est retirée (demande du créateur).

## Texte à partager
```
4 thieves. 1 house. And the host has antlers.
Survive until 0:00… or be the one who hunts. Which side are you on?
```
```
4 voleurs. 1 maison. Et l'hôte a des bois de cerf.
Tiens jusqu'à 0:00… ou sois celui qui chasse. Tu choisis quel camp ?
```

## Images
| Fichier | Où le mettre (Creator Hub, page du jeu) |
|---|---|
| `icone.png` (1024 × 1024, sans texte) | Icône |
| `miniature-1.jpg` | Première miniature |
| `miniature-2.jpg`, `-3`, `-4` (`-fr` : en français) | Les suivantes, dans cet ordre |
| `logo.png` (fond transparent) | Vidéos, TikTok, Discord, groupe Roblox |
| `video.mp4` | **Ne pas la mettre** : ancien nom, anciennes règles |

Refaire les images (dans `outils/`) : `MEUBLES=1 PLAN=reception node lieux.mjs manoir` (de même `bassins` aux `backrooms`, `nef` au `chateau`), `SCULPTURES=1 node page.mjs`, `bash fins.sh 1 40 icone logo page1 page2 page3 page4`, puis `node publication.mjs`. Le nom : `NOM` dans `publication.mjs`.
