-- LocalScript | StarterPlayer > StarterPlayerScripts > Client
-- (the "Controllers" folder sits next to this script, inside StarterPlayerScripts)
local Controllers = script.Parent:WaitForChild("Controllers")

local WeaponController = require(Controllers:WaitForChild("WeaponController"))
local HudController = require(Controllers:WaitForChild("HudController"))
local RoleSelectController = require(Controllers:WaitForChild("RoleSelectController"))
local AbilityController = require(Controllers:WaitForChild("AbilityController"))

WeaponController.init()
HudController.init()
RoleSelectController.init(WeaponController)
AbilityController.init()
