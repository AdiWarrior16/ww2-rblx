-- ModuleScript | ReplicatedStorage > Shared > RoleData
return {
	Order = { "Rifleman", "Assault", "Skirmisher", "Recon", "Officer", "Artillery", "Flamethrower" },
	Roles = {
		Rifleman = {
			Display = "Rifleman", Desc = "Balanced rifle fighter.",
			Health = 100, WalkSpeed = 16,
			Loadout = { Allies = { "M1Garand", "M1911" }, Axis = { "Kar98k", "LugerP08" } },
		},
		Assault = {
			Display = "Assault", Desc = "Automatic weapons for pushing.",
			Health = 100, WalkSpeed = 16,
			Loadout = { Allies = { "BAR", "M1911" }, Axis = { "StG44", "LugerP08" } },
		},
		Skirmisher = {
			Display = "Skirmisher", Desc = "Fast flanker, less health.",
			Health = 90, WalkSpeed = 19,
			Loadout = { Allies = { "M1Carbine", "M1911" }, Axis = { "MP40", "LugerP08" } },
		},
		Recon = {
			Display = "Recon", Desc = "Sniper. [E] spots enemies for the team.",
			Health = 85, WalkSpeed = 17,
			Loadout = { Allies = { "M1903Springfield", "M1911" }, Axis = { "Kar98kScoped", "LugerP08" } },
			Ability = "Spot", AbilityCooldown = 8,
		},
		Officer = {
			Display = "Officer", Desc = "[E] Rally: heals nearby teammates.",
			Health = 100, WalkSpeed = 16,
			Loadout = { Allies = { "Thompson", "M1911" }, Axis = { "MP40", "LugerP08" } },
			Ability = "Rally", AbilityCooldown = 45,
		},
		Artillery = {
			Display = "Artillery", Desc = "[E] calls a barrage where you aim.",
			Health = 100, WalkSpeed = 15,
			Loadout = { Allies = { "M1Carbine", "M1911" }, Axis = { "G43", "LugerP08" } },
			Ability = "Artillery", AbilityCooldown = 60,
		},
		Flamethrower = {
			Display = "Flamethrower", Desc = "Deadly up close, slow and short range.",
			Health = 130, WalkSpeed = 13,
			Loadout = { Allies = { "M2Flamethrower", "M1911" }, Axis = { "Flammenwerfer41", "LugerP08" } },
		},
	},
}
