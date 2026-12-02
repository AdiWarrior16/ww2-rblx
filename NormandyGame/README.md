# Normandy (US vs Germany, 48 players, 24v24): setup guide

## 1. Where every file goes in Roblox Studio

Create these in the **Explorer**. Type = what to insert (Script / LocalScript / ModuleScript / Folder).

```
ReplicatedStorage
└── Shared                      (Folder)
    ├── Config                  (ModuleScript)  <- Shared/Config.lua
    ├── Remotes                 (ModuleScript)  <- Shared/Remotes.lua
    ├── WeaponData              (ModuleScript)  <- Shared/WeaponData.lua
    └── RoleData                (ModuleScript)  <- Shared/RoleData.lua

ServerScriptService
├── Main                        (Script)        <- Main.server.lua
└── Services                    (Folder)
    ├── TeamService             (ModuleScript)
    ├── LoadoutService          (ModuleScript)
    ├── SpawnService            (ModuleScript)
    ├── CombatService           (ModuleScript)
    ├── AbilityService          (ModuleScript)
    ├── BoatService             (ModuleScript)
    ├── ObjectiveService        (ModuleScript)
    └── MatchService            (ModuleScript)

StarterPlayer
└── StarterPlayerScripts
    ├── Client                  (LocalScript)   <- Client.client.lua
    └── Controllers             (Folder)
        ├── WeaponController    (ModuleScript)
        ├── HudController       (ModuleScript)
        ├── RoleSelectController(ModuleScript)
        └── AbilityController   (ModuleScript)

ServerStorage                   (both optional, placeholders are generated if missing)
├── Weapons                     (Folder)  Tools named exactly like the weapon IDs (M1Garand, Kar98k, ...)
└── HigginsBoat                 (Model)   your landing craft model
```

Script names must match exactly (the scripts `require` each other by name).
Rojo users: `default.project.json` is included (`rojo serve`).

## 2. The Normandy map layout (Workspace)

All map logic reads from one folder called **Map**:

```
Workspace
└── Map                         (Folder)
    ├── Spawns                  (Folder)
    │   ├── Axis                (Folder)  German spawn Parts (bunkers, trenches, cliff top)
    │   ├── Allies              (Folder)  US reinforcement Parts (on the sand, behind the first obstacles)
    │   └── Lobby               (Folder)  Parts where players wait between rounds
    ├── BoatLanes               (Folder)
    │   ├── Lane1               (Folder)  Parts named 1, 2, 3 ... = waypoints from the sea to the shore
    │   ├── Lane2 ... Lane6
    └── Objectives              (Folder)  capture zone Parts
```

Rules for the helper Parts: **Anchored = true, CanCollide = false, Transparency = 1** (objective Parts get recoloured by the script).

**Spawn Parts**: the script picks a random spot on top of a random Part in the folder.
Optional attribute on an Axis spawn Part: `ActiveUntilCaptured` (number) = this spawn is switched off once objective with that `Order` is captured (so Germans fall back as the Allies push).

**BoatLanes**: Lane1..Lane6 (one lane per boat). Waypoints are Parts named `1`, `2`, `3`... Put waypoint `1` out at sea and the last one in shallow water at the beach. Place them at the water surface height. If you make fewer lanes than boats, extra boats are offset sideways automatically.

**Objectives**: attributes on every zone Part:
- `Order` (number) 1, 2, 3 ...  e.g. 1 = Beach exit, 2 = Bunker line, 3 = Village / HQ
- `Radius` (number, default 40)
- `DisplayName` (string)

With `Config.SequentialObjectives = true` the Allies must capture them in order. Allies win when all are captured; Germany wins if the Allied tickets (300 deaths) run out or the 20 min timer ends.

## 3. Boat model (ServerStorage > HigginsBoat), optional

If you don't add one, a plain grey placeholder boat with 6 seats is generated. For your own model:
- It must be a Model with **PrimaryPart = the hull**.
- Add **Seat** parts (any names, e.g. Seat1..Seat4). Players are seated in alphabetical order.
- Face the bow towards **-Z** (the front of the PrimaryPart).
- Leave the front open or the ramp already down (there is no ramp animation yet). All other parts get welded to the hull automatically.

## 4. Weapon models, optional

Until you import your own models, each weapon is a plain brown stick (placeholder).
To use your own: build the gun as a **Tool** with a part called **Handle**, name the Tool exactly like the ID in `WeaponData.lua` (e.g. `M1Garand`, `Kar98k`, `MP40`), and put it in **ServerStorage > Weapons**. Damage, ammo and fire rate come from `WeaponData`, so the Tool only needs to look right.

## 5. Player count settings

- **Normandy place**: Config `TeamSize = 24`, `MaxPlayers = 48`, `UseBoats = true`. In Creator Hub, set this place's maximum players to **48**.
- **Every other map (Paris, Leningrad, Stalingrad...)**: copy the same scripts into a new place and set `TeamSize = 13`, `MaxPlayers = 26`, `UseBoats = false`, maximum players **26** in Creator Hub. Delete `BoatLanes` there, and give that map its own Spawns/Objectives.
- `Config.RoleLimits` are written for 24 per side and scale down automatically for 13.

## 6. First test (alone in Studio)

1. Set `Config.MinPlayersToStart = 1`.
2. Build one Axis spawn, one Allies spawn, one Lobby spawn, one Objective and one boat lane with 2 waypoints.
3. Press **Play**. After the 20 s intermission the boat sails and you land on the beach.
4. To test multiplayer: Test tab > Clients and Servers > Local Server, 2+ players.

## 7. Controls

Left click = fire (touch: Fire button), R = reload, 1 / 2 = switch weapon, E = role ability, M = role menu.

## 8. What is NOT included yet (next steps)

Your own 3D models and animations, gun sounds, grenades, vehicles/tanks, MG nests, boat ramp animation, a proper kill feed and scoreboard, DataStore saving (XP/unlocks), and the lobby / TeleportService link to the 13v13 maps.
