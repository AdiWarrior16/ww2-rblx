-- Script | ServerScriptService > Main
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

Players.CharacterAutoLoads = false -- we spawn players ourselves

local Shared = ReplicatedStorage:WaitForChild("Shared")
require(Shared:WaitForChild("Remotes")) -- creates the RemoteEvents

local Services = script.Parent:WaitForChild("Services")
local TeamService = require(Services.TeamService)
local ObjectiveService = require(Services.ObjectiveService)
local CombatService = require(Services.CombatService)
local AbilityService = require(Services.AbilityService)
local MatchService = require(Services.MatchService)

TeamService.init()
ObjectiveService.init()
CombatService.init()
AbilityService.init()
MatchService.init()

local function onPlayerAdded(player)
	if TeamService.setupPlayer(player) then
		MatchService.onPlayerJoined(player)
	end
end

Players.PlayerAdded:Connect(onPlayerAdded)
for _, p in Players:GetPlayers() do
	task.spawn(onPlayerAdded, p)
end

MatchService.run() -- never returns
