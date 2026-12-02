-- ModuleScript | ServerScriptService > Services > ObjectiveService
-- Capture zones = Parts in Workspace > Map > Objectives. Attributes on each Part:
--   Order (number), Radius (number, default 40), DisplayName (string)
local Players = game:GetService("Players")
local Workspace = game:GetService("Workspace")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Config = require(Shared.Config)
local TeamService = require(script.Parent.TeamService)

local ObjectiveService = {}
ObjectiveService.AllCaptured = Instance.new("BindableEvent")

local objectives = {}

local function refreshVisual(o)
	o.part:SetAttribute("Progress", math.floor(o.progress))
	o.part:SetAttribute("Owner", o.captured and "Allies" or "Axis")
	if o.captured then
		o.part.Color = Color3.fromRGB(70, 120, 255)
	elseif o.progress > 0 then
		o.part.Color = Color3.fromRGB(240, 200, 60)
	else
		o.part.Color = Color3.fromRGB(150, 150, 150)
	end
end

function ObjectiveService.init()
	local map = Workspace:WaitForChild("Map", 30)
	local folder = map and map:WaitForChild("Objectives", 30)
	if not folder then
		warn("[ObjectiveService] Workspace.Map.Objectives not found")
		return
	end
	for _, part in folder:GetChildren() do
		if part:IsA("BasePart") then
			table.insert(objectives, {
				part = part,
				order = part:GetAttribute("Order") or (#objectives + 1),
				radius = part:GetAttribute("Radius") or 40,
				name = part:GetAttribute("DisplayName") or part.Name,
				progress = 0,
				captured = false,
			})
		end
	end
	table.sort(objectives, function(a, b) return a.order < b.order end)
	ObjectiveService.reset()
end

function ObjectiveService.reset()
	for _, o in objectives do
		o.progress, o.captured = 0, false
		o.part:SetAttribute("Active", false)
		refreshVisual(o)
	end
end

function ObjectiveService.isCaptured(order)
	for _, o in objectives do
		if o.order == order then return o.captured end
	end
	return false
end

local function countInside(o)
	local allies, axis = 0, 0
	for _, p in Players:GetPlayers() do
		local char = p.Character
		local hum = char and char:FindFirstChildOfClass("Humanoid")
		local hrp = char and char:FindFirstChild("HumanoidRootPart")
		if hum and hrp and hum.Health > 0 and p.Team then
			local d = hrp.Position - o.part.Position
			if Vector3.new(d.X, 0, d.Z).Magnitude <= o.radius then
				if p.Team.Name == "Allies" then allies += 1 else axis += 1 end
			end
		end
	end
	return allies, axis
end

-- called once per second by MatchService while a round is running
function ObjectiveService.step(dt)
	if #objectives == 0 then return end
	local firstOpen
	for _, o in objectives do
		if not o.captured then firstOpen = firstOpen or o end
	end
	if not firstOpen then return end

	for _, o in objectives do
		if not o.captured then
			local active = (not Config.SequentialObjectives) or o == firstOpen
			o.part:SetAttribute("Active", active)
			if active then
				local allies, axis = countInside(o)
				local net = math.clamp(allies - axis, -Config.CaptureMaxNet, Config.CaptureMaxNet)
				o.progress = math.clamp(o.progress + net * Config.CaptureRate * dt, 0, 100)
				if o.progress >= 100 then
					o.captured = true
					o.part:SetAttribute("Active", false)
					TeamService.announce(nil, "Allies captured " .. o.name .. "!")
				end
				refreshVisual(o)
			end
		end
	end

	for _, o in objectives do
		if not o.captured then return end
	end
	ObjectiveService.AllCaptured:Fire()
end

return ObjectiveService
