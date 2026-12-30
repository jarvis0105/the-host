// armes.mjs : les quatre armes en rang, exportées pour affiche.py (armes_v.json)
import fs from"fs";import*as M from"./monde.mjs";const h=fs.readFileSync("../Hub.luau","utf8"),a=h.indexOf("local PROJECTILES = {}"),b=h.indexOf("---------------------------------------------------------------- Scènes de fin",a);
M.charger("Armes",`${h.slice(a,b)}
local d = Instance.new("Folder") d.Name = "Rang" d.Parent = workspace
for k, n in { "Pistolet", "Taser", "Batte", "Extincteur" } do
	for _, q in ipairs(PROJECTILES[n]) do
		local s = Instance.new("Part")
		s.Size, s.Color, s.Material = q[1], q[3], q[4]
		s.CFrame = CFrame.new(-4 + (k - 1) * 2.6, k < 3 and 1.6 or 1.9, 0) * CFrame.Angles(0, k < 3 and -1.15 or 0.4, 0) * CFrame.new(q[2]) * (q[6] or CFrame.identity)
		if q[5] then s.Shape = q[5] end
		s.Name = "Piece" s.Parent = d
	end
end`,M.scr);console.log(M.exporter(M.workspace.FindFirstChild("Rang"),"armes_v.json").length);
