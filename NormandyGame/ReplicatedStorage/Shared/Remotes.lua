-- ModuleScript | ReplicatedStorage > Shared > Remotes
-- The server creates every RemoteEvent on first require; the client waits for them.
local RunService = game:GetService("RunService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local NAMES = {
	"FireWeapon", "ReloadWeapon", "ShotFx", "Hitmarker",
	"SelectRole", "RoleUpdate", "UseAbility", "SpotFx", "Announce",
}
local UNRELIABLE = { ShotFx = true } -- cosmetic only, OK to drop packets

local folder
if RunService:IsServer() then
	folder = Instance.new("Folder")
	folder.Name = "Remotes"
	for _, name in NAMES do
		local r = Instance.new(UNRELIABLE[name] and "UnreliableRemoteEvent" or "RemoteEvent")
		r.Name = name
		r.Parent = folder
	end
	folder.Parent = ReplicatedStorage
else
	folder = ReplicatedStorage:WaitForChild("Remotes")
end

return setmetatable({}, {
	__index = function(_, key)
		return folder:WaitForChild(key)
	end,
})
