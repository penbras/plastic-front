# Plastic Front: release notes (2026-11-27)

**Status:** Published on Roblox under account `penbras`. Studio reported it available to players ages 16+.

## Update published 2026-11-27 (evening)
- Published the existing place from Studio. Studio showed "Published. Eligible players can play now."
- Includes the tip jar and Supporter tag scripts. IDs were 0 in that publish; real IDs went out in a second publish at 19:12 ET.
- Cover art (image 77868974792236) was added and repositioned later; those code changes are not yet published.
- The live game was not played after this update.

## Movement increase (not yet published)
- Rifleman and Support 6" to 9", Heavy Weapon 4" to 6", Vehicle/Commander 8" to 12", Juggernaut 3" to 5". In-game rules text updated.
- Reason: reported as unwinnable. The rug halves Green movement and does not affect Tan.
- Playtest: one Rifleman move of 7.1" accepted. A full match has not been played.

## Source
- Built from `PlasticFront_Roblox_Complete_v7.zip` (6 Luau scripts).
- The files in `archive/` appear to be older versions of GameManager and UnitData.

## Changes made for release
- `Players.CharacterAutoLoads = false` (a place setting; set in `default.project.json`).
- Devices: Computer only.
- Roblox AI data sharing: off. Team Create: on (default). Description: blank.
- Content questions (16+ and 18+): both answered No.

## Tested in Studio
Main menu, faction select (Green), match start, unit selection, over-range move rejection, End Phase, WASD camera (before the avatar fix). After the fix: match start with no avatar.

## Not tested
Successful move, shooting, charging, Army Builder, full match, two players, purchases, the live published game.

## Open items
- Cover art: set and repositioned in Studio (full art, right of the menu; checked in a playtest), awaiting publish.
- Thumbnail: cover art saved on both thumbnail tabs (Home Page shows Active); visible to players after Roblox moderation. Icon not set.
- In a small window the "Support the game" button overlaps "Field Manual".
- Purchases: pass and tips created; IDs published 2026-11-27 19:12 ET. Purchase handling and the live game are untested.
- Server size 2 not set. A player who picks a faction restarts the match.
- No computer opponent; a solo player controls both sides.
- Menu tagline hidden behind the first button in a small window.
- Asset `203785492` fails to load (source not identified).
- Under-16 access needs extra Roblox steps ("Expand your audience").
