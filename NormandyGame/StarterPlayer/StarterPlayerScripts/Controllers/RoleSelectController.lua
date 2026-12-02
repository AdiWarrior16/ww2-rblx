-- ModuleScript | StarterPlayerScripts > Controllers > RoleSelectController
-- Press M (or the Roles button) to pick a role. It applies on your next spawn.
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local UserInputService = game:GetService("UserInputService")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Config = require(Shared:WaitForChild("Config"))
local RoleData = require(Shared:WaitForChild("RoleData"))
local Remotes = require(Shared:WaitForChild("Remotes"))

local player = Players.LocalPlayer
local RoleSelectController = {}

local function make(class, props, parent)
	local inst = Instance.new(class)
	for k, v in props do inst[k] = v end
	inst.Parent = parent
	return inst
end

local function limitFor(role)
	local base = Config.RoleLimits[role]
	if not base then return math.huge end
	return math.max(1, math.floor(base * Config.TeamSize / 24 + 0.5))
end

function RoleSelectController.init(WeaponController)
	local gui = make("ScreenGui", { Name = "RoleMenu", ResetOnSpawn = false }, player:WaitForChild("PlayerGui"))
	local toggle = make("TextButton", {
		Size = UDim2.fromOffset(120, 30), Position = UDim2.new(0, 10, 0, 36), Text = "Roles [M]",
		Font = Enum.Font.GothamBold, TextSize = 16, TextColor3 = Color3.new(1, 1, 1),
		BackgroundColor3 = Color3.fromRGB(30, 30, 30), BackgroundTransparency = 0.2,
	}, gui)

	local order = RoleData.Order
	local frame = make("Frame", {
		Size = UDim2.fromOffset(340, 50 + #order * 54 + 30), Position = UDim2.new(0, 10, 0, 72),
		BackgroundColor3 = Color3.fromRGB(20, 20, 20), BackgroundTransparency = 0.15, Visible = false,
	}, gui)
	local status = make("TextLabel", {
		Size = UDim2.new(1, -20, 0, 24), Position = UDim2.new(0, 10, 1, -30), BackgroundTransparency = 1,
		Font = Enum.Font.Gotham, TextSize = 14, TextColor3 = Color3.fromRGB(255, 220, 120),
		Text = "Role applies on your next spawn.", TextXAlignment = Enum.TextXAlignment.Left,
	}, frame)

	local buttons = {}
	for i, role in order do
		local b = make("TextButton", {
			Size = UDim2.new(1, -20, 0, 48), Position = UDim2.new(0, 10, 0, 10 + (i - 1) * 54),
			Font = Enum.Font.Gotham, TextSize = 14, TextColor3 = Color3.new(1, 1, 1),
			BackgroundColor3 = Color3.fromRGB(50, 50, 50), TextWrapped = true,
		}, frame)
		b.Activated:Connect(function() Remotes.SelectRole:FireServer(role) end)
		buttons[role] = b
	end

	local function setOpen(open)
		frame.Visible = open
		WeaponController.setBlocked(open)
	end
	toggle.Activated:Connect(function() setOpen(not frame.Visible) end)
	UserInputService.InputBegan:Connect(function(input, processed)
		if not processed and input.KeyCode == Enum.KeyCode.M then setOpen(not frame.Visible) end
	end)

	Remotes.RoleUpdate.OnClientEvent:Connect(function(ok, role, msg)
		status.Text = ok and ("Next spawn: " .. role) or msg
	end)

	task.spawn(function()
		while true do
			task.wait(0.5)
			if frame.Visible then
				for _, role in order do
					local def = RoleData.Roles[role]
					local count = 0
					for _, p in Players:GetPlayers() do
						if p.Team == player.Team and p:GetAttribute("Role") == role then count += 1 end
					end
					local lim = limitFor(role)
					local limText = lim == math.huge and "unlimited" or tostring(lim)
					buttons[role].Text = string.format("%s  (%d/%s)\n%s", def.Display, count, limText, def.Desc)
					buttons[role].BackgroundColor3 = player:GetAttribute("Role") == role and Color3.fromRGB(40, 110, 50) or Color3.fromRGB(50, 50, 50)
				end
			end
		end
	end)
end

return RoleSelectController
