# Plastic Front — Complete Playable Roblox Package (v7)

This package contains all **6 Luau scripts** for **Plastic Front** (200-point toy army men wargame), including:
- Custom cover-art Loading Screen & Main Menu
- Interactive 200-point Army Builder with Melee & Faction upgrades
- Click-to-move, shoot, and charge controller with range rings & combat log
- Top-down RTS camera (`WASD` / Arrow pan, scroll zoom, right-click drag orbit)
- Once-per-game Commander Strategies (*Hold the Line!* and *Run & Gun*) + Round 2 *Saboteur* infiltration
- **Medic Revive (4+)** on Support units, **Radio** command range boost (6" -> 12"), and auto-built **Living Room Battlefield** terrain
- **Game-Over Summary Modal** with one-click **Play Rematch** and **Edit 200-Pt Army** buttons
- **PvP Turn Ownership**, **Sound Effects + Animated d6 Dice Roller**, and **3D Tracer Beams, Blast Rings & Cursor Move Ghost**

## Explorer Placement
- `ReplicatedFirst/LoadingScreen.client.luau` -> `LocalScript` named `LoadingScreen`
- `ReplicatedStorage/UnitData.luau` -> `ModuleScript` named `UnitData`
- `ServerScriptService/GameManager.server.luau` -> `Script` named `GameManager`
- `StarterPlayer/StarterPlayerScripts/MainMenu.client.luau` -> `LocalScript` named `MainMenu`
- `StarterPlayer/StarterPlayerScripts/ArmyBuilder.client.luau` -> `LocalScript` named `ArmyBuilder`
- `StarterPlayer/StarterPlayerScripts/BattlefieldController.client.luau` -> `LocalScript` named `BattlefieldController`
