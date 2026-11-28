# Plastic Front

A turn-based toy soldier war game for Roblox.

## Layout
- `src/` Luau scripts, laid out for Rojo (`default.project.json`). See `README_SETUP.md` for the six original scripts.
- `assets/cover.png` cover art.
- `docs/monetization.md` monetization ideas.

## Monetization scripts
`MonetizationConfig`, `MonetizationServer` and `SupportShop` add a tip jar and a Supporter chat tag.
The pass and product IDs are set in `MonetizationConfig`.
`ArmyManSkin` adds a 500 Robux Green Army Man avatar skin (cosmetic). Its pass ID is set in `ArmyManPassId` (0 turns it off).
`LobbyServer` adds a walk-around lobby (far from the board) where avatars and the skin show. Open it with the main menu's Lobby button. Starting a match removes the avatar. No purchase has been completed, so purchase handling is untested.

## Open items
- Set the server size to 2.
- No computer opponent.
