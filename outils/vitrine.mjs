// tous les butins et projectiles, posés en rang
import fs from"fs";import*as M from"./monde.mjs";
M.modeles();
let h=fs.readFileSync("../Hub.luau","utf8"),p=fs.readFileSync("../Partie.luau","utf8");
const i=p.indexOf("	local BUTINS = {"),j=p.indexOf("	local function hauteurSol(p)");
const src=`local V, M = Vector3.new, Enum.Material
local Bo, Cy = Enum.PartType.Ball, Enum.PartType.Cylinder
local rgb = Color3.fromRGB
local VIOLET, ROUGE, VERT, NOIR = rgb(168, 92, 255), rgb(224, 24, 44), rgb(92, 220, 96), rgb(22, 18, 28)
local DEBOUT = CFrame.Angles(0, 0, math.rad(90))
${p.slice(i,j)}
local PROJ = (function() ${h.slice(h.indexOf("local PROJECTILES = {}"),h.indexOf("-- Les lieux : la même charpente"))} return PROJECTILES end)()
local d = Instance.new("Folder") d.Name = "Vitrine" d.Parent = workspace
local function poser(l, x, y, z, a)
	for _, q in ipairs(l) do
		local s = Instance.new("Part")
		s.Size, s.Color, s.Material = q[1], q[3], q[4] or M.SmoothPlastic
		s.CFrame = CFrame.new(x, y, z) * CFrame.Angles(0, a or 0, 0) * CFrame.new(q[2]) * (q[6] == true and DEBOUT or q[6] or CFrame.identity)
		if q[5] == Bo and not (q[1].X == q[1].Y and q[1].Y == q[1].Z) then local m = Instance.new("SpecialMesh") m.MeshType = Enum.MeshType.Sphere m.Parent = s elseif q[5] then s.Shape = q[5] end
		s.Name = "Piece" s.Parent = d
	end
end
poser(DIADEME[4], -7.6, 4.4, 0, 0.15)
for k, n in { "Vase", "Casserole", "Canard", "Reveil", "Citrouille" } do poser(PROJ[n], -4.4 + (k - 1) * 2.7, 4.4, 0, n == "Canard" and -0.9 or 0.35) end
for k = 13, #BUTINS do poser(BUTINS[k][4], -8 + (k - 13) * 2.3, 1.1, 0, 0.35) end
`;
M.charger("Vitrine",src,M.scr);const o=M.exporter(M.workspace.FindFirstChild("Vitrine"),"vitrine.json");console.log(o.length,JSON.stringify(o.find(x=>1)));
