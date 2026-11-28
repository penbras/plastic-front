# Plastic Front: release notes (2026-11-27)

**Status:** Published on Roblox under account `penbras`, version 11, 19:39 ET. Studio showed "Place published. Eligible players can now play this place in Roblox." Studio reported it available to players ages 16+.

## In version 11
- Cover art (image 77868974792236) shown uncropped on the loading screen and to the right of the menu.
- Movement increased (reported as unwinnable): Rifleman and Support 6" to 9", Heavy Weapon 4" to 6", Vehicle/Commander 8" to 12", Juggernaut 3" to 5".
- "Support the game" button moved to the right edge so it no longer covers the menu or unit card.
- Tip jar and Supporter pass (published earlier).

## Balance note
The rug halves Green movement and does not affect Tan (faction design) and sits in front of most Green starting positions. Board size and rug placement unchanged.

## Game page
Cover art saved as thumbnail on both thumbnail tabs; Roblox moderation result not checked. Icon not set.

## Tested in Studio
Main menu, faction select, match start, unit selection, successful and over-range moves, End Phase, shop button and tip prompt.

## Not tested
Shooting, charging, Army Builder recruiting, full match, two players, completed purchases, the live published game.

## Open items
- Server size 2 not set. A player who picks a faction restarts the match.
- No computer opponent; a solo player controls both sides.
- Menu tagline hidden behind the first button in a very short window.
- Asset `203785492` fails to load (source not identified).
- Under-16 access needs extra Roblox steps ("Expand your audience").

## Source and settings
- Built from `PlasticFront_Roblox_Complete_v7.zip`. Files in `archive/` appear to be older versions of GameManager and UnitData.
- `Players.CharacterAutoLoads = false` (set in `default.project.json`).
- Devices: Computer only. Roblox AI data sharing: off. Team Create: on. Description: blank.
- Content questions (16+ and 18+): both answered No.
