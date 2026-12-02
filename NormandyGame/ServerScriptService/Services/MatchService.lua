-- ModuleScript | ServerScriptService > Services > MatchService
-- Round loop: Waiting -> Intermission -> Playing -> Ended.
-- State is published as Workspace attributes: MatchState, TimeLeft, AlliedTickets, Winner.
local Players = game:GetService("Players")
local Workspace = game:GetService("Workspace")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Config = require(ReplicatedStorage:WaitForChild("Shared").Config)
local Services = script.Parent
local TeamService = require(Services.TeamService)
local SpawnService = require(Services.SpawnService)
local BoatService = require(Services.BoatService)
local ObjectiveService = require(Services.ObjectiveService)

local MatchService = {}
local state = "Waiting"
local winner = nil

local function setState(s)
	state = s
	Workspace:SetAttribute("MatchState", s)
end

local function setWinner(team)
	if state == "Playing" and not winner then winner = team end
end

local function teamCounts()
	local a, x = 0, 0
	for _, p in Players:GetPlayers() do
		if p.Team and p.Team.Name == "Allies" then a += 1 elseif p.Team then x += 1 end
	end
	return a, x
end

local function spawnEveryoneInLobby()
	for _, p in Players:GetPlayers() do
		task.spawn(SpawnService.spawnPlayer, p, "Lobby")
	end
end

function MatchService.onPlayerJoined(player)
	SpawnService.spawnPlayer(player, state == "Playing" and "Battle" or "Lobby")
end

local function onDied(player)
	local ls = player:FindFirstChild("leaderstats")
	local deaths = ls and ls:FindFirstChild("Deaths")
	if deaths then deaths.Value += 1 end

	if state == "Playing" and player.Team and player.Team.Name == "Allies" then
		local tickets = (Workspace:GetAttribute("AlliedTickets") or 0) - 1
		Workspace:SetAttribute("AlliedTickets", math.max(0, tickets))
		if tickets <= 0 then setWinner("Axis") end
	end

	task.delay(Config.RespawnTime, function()
		if not player.Parent then return end
		if state == "Playing" then
			if not winner then SpawnService.spawnPlayer(player, "Battle") end
		else
			SpawnService.spawnPlayer(player, "Lobby")
		end
	end)
end

local function startRound()
	winner = nil
	Workspace:SetAttribute("Winner", "")
	Workspace:SetAttribute("AlliedTickets", Config.AlliedTickets)
	ObjectiveService.reset()
	setState("Playing")
	TeamService.announce(nil, "Operation Overlord begins!")

	local pending, wave = 0, {}
	for _, p in Players:GetPlayers() do
		pending += 1
		task.spawn(function()
			local allied = p.Team and p.Team.Name == "Allies"
			local useBoat = allied and Config.UseBoats
			local char = SpawnService.spawnPlayer(p, useBoat and "Boat" or "Battle")
			if useBoat and char then table.insert(wave, p) end
			pending -= 1
		end)
	end
	while pending > 0 do task.wait() end

	if Config.UseBoats then BoatService.launchWave(wave) end
end

local function playRound()
	local endTime = os.clock() + Config.RoundTime
	while state == "Playing" and not winner do
		Workspace:SetAttribute("TimeLeft", math.max(0, math.floor(endTime - os.clock())))
		ObjectiveService.step(1)
		if os.clock() >= endTime then setWinner("Axis") end
		if Config.EndIfTeamEmpty then
			local a, x = teamCounts()
			if a == 0 then setWinner("Axis") elseif x == 0 then setWinner("Allies") end
		end
		task.wait(1)
	end
end

local function endRound()
	local w = winner or "Axis"
	setState("Ended")
	Workspace:SetAttribute("Winner", w)
	TeamService.announce(nil, w == "Allies" and "The Allies have taken the beach!" or "Germany holds the line!")
	task.wait(Config.EndScreenTime)
	BoatService.cleanup()
	spawnEveryoneInLobby()
end

function MatchService.init()
	SpawnService.Died.Event:Connect(onDied)
	ObjectiveService.AllCaptured.Event:Connect(function() setWinner("Allies") end)
	setState("Waiting")
end

function MatchService.run()
	while true do
		setState("Waiting")
		Workspace:SetAttribute("TimeLeft", 0)
		while #Players:GetPlayers() < Config.MinPlayersToStart do task.wait(1) end

		setState("Intermission")
		local ok = true
		for t = Config.IntermissionTime, 1, -1 do
			if #Players:GetPlayers() < Config.MinPlayersToStart then ok = false break end
			Workspace:SetAttribute("TimeLeft", t)
			task.wait(1)
		end

		if ok then
			startRound()
			playRound()
			endRound()
		end
	end
end

return MatchService
