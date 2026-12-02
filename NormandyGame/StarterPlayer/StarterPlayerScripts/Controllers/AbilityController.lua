-- ModuleScript | StarterPlayerScripts > Controllers > AbilityController
-- [E] uses your role ability: Recon = Spot, Officer = Rally, Artillery = Barrage.
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ContextActionService = game:GetService("ContextActionService")
local UserInputService = game:GetService("UserInputService")
local Workspace = game:GetService("Workspace")
local Debris = game:GetService("Debris")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local RoleData = require(Shared:WaitForChild("RoleData"))
local Remotes = require(Shared:WaitForChild("Remotes"))

local player = Players.LocalPlayer
local AbilityController = {}

local function getRay()
	local cam = Workspace.CurrentCamera
	local pos
	if UserInputService.TouchEnabled and not UserInputService.MouseEnabled then
		pos = cam.ViewportSize / 2
	else
		pos = UserInputService:GetMouseLocation()
	end
	return cam:ViewportPointToRay(pos.X, pos.Y)
end

local function onAbility(_, state)
	if state ~= Enum.UserInputState.Begin then return Enum.ContextActionResult.Pass end
	local roleName = player:GetAttribute("ActiveRole")
	local role = roleName and RoleData.Roles[roleName]
	if not role or not role.Ability then return Enum.ContextActionResult.Pass end

	local ray = getRay()
	if role.Ability == "Spot" then
		Remotes.UseAbility:FireServer(ray.Direction)
	elseif role.Ability == "Artillery" then
		local params = RaycastParams.new()
		params.FilterDescendantsInstances = { player.Character }
		params.RespectCanCollide = true
		local hit = Workspace:Raycast(ray.Origin, ray.Direction * 1500, params)
		if hit then Remotes.UseAbility:FireServer(hit.Position) end
	else
		Remotes.UseAbility:FireServer()
	end
	return Enum.ContextActionResult.Pass
end

function AbilityController.init()
	ContextActionService:BindAction("WW2_Ability", onAbility, true, Enum.KeyCode.E)
	ContextActionService:SetTitle("WW2_Ability", "E")

	-- enemy highlights from the Recon's Spot
	Remotes.SpotFx.OnClientEvent:Connect(function(characters)
		for _, char in characters do
			if typeof(char) == "Instance" and char.Parent then
				local h = Instance.new("Highlight")
				h.FillColor = Color3.fromRGB(255, 60, 60)
				h.FillTransparency = 0.6
				h.OutlineColor = Color3.fromRGB(255, 255, 255)
				h.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop
				h.Parent = char
				Debris:AddItem(h, 8)
			end
		end
	end)
end

return AbilityController
