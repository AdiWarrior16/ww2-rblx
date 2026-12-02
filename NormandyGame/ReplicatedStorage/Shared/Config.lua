-- ModuleScript | ReplicatedStorage > Shared > Config
local Config = {}

-- MAP / SERVER ---------------------------------------------------
Config.MapName = "Normandy"
Config.TeamSize = 24            -- players per side. Normandy = 24, every other map = 13
Config.MaxPlayers = 48          -- Normandy 48, other maps 26 (also set this in Creator Hub for the place)
Config.MinPlayersToStart = 2    -- set to 1 while testing alone in Studio
Config.EndIfTeamEmpty = false   -- set true on the live game

-- NORMANDY LANDING -----------------------------------------------
Config.UseBoats = true          -- false on maps without a boat landing
Config.BoatCount = 6            -- 6 boats x 4 seats = 24 Allies
Config.BoatTravelTime = 50      -- seconds from the sea start to the beach
Config.BoatLateralSpacing = 14  -- studs between boats if lanes are shared
Config.BoatApproachProtection = true
Config.LandingProtection = 4    -- seconds of protection after the ramp drops

-- ROUND ----------------------------------------------------------
Config.IntermissionTime = 20
Config.RoundTime = 20 * 60
Config.EndScreenTime = 10
Config.RespawnTime = 6
Config.SpawnProtection = 3
Config.AlliedTickets = 300      -- every Allied death costs 1 ticket; 0 = Germany wins

-- OBJECTIVES (Allies capture them to win) ------------------------
Config.SequentialObjectives = true
Config.CaptureRate = 4          -- progress (0-100) per second per net player in the zone
Config.CaptureMaxNet = 5

-- COMBAT ---------------------------------------------------------
Config.MaxOriginOffset = 15     -- server rejects shots that start farther than this from the head
Config.FxRange = 300            -- tracers are only sent to players this close

-- TEAMS (keys must stay "Allies" and "Axis") ---------------------
Config.Teams = {
	Allies = { Display = "United States", Color = BrickColor.new("Bright blue") },
	Axis = { Display = "Germany", Color = BrickColor.new("Dark stone grey") },
}

-- ROLES ----------------------------------------------------------
Config.DefaultRole = "Rifleman"
-- limits are written for 24 per side and scale automatically with TeamSize
Config.RoleLimits = { Assault = 8, Skirmisher = 4, Flamethrower = 3, Recon = 2, Officer = 2, Artillery = 2 }

-- ABILITIES ------------------------------------------------------
Config.SpotRange = 250
Config.SpotCone = 0.985          -- cos(10 degrees)
Config.RallyRadius = 40
Config.RallyHeal = 30
Config.ArtilleryDelay = 6
Config.ArtilleryShells = 8
Config.ArtilleryRadius = 30
Config.ArtilleryRange = 500
Config.BlastRadius = 14
Config.BlastDamage = 110

return Config
