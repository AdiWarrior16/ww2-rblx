-- ModuleScript | ServerScriptService > Services > AbilityService
-- Recon = Spot, Officer = Rally, Artillery = Barrage. Key [E] on the client.
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Workspace = game:GetService("Workspace")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Config = require(Shared.Config)
local RoleData = require(Shared.RoleData)
local Remotes = require(Shared.Remotes)
local Services = script.Parent
local CombatService = require(Services.CombatService)
local TeamService = require(Services.TeamService)

local AbilityService = {}
local cooldowns = {} -- [player] = os.clock() when ready

local function aliveParts(player)
	local char = player.Character
	local hum = char and char:FindFirstChildOfClass("Humanoid")
	local hrp = char and char:FindFirstChild("HumanoidRootPart")
	if hum and hrp and hum.Health > 0 then return char, hum, hrp end
end

local function doSpot(player, dir)
	if typeof(dir) ~= "Vector3" or dir.Magnitude < 0.1 then return end
	dir = dir.Unit
	local char = aliveParts(player)
	local head = char and char:FindFirstChild("Head")
	if not head then return end

	local found = {}
	for _, other in Players:GetPlayers() do
		if other.Team ~= player.Team then
			local oc, _, ohrp = aliveParts(other)
			if oc then
				local to = ohrp.Position - head.Position
				if to.Magnitude <= Config.SpotRange and to.Unit:Dot(dir) > Config.SpotCone then
					local params = RaycastParams.new()
					params.FilterDescendantsInstances = { char }
					params.RespectCanCollide = true
					local hit = Workspace:Raycast(head.Position, to, params)
					if not hit or hit.Instance:IsDescendantOf(oc) then
						table.insert(found, oc)
						if #found >= 6 then break end -- Roblox draws max ~31 Highlights
					end
				end
			end
		end
	end

	for _, p in Players:GetPlayers() do
		if p.Team == player.Team then
			Remotes.SpotFx:FireClient(p, found)
		end
	end
	if #found == 0 then Remotes.Announce:FireClient(player, "No enemies spotted.") end
end

local function doRally(player)
	local _, _, hrp = aliveParts(player)
	if not hrp then return end
	for _, p in Players:GetPlayers() do
		if p.Team == player.Team then
			local _, hum, phrp = aliveParts(p)
			if hum and (phrp.Position - hrp.Position).Magnitude <= Config.RallyRadius then
				hum.Health = math.min(hum.MaxHealth, hum.Health + Config.RallyHeal)
				Remotes.Announce:FireClient(p, "Rallied by your officer!")
			end
		end
	end
end

local function explode(attacker, pos)
	local e = Instance.new("Explosion")
	e.Position = pos
	e.BlastRadius = Config.BlastRadius
	e.BlastPressure = 0                -- visual only, no physics push
	e.DestroyJointRadiusPercent = 0    -- IMPORTANT: otherwise it kills characters instantly
	e.ExplosionType = Enum.ExplosionType.NoCraters
	e.Parent = Workspace
	for _, p in Players:GetPlayers() do
		local _, hum, hrp = aliveParts(p)
		if hum then
			local d = (hrp.Position - pos).Magnitude
			if d <= Config.BlastRadius then
				CombatService.applyDamage(attacker, hum, Config.BlastDamage * (1 - d / Config.BlastRadius), false)
			end
		end
	end
end

local function doArtillery(player, target)
	if typeof(target) ~= "Vector3" or target ~= target then return false end
	local _, _, hrp = aliveParts(player)
	if not hrp or (target - hrp.Position).Magnitude > Config.ArtilleryRange then
		Remotes.Announce:FireClient(player, "Target out of range.")
		return false
	end
	TeamService.announce(nil, "Artillery barrage incoming!")
	task.delay(Config.ArtilleryDelay, function()
		local rp = RaycastParams.new()
		rp.RespectCanCollide = true
		for _ = 1, Config.ArtilleryShells do
			local a, r = math.random() * math.pi * 2, math.sqrt(math.random()) * Config.ArtilleryRadius
			local pos = target + Vector3.new(math.cos(a) * r, 0, math.sin(a) * r)
			local ground = Workspace:Raycast(pos + Vector3.new(0, 200, 0), Vector3.new(0, -400, 0), rp)
			if ground then pos = ground.Position end
			explode(player, pos)
			task.wait(0.35)
		end
	end)
	return true
end

local function onUseAbility(player, payload)
	if Workspace:GetAttribute("MatchState") ~= "Playing" then return end
	local roleName = player:GetAttribute("ActiveRole")
	local role = roleName and RoleData.Roles[roleName]
	if not role or not role.Ability then return end
	if os.clock() < (cooldowns[player] or 0) then return end
	if not aliveParts(player) then return end

	local used = true
	if role.Ability == "Spot" then doSpot(player, payload)
	elseif role.Ability == "Rally" then doRally(player)
	elseif role.Ability == "Artillery" then used = doArtillery(player, payload) end

	if used then cooldowns[player] = os.clock() + role.AbilityCooldown end
end

function AbilityService.init()
	Remotes.UseAbility.OnServerEvent:Connect(onUseAbility)
	Players.PlayerRemoving:Connect(function(p) cooldowns[p] = nil end)
end

return AbilityService
