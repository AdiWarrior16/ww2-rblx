-- ModuleScript | StarterPlayerScripts > Controllers > HudController
-- Builds the whole HUD from code, so you do not need to make any ScreenGui by hand.
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Workspace = game:GetService("Workspace")
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Config = require(Shared:WaitForChild("Config"))
local Remotes = require(Shared:WaitForChild("Remotes"))

local player = Players.LocalPlayer
local HudController = {}

local function make(class, props, parent)
	local inst = Instance.new(class)
	for k, v in props do inst[k] = v end
	inst.Parent = parent
	return inst
end

local function text(props, parent)
	if props.BackgroundTransparency == nil then props.BackgroundTransparency = 1 end
	props.TextColor3 = props.TextColor3 or Color3.new(1, 1, 1)
	props.Font = Enum.Font.GothamBold
	props.TextStrokeTransparency = props.TextStrokeTransparency or 0.5
	return make("TextLabel", props, parent)
end

function HudController.init()
	local gui = make("ScreenGui", { Name = "Hud", ResetOnSpawn = false }, player:WaitForChild("PlayerGui"))

	local status = text({ Size = UDim2.fromOffset(500, 30), Position = UDim2.new(0.5, -250, 0, 6), TextSize = 20 }, gui)
	local announce = text({ Size = UDim2.fromOffset(700, 40), Position = UDim2.new(0.5, -350, 0, 44), TextSize = 24, TextTransparency = 1, TextStrokeTransparency = 1 }, gui)
	local info = text({ Size = UDim2.fromOffset(320, 24), Position = UDim2.new(0, 10, 0, 6), TextSize = 16, TextXAlignment = Enum.TextXAlignment.Left }, gui)
	local objectives = text({ Size = UDim2.fromOffset(320, 140), Position = UDim2.new(0, 10, 0.4, 0), TextSize = 16, TextXAlignment = Enum.TextXAlignment.Left, TextYAlignment = Enum.TextYAlignment.Top }, gui)
	local ammo = text({ Size = UDim2.fromOffset(260, 60), Position = UDim2.new(1, -270, 1, -120), TextSize = 24, TextXAlignment = Enum.TextXAlignment.Right }, gui)
	local hit = text({ Size = UDim2.fromOffset(60, 60), Position = UDim2.new(0.5, -30, 0.5, -30), TextSize = 40, Text = "X", TextTransparency = 1, TextStrokeTransparency = 1 }, gui)

	if UserInputService.TouchEnabled and not UserInputService.MouseEnabled then
		make("Frame", { Size = UDim2.fromOffset(4, 4), Position = UDim2.new(0.5, -2, 0.5, -2), BackgroundColor3 = Color3.new(1, 1, 1), BorderSizePixel = 0 }, gui)
	end

	-- announcements -------------------------------------------------
	local announceId = 0
	local function showAnnounce(msg)
		announceId += 1
		local id = announceId
		announce.Text = msg
		announce.TextTransparency = 0
		announce.TextStrokeTransparency = 0.5
		task.delay(4, function()
			if id == announceId then
				TweenService:Create(announce, TweenInfo.new(0.6), { TextTransparency = 1, TextStrokeTransparency = 1 }):Play()
			end
		end)
	end
	Remotes.Announce.OnClientEvent:Connect(showAnnounce)

	-- hit markers ---------------------------------------------------
	Remotes.Hitmarker.OnClientEvent:Connect(function(killed, headshot)
		hit.TextColor3 = killed and Color3.fromRGB(255, 60, 60) or (headshot and Color3.fromRGB(255, 220, 60) or Color3.new(1, 1, 1))
		hit.TextTransparency = 0
		hit.TextStrokeTransparency = 0.5
		TweenService:Create(hit, TweenInfo.new(0.3), { TextTransparency = 1, TextStrokeTransparency = 1 }):Play()
	end)

	-- refresh loop --------------------------------------------------
	task.spawn(function()
		while true do
			task.wait(0.1)
			local st = Workspace:GetAttribute("MatchState") or "Waiting"
			local t = math.floor(Workspace:GetAttribute("TimeLeft") or 0)
			if st == "Waiting" then
				status.Text = "Waiting for players..."
			elseif st == "Intermission" then
				status.Text = "Match starts in " .. t
			elseif st == "Playing" then
				local tickets = math.floor(Workspace:GetAttribute("AlliedTickets") or 0)
				status.Text = string.format("US reinforcements: %d   |   %d:%02d", tickets, t // 60, t % 60)
			else
				status.Text = Workspace:GetAttribute("Winner") == "Allies" and "ALLIES WIN" or "GERMANY WINS"
			end

			local teamInfo = player.Team and Config.Teams[player.Team.Name]
			info.Text = string.format("%s  |  %s", teamInfo and teamInfo.Display or "-", player:GetAttribute("ActiveRole") or "-")

			-- objectives
			local lines = {}
			local map = Workspace:FindFirstChild("Map")
			local folder = map and map:FindFirstChild("Objectives")
			if folder then
				local list = folder:GetChildren()
				table.sort(list, function(a, b) return (a:GetAttribute("Order") or 0) < (b:GetAttribute("Order") or 0) end)
				for _, part in list do
					local owner = part:GetAttribute("Owner")
					local progress = part:GetAttribute("Progress") or 0
					local label = part:GetAttribute("DisplayName") or part.Name
					local tag = owner == "Allies" and "CAPTURED" or (part:GetAttribute("Active") and (progress .. "%  <- ATTACK") or "locked")
					table.insert(lines, label .. ": " .. tag)
				end
			end
			objectives.Text = table.concat(lines, "\n")

			-- ammo
			local char = player.Character
			local tool = char and char:FindFirstChildOfClass("Tool")
			if tool and tool:GetAttribute("WeaponId") then
				if tool:GetAttribute("Reloading") then
					ammo.Text = tool.Name .. "\nRELOADING..."
				else
					ammo.Text = string.format("%s\n%d / %d", tool.Name, tool:GetAttribute("Mag") or 0, tool:GetAttribute("Reserve") or 0)
				end
			else
				ammo.Text = ""
			end
		end
	end)
end

return HudController
