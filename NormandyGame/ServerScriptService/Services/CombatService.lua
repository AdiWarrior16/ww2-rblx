-- ModuleScript | ServerScriptService > Services > CombatService
-- Server-authoritative hitscan. The client only says "I fired from here, in this direction".
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Workspace = game:GetService("Workspace")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Config = require(Shared.Config)
local WeaponData = require(Shared.WeaponData)
local Remotes = require(Shared.Remotes)

local CombatService = {}
local lastShot = setmetatable({}, { __mode = "k" }) -- tool -> os.clock()

local function addKill(attacker)
	local ls = attacker:FindFirstChild("leaderstats")
	local kills = ls and ls:FindFirstChild("Kills")
	if kills then kills.Value += 1 end
end

-- Shared by guns and abilities. Returns true if the target died.
function CombatService.applyDamage(attacker, hum, amount, headshot)
	if hum.Health <= 0 or amount <= 0 then return false end
	local victim = Players:GetPlayerFromCharacter(hum.Parent)
	if attacker and victim and victim ~= attacker and victim.Team == attacker.Team then
		return false -- no friendly fire
	end
	local before = hum.Health
	hum:TakeDamage(amount) -- respects ForceFields
	local dealt = hum.Health < before
	local killed = dealt and hum.Health <= 0
	if attacker and victim ~= attacker then
		if killed then addKill(attacker) end
		if dealt then Remotes.Hitmarker:FireClient(attacker, killed, headshot == true) end
	end
	return killed
end

local function spread(dir, degrees)
	if degrees <= 0 then return dir end
	local r = math.rad(degrees)
	local cf = CFrame.lookAt(Vector3.zero, dir) * CFrame.Angles((math.random() - 0.5) * r * 2, (math.random() - 0.5) * r * 2, 0)
	return cf.LookVector
end

local function equippedTool(player, weaponId)
	local char = player.Character
	local hum = char and char:FindFirstChildOfClass("Humanoid")
	if not hum or hum.Health <= 0 then return nil end
	local tool = char:FindFirstChildOfClass("Tool")
	if not tool or tool:GetAttribute("WeaponId") ~= weaponId then return nil end
	return tool, char
end

local function onFire(player, weaponId, origin, direction)
	if typeof(weaponId) ~= "string" or typeof(origin) ~= "Vector3" or typeof(direction) ~= "Vector3" then return end
	local mag = direction.Magnitude
	if mag < 0.1 or mag ~= mag or origin.Magnitude ~= origin.Magnitude then return end
	if Workspace:GetAttribute("MatchState") ~= "Playing" then return end

	local data = WeaponData[weaponId]
	if not data then return end
	local tool, char = equippedTool(player, weaponId)
	if not tool then return end

	local head = char:FindFirstChild("Head")
	if not head or (head.Position - origin).Magnitude > Config.MaxOriginOffset then return end
	if tool:GetAttribute("Reloading") or (tool:GetAttribute("Mag") or 0) <= 0 then return end

	local now = os.clock()
	if now - (lastShot[tool] or 0) < data.FireRate * 0.85 then return end
	lastShot[tool] = now
	tool:SetAttribute("Mag", tool:GetAttribute("Mag") - 1)

	local params = RaycastParams.new()
	params.FilterType = Enum.RaycastFilterType.Exclude
	params.FilterDescendantsInstances = { char }
	params.RespectCanCollide = true
	params.IgnoreWater = true

	local unit = direction.Unit
	local endPos = origin + unit * data.Range
	for _ = 1, data.Pellets do
		local d = spread(unit, data.Spread)
		local result = Workspace:Raycast(origin, d * data.Range, params)
		endPos = result and result.Position or (origin + d * data.Range)
		if result then
			local model = result.Instance:FindFirstAncestorOfClass("Model")
			local hum = model and model:FindFirstChildOfClass("Humanoid")
			if hum then
				local dist = (result.Position - origin).Magnitude
				local t = math.clamp((dist - data.FalloffStart) / math.max(1, data.Range - data.FalloffStart), 0, 1)
				local isHead = result.Instance.Name == "Head"
				local dmg = data.Damage * (1 - t * 0.5) * (isHead and data.HeadMult or 1)
				CombatService.applyDamage(player, hum, dmg, isHead)
			end
		end
	end

	-- cosmetic tracer for nearby players (the shooter draws their own)
	for _, other in Players:GetPlayers() do
		if other ~= player and other.Character then
			local hrp = other.Character:FindFirstChild("HumanoidRootPart")
			if hrp and (hrp.Position - origin).Magnitude <= Config.FxRange then
				Remotes.ShotFx:FireClient(other, weaponId, origin, endPos)
			end
		end
	end
end

local function onReload(player, weaponId)
	if typeof(weaponId) ~= "string" then return end
	local data = WeaponData[weaponId]
	local tool = data and equippedTool(player, weaponId)
	if not tool then return end
	local mag, reserve = tool:GetAttribute("Mag") or 0, tool:GetAttribute("Reserve") or 0
	if tool:GetAttribute("Reloading") or mag >= data.MagSize or reserve <= 0 then return end

	tool:SetAttribute("Reloading", true)
	task.delay(data.ReloadTime, function()
		-- cancelled if the weapon was holstered / the player died
		if tool.Parent ~= player.Character then
			tool:SetAttribute("Reloading", false)
			return
		end
		local m, r = tool:GetAttribute("Mag") or 0, tool:GetAttribute("Reserve") or 0
		local take = math.min(data.MagSize - m, r)
		tool:SetAttribute("Mag", m + take)
		tool:SetAttribute("Reserve", r - take)
		tool:SetAttribute("Reloading", false)
	end)
end

function CombatService.init()
	Remotes.FireWeapon.OnServerEvent:Connect(onFire)
	Remotes.ReloadWeapon.OnServerEvent:Connect(onReload)
end

return CombatService
