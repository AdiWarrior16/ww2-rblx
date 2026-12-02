-- ModuleScript | ServerScriptService > Services > BoatService
-- Seats the Allied players in landing craft and sails them from the sea to the beach.
local Workspace = game:GetService("Workspace")
local ServerStorage = game:GetService("ServerStorage")
local TweenService = game:GetService("TweenService")
local Debris = game:GetService("Debris")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Config = require(ReplicatedStorage:WaitForChild("Shared").Config)
local Services = script.Parent
local TeamService = require(Services.TeamService)
local SpawnService = require(Services.SpawnService)

local BoatService = {}
local activeBoats = {}

-- Welds every part to the PrimaryPart so the whole boat moves when we tween the hull.
local function prepareBoat(boat)
	local hull = boat.PrimaryPart
	hull.Anchored = true
	for _, d in boat:GetDescendants() do
		if d:IsA("BasePart") and d ~= hull then
			local w = Instance.new("WeldConstraint")
			w.Part0 = hull
			w.Part1 = d
			w.Parent = d
			d.Anchored = false
		end
	end
end

-- Simple stand-in boat. Replace with your own model: ServerStorage > HigginsBoat
local function buildPlaceholderBoat()
	local model = Instance.new("Model")
	model.Name = "HigginsBoat"
	local hull = Instance.new("Part")
	hull.Name = "Hull"
	hull.Size = Vector3.new(12, 2, 28)
	hull.Color = Color3.fromRGB(90, 100, 85)
	hull.Material = Enum.Material.Metal
	hull.Anchored = true
	hull.Parent = model
	model.PrimaryPart = hull
	for i = 1, 6 do
		local seat = Instance.new("Seat")
		seat.Name = "Seat" .. i
		seat.Size = Vector3.new(2, 1, 2)
		seat.Anchored = true
		seat.CFrame = hull.CFrame * CFrame.new(i % 2 == 0 and 3 or -3, 1.5, -8 + math.floor((i - 1) / 2) * 7)
		seat.Parent = model
	end
	return model
end

local function getSeats(boat)
	local seats = {}
	for _, d in boat:GetDescendants() do
		if d:IsA("Seat") or d:IsA("VehicleSeat") then table.insert(seats, d) end
	end
	table.sort(seats, function(a, b) return a.Name < b.Name end)
	return seats
end

local function seatPlayer(player, seat)
	local char = player.Character
	local hum = char and char:FindFirstChildOfClass("Humanoid")
	if not hum then return end
	char:PivotTo(seat.CFrame * CFrame.new(0, 2.5, 0))
	hum.JumpHeight = 0
	hum.JumpPower = 0
	if Config.BoatApproachProtection then
		local ff = Instance.new("ForceField")
		ff.Name = "BoatProtection"
		ff.Visible = false
		ff.Parent = char
	end
	if seat:IsA("Seat") then seat:Sit(hum) end
end

local function landRiders(seats, riders)
	for _, seat in seats do
		seat.Disabled = true
		local weld = seat:FindFirstChild("SeatWeld")
		if weld then weld:Destroy() end
	end
	for _, p in riders do
		local char = p.Character
		local hum = char and char:FindFirstChildOfClass("Humanoid")
		if hum then
			hum.Sit = false
			hum.JumpHeight = 7.2
			hum.JumpPower = 50
			hum.Jump = true
			local ff = char:FindFirstChild("BoatProtection")
			if ff then Debris:AddItem(ff, Config.LandingProtection) end
		end
	end
end

local function sail(boat, points, offset, seats, riders)
	local hull = boat.PrimaryPart
	local total = 0
	for i = 2, #points do
		total += (points[i].Position - points[i - 1].Position).Magnitude
	end
	local speed = math.max(1, total) / Config.BoatTravelTime

	for i = 2, #points do
		if not boat.Parent then return end
		local a = points[i - 1].Position + offset
		local b = points[i].Position + offset
		local dist = (b - a).Magnitude
		if dist > 0.1 then
			local goal = CFrame.lookAt(b, b + (b - a))
			local tween = TweenService:Create(hull, TweenInfo.new(dist / speed, Enum.EasingStyle.Linear), { CFrame = goal })
			tween:Play()
			tween.Completed:Wait()
		end
	end
	if not boat.Parent then return end
	landRiders(seats, riders)
	TeamService.announce("Allies", "GO GO GO! Hit the beach!")
	TeamService.announce("Axis", "Allied troops are landing on the beach!")
end

function BoatService.launchWave(players)
	local map = Workspace:FindFirstChild("Map")
	local lanesFolder = map and map:FindFirstChild("BoatLanes")
	if not lanesFolder then
		warn("[BoatService] Workspace.Map.BoatLanes is missing, spawning Allies on the beach instead.")
		for _, p in players do task.spawn(SpawnService.spawnPlayer, p, "Battle") end
		return
	end
	local lanes = lanesFolder:GetChildren()
	table.sort(lanes, function(a, b) return a.Name < b.Name end)

	local template = ServerStorage:FindFirstChild("HigginsBoat")
	local queue = table.clone(players)
	local boatIndex = 0

	while #queue > 0 and boatIndex < Config.BoatCount and #lanes > 0 do
		boatIndex += 1
		local lane = lanes[(boatIndex - 1) % #lanes + 1]
		local points = {}
		for _, wp in lane:GetChildren() do
			if wp:IsA("BasePart") then table.insert(points, wp) end
		end
		table.sort(points, function(a, b) return (tonumber(a.Name) or 0) < (tonumber(b.Name) or 0) end)
		if #points < 2 then
			warn("[BoatService] " .. lane.Name .. " needs at least 2 waypoints named 1, 2, 3...")
			break
		end

		local boat = template and template:Clone() or buildPlaceholderBoat()
		boat.Parent = Workspace
		prepareBoat(boat)

		local offset = points[1].CFrame.RightVector * (math.floor((boatIndex - 1) / #lanes) * Config.BoatLateralSpacing)
		local p1, p2 = points[1].Position + offset, points[2].Position + offset
		boat:PivotTo(CFrame.lookAt(p1, p1 + (p2 - p1)))

		local seats, riders = getSeats(boat), {}
		for _, seat in seats do
			local p = table.remove(queue, 1)
			if not p then break end
			table.insert(riders, p)
			seatPlayer(p, seat)
		end
		table.insert(activeBoats, boat)
		task.spawn(sail, boat, points, offset, seats, riders)
	end

	-- anyone who did not fit in a boat lands as reinforcement on the beach
	for _, p in queue do
		task.spawn(SpawnService.spawnPlayer, p, "Battle")
	end

	TeamService.announce("Allies", "Landing craft are heading for the beach. Hold on!")
	TeamService.announce("Axis", "Allied landing craft spotted! Defend the beach!")
end

function BoatService.cleanup()
	for _, boat in activeBoats do
		if boat.Parent then boat:Destroy() end
	end
	table.clear(activeBoats)
end

return BoatService
