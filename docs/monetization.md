# Plastic Front monetization (2026-11-27)

Brainstormed with Perplexity; its policy and price claims are not independently verified.
Rule: nothing that changes combat. No paid random items.

## Ideas (suggested Robux)
1. Faction skin packs, 199-499 (medium effort, high value)
2. Supporter pack, 499-799 (low, high)
3. Extra army-list slots, 149-249 (low, high)
4. Tip jar, 25/100/250 (very low, medium)
5. Custom bases/dioramas, 49-149 (medium, medium)
6. Battlefield themes, 149-299 (medium, medium)
8. Replay vault, 199 (medium, medium)
9. Private servers, 299-499/month (low, medium)
10. Seasonal cosmetic pass, 399-599 (high, ongoing)
11. Mystery packs (not recommended)


## Code status
Tip jar and Supporter chat tag (MonetizationConfig, MonetizationServer, SupportShop).

Created on Roblox 2026-11-27, managed pricing off:
- Supporter pass: 499 Robux, ID 2100439571
- Small tip: 25 Robux, ID 3737112539
- Medium tip: 100 Robux, ID 3737112620
- Large tip: 250 Robux, ID 3737112676

IDs are set and were published to the live place on 2026-11-27 at 19:12 ET. In a Studio playtest the shop button listed all four items and the Small tip prompt showed 25 Robux. No purchase was completed, so purchase handling is untested.

## Green Army Man skin (added 2026-11-27)
Game pass, 500 Robux, cosmetic only. Code: `ArmyManSkin` (server), button in `SupportShop`, ID in `MonetizationConfig.ArmyManPassId`.
Not yet created on Roblox: the ID is 0, so the shop button is hidden and the script does nothing.
The skin recolors the avatar green plastic and adds a helmet and display base. Avatars now appear in the lobby (`LobbyServer`), reached from the main menu's "LOBBY (SHOW YOUR AVATAR)" button. The lobby has a showcase statue; once the pass ID is set, its pedestal gets a buy prompt. Untested in Studio.
