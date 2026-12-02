-- ModuleScript | ServerScriptService > Services > LoadoutService
-- Gives a player their role's weapons. Ammo lives in Tool attributes (Mag / Reserve / Reloading),
-- which the server owns and replicates to the client automatically.
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ServerStorage = game:GetService("ServerStorage")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Config = require(Shared.Config)
local RoleData = require(Shared.RoleData)
local WeaponData = require(Shared.WeaponData)

local LoadoutService = {}

-- Stand-in until you import your own Blender models into ServerStorage > Weapons
local function placeholderTool()
	local tool = Instance.new("Tool")
	tool.RequiresHandle = true
	local handle = Instance.new("Part")
	handle.Name = "Handle"
	handle.Size = Vector3.new(0.3, 0.5, 3)
	handle.Color = Color3.fromRGB(60, 50, 40)
	handle.Material = Enum.Material.Wood
	handle.Parent = tool
	tool.GripForward = Vector3.new(-1, 0, 0)
	tool.GripRight = Vector3.new(0, 1, 0)
	tool.GripUp = Vector3.new(0, 0, 1)
	return tool
end

local function makeTool(id)
	local data = WeaponData[id]
	if not data then return nil end
	local folder = ServerStorage:FindFirstChild("Weapons")
	local template = folder and folder:FindFirstChild(id)
	local tool = template and template:Clone() or placeholderTool()
	tool.Name = data.DisplayName
	tool.CanBeDropped = false
	tool:SetAttribute("WeaponId", id)
	tool:SetAttribute("Mag", data.MagSize)
	tool:SetAttribute("Reserve", data.Reserve)
	tool:SetAttribute("Reloading", false)
	return tool
end

function LoadoutService.give(player)
	local char = player.Character
	local hum = char and char:FindFirstChildOfClass("Humanoid")
	if not hum or not player.Team then return end

	local roleName = player:GetAttribute("Role") or Config.DefaultRole
	if not RoleData.Roles[roleName] then roleName = Config.DefaultRole end
	local role = RoleData.Roles[roleName]
	player:SetAttribute("ActiveRole", roleName) -- the role used for THIS life

	hum.MaxHealth = role.Health
	hum.Health = role.Health
	hum.WalkSpeed = role.WalkSpeed

	local backpack = player:WaitForChild("Backpack")
	for _, t in backpack:GetChildren() do t:Destroy() end

	local first
	for _, id in role.Loadout[player.Team.Name] or {} do
		local tool = makeTool(id)
		if tool then
			tool.Parent = backpack
			first = first or tool
		end
	end
	if first then hum:EquipTool(first) end
end

return LoadoutService
