-- Trash Bandits — tout ce qui se vend. À mettre dans ReplicatedStorage (ModuleScript nommé Catalogue).
-- Rien ici ne rend plus fort, sauf l'onglet « Pratique » : de petits coups de pouce, payés en pièces et usés à la partie suivante.
local function rgb(r, g, b)
	return Color3.fromRGB(r, g, b)
end
local C = {}

C.Onglets = { { "skins", "Skins" }, { "accessoires", "Accessoires" }, { "sacs", "Sacs" }, { "emotes", "Emotes" }, { "effets", "Effets" }, { "animations", "Animations" }, { "pratique", "Pratique" }, { "robux", "Robux" } }

-- slot : une seule chose équipée par emplacement. passe : offert à ceux qui ont ce Game Pass, invendable en pièces.
C.Articles = {
	{ id = "pelage_nuit", onglet = "skins", nom = "Raton minuit", prix = 250, slot = "pelage", couleur = rgb(44, 40, 66), effet = "Pelage de ton raton" },
	{ id = "pelage_miel", onglet = "skins", nom = "Raton miel", prix = 250, slot = "pelage", couleur = rgb(204, 142, 62), effet = "Pelage de ton raton" },
	{ id = "pelage_rose", onglet = "skins", nom = "Raton bonbon", prix = 400, slot = "pelage", couleur = rgb(232, 120, 176), effet = "Pelage de ton raton" },
	{ id = "pelage_toxique", onglet = "skins", nom = "Raton toxique", prix = 900, slot = "pelage", couleur = rgb(116, 208, 62), effet = "Pelage de ton raton" },
	{ id = "pelage_galaxie", onglet = "skins", nom = "Raton galaxie", passe = "fourrures", slot = "pelage", couleur = rgb(112, 58, 214), effet = "Avec la Garde-robe" },
	{ id = "cerf_cendre", onglet = "skins", nom = "Cerf de cendre", prix = 350, slot = "cerf", couleur = rgb(84, 82, 92), chemise = rgb(52, 58, 74), effet = "Quand tu es le cerf" },
	{ id = "cerf_blanc", onglet = "skins", nom = "Cerf blanc", prix = 700, slot = "cerf", couleur = rgb(214, 208, 214), chemise = rgb(96, 30, 130), effet = "Quand tu es le cerf" },
	{ id = "cerf_demon", onglet = "skins", nom = "Cerf des braises", passe = "fourrures", slot = "cerf", couleur = rgb(34, 24, 28), chemise = rgb(214, 74, 16), effet = "Avec la Garde-robe" },

	{ id = "chapeau_haut", onglet = "accessoires", nom = "Haut-de-forme", prix = 150, slot = "tete", effet = "Sur ta tête, partout" },
	{ id = "couronne", onglet = "accessoires", nom = "Couronne", prix = 800, slot = "tete", effet = "Roi des poubelles" },
	{ id = "casserole", onglet = "accessoires", nom = "Casque passoire", prix = 120, slot = "tete", effet = "Protection symbolique" },
	{ id = "lunettes", onglet = "accessoires", nom = "Lunettes noires", prix = 100, slot = "visage", effet = "Sur ton nez, partout" },
	{ id = "poele", onglet = "accessoires", nom = "Poêle en fonte", prix = 300, slot = "arme", effet = "Remplace la hache du cerf" },

	{ id = "sac_poubelle", onglet = "sacs", nom = "Sac-poubelle", prix = 80, slot = "sac", couleur = rgb(34, 30, 42), effet = "Couleur de ton sac de butin" },
	{ id = "sac_violet", onglet = "sacs", nom = "Sac violet", prix = 200, slot = "sac", couleur = rgb(140, 60, 220), effet = "Couleur de ton sac de butin" },
	{ id = "sac_or", onglet = "sacs", nom = "Sac doré", prix = 500, slot = "sac", couleur = rgb(240, 184, 60), matiere = Enum.Material.Metal, effet = "Discrétion zéro" },

	{ id = "emote_salut", onglet = "emotes", nom = "Coucou", prix = 80, slot = "emote", anim = 507770239, effet = "Touche B" },
	{ id = "emote_rire", onglet = "emotes", nom = "Fou rire", prix = 120, slot = "emote", anim = 507770818, effet = "Touche B" },
	{ id = "emote_hourra", onglet = "emotes", nom = "Hourra", prix = 120, slot = "emote", anim = 507770677, effet = "Touche B" },
	{ id = "emote_montre", onglet = "emotes", nom = "C'est lui !", prix = 100, slot = "emote", anim = 507770453, effet = "Touche B" },
	{ id = "emote_danse2", onglet = "emotes", nom = "Danse du bac", prix = 250, slot = "emote", anim = 507776043, boucle = true, effet = "Touche B" },
	{ id = "emote_danse3", onglet = "emotes", nom = "Danse du butin", prix = 350, slot = "emote", anim = 507777268, boucle = true, effet = "Touche B" },

	-- Visibles à la décharge et sur le podium, jamais pendant la partie : ils trahiraient les ratons.
	{ id = "effet_mouches", onglet = "effets", nom = "Nuage de mouches", prix = 150, slot = "effet", couleur = rgb(20, 18, 24), effet = "À la décharge" },
	{ id = "effet_etincelles", onglet = "effets", nom = "Étincelles violettes", prix = 300, slot = "effet", couleur = rgb(178, 96, 255), lumineux = true, effet = "À la décharge" },
	{ id = "effet_braises", onglet = "effets", nom = "Braises", prix = 450, slot = "effet", couleur = rgb(255, 96, 30), lumineux = true, effet = "À la décharge" },
	{ id = "effet_billets", onglet = "effets", nom = "Pluie de billets", prix = 700, slot = "effet", couleur = rgb(96, 214, 100), effet = "À la décharge" },

	-- Mouvements seulement : la vitesse ne change pas. { repos, marche, course } du catalogue officiel Roblox.
	{ id = "allure_zombie", onglet = "animations", nom = "Démarche zombie", prix = 400, slot = "demarche", anims = { 616158929, 616168032, 616163682 }, effet = "Repos, marche et course" },
	{ id = "allure_ninja", onglet = "animations", nom = "Démarche ninja", prix = 500, slot = "demarche", anims = { 656117400, 656121766, 656118852 }, effet = "Repos, marche et course" },
	{ id = "allure_robot", onglet = "animations", nom = "Démarche robot", prix = 400, slot = "demarche", anims = { 616088211, 616095330, 616091570 }, effet = "Repos, marche et course" },
	{ id = "allure_cartoon", onglet = "animations", nom = "Démarche cartoon", prix = 450, slot = "demarche", anims = { 742637544, 742640026, 742638842 }, effet = "Repos, marche et course" },

	{ id = "chaussettes", onglet = "pratique", nom = "Chaussettes", prix = 60, conso = true, effet = "Raton : pas entendus de 40 % moins loin" },
	{ id = "energie", onglet = "pratique", nom = "Boisson volée", prix = 50, conso = true, effet = "Raton : tu cours 40 % plus longtemps" },
	{ id = "fromage", onglet = "pratique", nom = "Fromage", prix = 60, conso = true, effet = "Raton (touche H) : rend un cœur" },
	{ id = "crochet", onglet = "pratique", nom = "Crochet", prix = 120, conso = true, effet = "Raton : ouvre ta propre cage, une fois" },
	{ id = "boule", onglet = "pratique", nom = "Boule puante", prix = 90, conso = true, effet = "Raton (touche T) : le cerf s'étouffe 2 s" },
	{ id = "cafe", onglet = "pratique", nom = "Café noir", prix = 60, conso = true, effet = "Cerf : réveillé 3 s plus tôt" },
	{ id = "ticket", onglet = "pratique", nom = "Rôle : le cerf", prix = 400, conso = true, effet = "Tu es le cerf à la prochaine partie" },
}
-- Rareté : seulement l'allure et le prix, jamais un avantage. Les consommables n'en ont pas.
C.Raretes = { { "COMMUN", rgb(150, 146, 156) }, { "RARE", rgb(74, 140, 214) }, { "ÉPIQUE", rgb(160, 84, 255) }, { "LÉGENDAIRE", rgb(255, 184, 74) } }
function C.rarete(a)
	return not a.conso and C.Raretes[(a.passe or a.prix >= 700) and 4 or a.prix >= 400 and 3 or a.prix >= 200 and 2 or 1] or nil
end
C.Essai = { pelage = true, tete = true, visage = true, effet = true, demarche = true, emote = true } -- ce qui se voit sur la place
C.ParId = {}
for _, a in C.Articles do
	C.ParId[a.id] = a
end
return C
