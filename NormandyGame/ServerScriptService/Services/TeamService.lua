-- ModuleScript | ServerScriptService > Services > TeamService
local Players = game:GetService("Players")
local Teams = game:GetService("Teams")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Config = require(Shared.Config)
local RoleData = require(Shared.RoleData)
local Remotes = require(Shared.Remotes)

local TeamService = { Teams = {} }

function TeamService.roleLimit(role)
	local base = Config.RoleLimits[role]
	if not base then return math.huge end
	return math.max(1, math.floor(base * Config.TeamSize / 24 + 0.5))
end

function TeamService.roleCount(team, role, except)
	local n = 0
	for _, p in Players:GetPlayers() do
		if p ~= except and p.Team == team and p:GetAttribute("Role") == role then
			n += 1
		end
	end
	return n
end

-- teamKey = "Allies" | "Axis" | nil (everyone)
function TeamService.announce(teamKey, text)
	for _, p in Players:GetPlayers() do
		if not teamKey or (p.Team and p.Team.Name == teamKey) then
			Remotes.Announce:FireClient(p, text)
		end
	end
end

local function onSelectRole(player, role)
	if typeof(role) ~= "string" or not RoleData.Roles[role] or not player.Team then return end
	if TeamService.roleCount(player.Team, role, player) >= TeamService.roleLimit(role) then
		Remotes.RoleUpdate:FireClient(player, false, role, "That role is full.")
		return
	end
	player:SetAttribute("Role", role) -- applied on the next spawn
	Remotes.RoleUpdate:FireClient(player, true, role, "")
end

function TeamService.init()
	for key, info in Config.Teams do
		local team = Instance.new("Team")
		team.Name = key
		team.TeamColor = info.Color
		team.AutoAssignable = false
		team.Parent = Teams
		TeamService.Teams[key] = team
	end
	Remotes.SelectRole.OnServerEvent:Connect(onSelectRole)
end

-- returns false if the player was kicked
function TeamService.setupPlayer(player)
	local ls = Instance.new("Folder")
	ls.Name = "leaderstats"
	for _, n in { "Kills", "Deaths" } do
		local v = Instance.new("IntValue")
		v.Name = n
		v.Parent = ls
	end
	ls.Parent = player

	player:SetAttribute("Role", Config.DefaultRole)

	local counts = { Allies = 0, Axis = 0 }
	for _, p in Players:GetPlayers() do
		if p ~= player and p.Team and counts[p.Team.Name] then
			counts[p.Team.Name] += 1
		end
	end
	local key
	if counts.Allies < counts.Axis then
		key = "Allies"
	elseif counts.Axis < counts.Allies then
		key = "Axis"
	else
		key = math.random() < 0.5 and "Allies" or "Axis"
	end
	if counts[key] >= Config.TeamSize then
		player:Kick("This server is full.")
		return false
	end
	player.Team = TeamService.Teams[key]
	return true
end

return TeamService
