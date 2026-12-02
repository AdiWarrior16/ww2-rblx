-- ModuleScript | ReplicatedStorage > Shared > WeaponData
-- Weapon IDs are used as the name of the Tool model in ServerStorage > Weapons (optional).
local function weapon(t)
	t.HeadMult = t.HeadMult or 2
	t.FalloffStart = t.FalloffStart or t.Range * 0.4
	t.Pellets = t.Pellets or 1
	t.Auto = t.Auto or false
	t.TracerColor = t.TracerColor or Color3.fromRGB(255, 225, 130)
	t.TracerSize = t.TracerSize or 0.08
	return t
end

local function flame(name)
	return weapon({
		DisplayName = name, Damage = 6, HeadMult = 1, Range = 30, FalloffStart = 12, FireRate = 0.1, Auto = true,
		MagSize = 100, Reserve = 100, ReloadTime = 3.5, Spread = 4,
		TracerColor = Color3.fromRGB(255, 120, 20), TracerSize = 0.7,
	})
end

return {
	-- UNITED STATES ------------------------------------------------
	M1Garand = weapon({ DisplayName = "M1 Garand", Damage = 42, Range = 400, FireRate = 0.28, MagSize = 8, Reserve = 64, ReloadTime = 2.4, Spread = 0.4 }),
	M1903Springfield = weapon({ DisplayName = "M1903 Springfield", Damage = 85, Range = 650, FalloffStart = 300, FireRate = 1.3, MagSize = 5, Reserve = 30, ReloadTime = 3.0, Spread = 0.05 }),
	Thompson = weapon({ DisplayName = "Thompson M1A1", Damage = 17, HeadMult = 1.5, Range = 220, FireRate = 0.075, Auto = true, MagSize = 30, Reserve = 150, ReloadTime = 2.6, Spread = 2.0 }),
	M1Carbine = weapon({ DisplayName = "M1 Carbine", Damage = 24, Range = 300, FireRate = 0.14, MagSize = 15, Reserve = 90, ReloadTime = 2.2, Spread = 1.0 }),
	BAR = weapon({ DisplayName = "M1918 BAR", Damage = 30, Range = 380, FireRate = 0.1, Auto = true, MagSize = 20, Reserve = 100, ReloadTime = 3.2, Spread = 1.2 }),
	M1911 = weapon({ DisplayName = "Colt M1911", Damage = 30, Range = 160, FireRate = 0.3, MagSize = 7, Reserve = 28, ReloadTime = 1.8, Spread = 1.5 }),
	M2Flamethrower = flame("M2 Flamethrower"),

	-- GERMANY ------------------------------------------------------
	Kar98k = weapon({ DisplayName = "Karabiner 98k", Damage = 85, Range = 550, FalloffStart = 250, FireRate = 1.4, MagSize = 5, Reserve = 30, ReloadTime = 3.0, Spread = 0.15 }),
	Kar98kScoped = weapon({ DisplayName = "Kar98k (Scoped)", Damage = 85, Range = 650, FalloffStart = 300, FireRate = 1.5, MagSize = 5, Reserve = 30, ReloadTime = 3.0, Spread = 0.05 }),
	MP40 = weapon({ DisplayName = "MP 40", Damage = 16, HeadMult = 1.5, Range = 200, FireRate = 0.09, Auto = true, MagSize = 32, Reserve = 160, ReloadTime = 2.7, Spread = 2.2 }),
	StG44 = weapon({ DisplayName = "StG 44", Damage = 25, Range = 350, FireRate = 0.1, Auto = true, MagSize = 30, Reserve = 120, ReloadTime = 2.8, Spread = 1.3 }),
	G43 = weapon({ DisplayName = "Gewehr 43", Damage = 40, Range = 420, FireRate = 0.3, MagSize = 10, Reserve = 50, ReloadTime = 2.8, Spread = 0.5 }),
	LugerP08 = weapon({ DisplayName = "Luger P08", Damage = 28, Range = 150, FireRate = 0.28, MagSize = 8, Reserve = 32, ReloadTime = 1.8, Spread = 1.5 }),
	Flammenwerfer41 = flame("Flammenwerfer 41"),
}
