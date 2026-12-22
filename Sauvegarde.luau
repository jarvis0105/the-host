-- Trash Bandits — lecture et écriture des sauvegardes. À mettre dans ServerScriptService (ModuleScript nommé Sauvegarde).
-- Un seul serveur à la fois tient la fiche d'un joueur (verrou) : passer d'un serveur à l'autre ne peut ni dupliquer ni perdre des pièces.
-- `magasin` est passé en argument : les tests utilisent un faux magasin.
local S = {}
S.BAIL = 150 -- secondes : au-delà, le verrou d'un serveur planté ne compte plus (les serveurs vivants le renouvellent toutes les minutes)

-- Renvoie la fiche ; nil si un autre serveur la tient encore ou si Roblox ne répond pas ; « neuve » en second si elle vient d'être créée.
function S.prendre(magasin, cle, serveur, userId)
	local fiche
	local ok, err = pcall(function()
		magasin:UpdateAsync(cle, function(d)
			fiche = nil -- la fonction peut être rappelée
			d = d or {}
			local v = d.verrou
			if v and v.serveur ~= serveur and os.time() - v.heure < S.BAIL then
				return nil -- on n'écrit rien
			end
			d.verrou = { serveur = serveur, heure = os.time() }
			fiche = d
			return d, { userId }
		end)
	end)
	if not ok then
		warn("Chargement raté : " .. tostring(err))
		return nil
	end
	return fiche
end

-- Écrit la fiche si ce serveur la tient toujours. liberer : le joueur s'en va, le prochain serveur peut la prendre.
function S.ecrire(magasin, cle, serveur, userId, fiche, liberer)
	local ecrit = false
	local ok, err = pcall(function()
		magasin:UpdateAsync(cle, function(d)
			ecrit = false
			if not (d and d.verrou and d.verrou.serveur == serveur) then
				return nil
			end
			local n = table.clone(fiche)
			n.verrou = not liberer and { serveur = serveur, heure = os.time() } or nil
			ecrit = true
			return n, { userId }
		end)
	end)
	if not ok then
		warn("Sauvegarde ratée : " .. tostring(err))
	end
	return ok and ecrit
end
return S
