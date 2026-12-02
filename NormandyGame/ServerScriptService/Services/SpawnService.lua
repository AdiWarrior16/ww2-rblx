-- ModuleScript | ServerScriptService > Services > SpawnService
local Workspace = game:GetService("Workspace")
local Debris = game:GetService("Debris")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Config = require(ReplicatedStorage:WaitForChild("Shared").Config)
local Services = script.Parent
local LoadoutService = require(Services.LoadoutService)
local ObjectiveService = require(Services.ObjectiveService)

local SpawnService = {}
SpawnService.Died = Instance.new("BindableEvent") -- fires (player) when a spawned character dies

local function spawnFolder(name)
	local map = Workspace:FindFirstChild("Map")
	local spawns = map and map:FindFirstChild("Spawns")
	return spawns and name and spawns:FindFirstChild(name)
end

local function randomOn(part)
	local s = part.Size
	return part.CFrame * CFrame.new((math.random() - 0.5) * s.X, s.Y / 2 + 3, (math.random() - 0.5) * s.Z)
end

local function pickCFrame(player, mode)
	local teamName = player.Team and player.Team.Name
	local folder = (mode == "Lobby" and spawnFolder("Lobby")) or spawnFolder(teamName) or spawnFolder("Lobby")
	if not folder then return nil end

	local candidates, all = {}, {}
	for _, part in folder:GetChildren() do
		if part:IsA("BasePart") then
			table.insert(all, part)
			local limit = part:GetAttribute("ActiveUntilCaptured")
			if not limit or not ObjectiveService.isCaptured(limit) then
				table.insert(candidates, part)
			end
		end
	end
	if #candidates == 0 then candidates = all end
	if #candidates == 0 then return nil end
	return randomOn(candidates[math.random(#candidates)])
end

-- mode: "Lobby" | "Battle" | "Boat" (Boat = BoatService places the player)
function SpawnService.spawnPlayer(player, mode)
	if not player.Parent then return nil end
	player:LoadCharacter()
	local char = player.Character
	local hum = char and char:WaitForChild("Humanoid", 5)
	if not hum then return nil end

	LoadoutService.give(player)

	if mode ~= "Boat" then
		local cf = pickCFrame(player, mode)
		if cf then char:PivotTo(cf) end
		if mode == "Battle" and Config.SpawnProtection > 0 then
			local ff = Instance.new("ForceField")
			ff.Visible = false
			ff.Parent = char
			Debris:AddItem(ff, Config.SpawnProtection)
		end
	end

	hum.Died:Once(function()
		SpawnService.Died:Fire(player)
	end)
	return char
end

return SpawnService
