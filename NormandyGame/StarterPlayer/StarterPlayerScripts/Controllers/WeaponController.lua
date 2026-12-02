-- ModuleScript | StarterPlayerScripts > Controllers > WeaponController
-- Click / touch button = fire, R = reload. Hits are decided by the server.
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local ContextActionService = game:GetService("ContextActionService")
local Debris = game:GetService("Debris")
local Workspace = game:GetService("Workspace")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Remotes = require(Shared:WaitForChild("Remotes"))
local WeaponData = require(Shared:WaitForChild("WeaponData"))

local player = Players.LocalPlayer
local WeaponController = {}

local equipped = nil -- { tool, id, data }
local firing = false
local blocked = false
local lastShot = 0

local fxFolder = Instance.new("Folder")
fxFolder.Name = "Fx"
fxFolder.Parent = Workspace

function WeaponController.setBlocked(value)
	blocked = value
	if value then firing = false end
end

local function drawTracer(a, b, color, thickness)
	local len = (b - a).Magnitude
	if len < 1 then return end
	local p = Instance.new("Part")
	p.Anchored = true
	p.CanCollide, p.CanQuery, p.CanTouch, p.CastShadow = false, false, false, false
	p.Material = Enum.Material.Neon
	p.Color = color or Color3.fromRGB(255, 225, 130)
	local t = thickness or 0.08
	p.Size = Vector3.new(t, t, len)
	p.CFrame = CFrame.lookAt(a, b) * CFrame.new(0, 0, -len / 2)
	p.Parent = fxFolder
	Debris:AddItem(p, 0.06)
end

local function getAim()
	local char = player.Character
	local cam = Workspace.CurrentCamera
	local screenPos
	if UserInputService.TouchEnabled and not UserInputService.MouseEnabled then
		screenPos = cam.ViewportSize / 2
	else
		screenPos = UserInputService:GetMouseLocation()
	end
	local ray = cam:ViewportPointToRay(screenPos.X, screenPos.Y)
	local params = RaycastParams.new()
	params.FilterType = Enum.RaycastFilterType.Exclude
	params.FilterDescendantsInstances = { char, fxFolder }
	params.RespectCanCollide = true
	local hit = Workspace:Raycast(ray.Origin, ray.Direction * 1000, params)
	local target = hit and hit.Position or (ray.Origin + ray.Direction * 1000)
	local handle = equipped.tool:FindFirstChild("Handle")
	local origin = handle and handle.Position or char.Head.Position
	return origin, (target - origin).Unit, target
end

local function tryFire()
	if not equipped or blocked then return end
	local tool, data = equipped.tool, equipped.data
	local now = os.clock()
	if now - lastShot < data.FireRate or tool:GetAttribute("Reloading") then return end

	if (tool:GetAttribute("Mag") or 0) <= 0 then
		if (tool:GetAttribute("Reserve") or 0) > 0 then
			Remotes.ReloadWeapon:FireServer(equipped.id)
		end
		return
	end

	lastShot = now
	local origin, dir, target = getAim()
	Remotes.FireWeapon:FireServer(equipped.id, origin, dir)

	local endPos = origin + dir * data.Range
	if (target - origin).Magnitude < data.Range then endPos = target end
	drawTracer(origin, endPos, data.TracerColor, data.TracerSize)

	if not data.Auto then firing = false end -- semi-auto: one shot per click
end

local function unbindAll()
	ContextActionService:UnbindAction("WW2_Fire")
	ContextActionService:UnbindAction("WW2_Reload")
end

local function onEquipped(tool)
	local id = tool:GetAttribute("WeaponId")
	local data = id and WeaponData[id]
	if not data then return end
	equipped = { tool = tool, id = id, data = data }
	firing = false

	ContextActionService:BindAction("WW2_Fire", function(_, state)
		if state == Enum.UserInputState.Begin then
			firing = true
			tryFire()
		else
			firing = false
		end
		return Enum.ContextActionResult.Pass
	end, true, Enum.UserInputType.MouseButton1)

	ContextActionService:BindAction("WW2_Reload", function(_, state)
		if state == Enum.UserInputState.Begin and equipped then
			Remotes.ReloadWeapon:FireServer(equipped.id)
		end
		return Enum.ContextActionResult.Pass
	end, true, Enum.KeyCode.R)

	ContextActionService:SetTitle("WW2_Fire", "Fire")
	ContextActionService:SetTitle("WW2_Reload", "R")
end

local function onUnequipped(tool)
	if equipped and equipped.tool == tool then
		equipped = nil
		firing = false
		unbindAll()
	end
end

local function hookCharacter(char)
	equipped, firing = nil, false
	unbindAll()
	char.ChildAdded:Connect(function(c)
		if c:IsA("Tool") then onEquipped(c) end
	end)
	char.ChildRemoved:Connect(function(c)
		if c:IsA("Tool") then onUnequipped(c) end
	end)
	for _, c in char:GetChildren() do
		if c:IsA("Tool") then onEquipped(c) end
	end
end

function WeaponController.init()
	player.CharacterAdded:Connect(hookCharacter)
	if player.Character then hookCharacter(player.Character) end

	RunService.RenderStepped:Connect(function()
		if firing and equipped and equipped.data.Auto then tryFire() end
	end)

	Remotes.ShotFx.OnClientEvent:Connect(function(weaponId, a, b)
		local d = WeaponData[weaponId]
		if d then drawTracer(a, b, d.TracerColor, d.TracerSize) end
	end)
end

return WeaponController
