# Plastic Front

A turn-based toy soldier war game for Roblox.

## Layout
- `src/` Luau scripts, laid out for Rojo (`default.project.json`). See `README_SETUP.md` for the six original scripts.
- `assets/cover.png` cover art.
- `docs/monetization.md` monetization ideas.

## Monetization scripts
`MonetizationConfig`, `MonetizationServer` and `SupportShop` add a tip jar and a Supporter chat tag.
The pass and product IDs are set in `MonetizationConfig`.
`ArmyManSkin` adds a 500 Robux Green Army Man avatar skin (cosmetic). It is off until `ArmyManPassId` is set, and it only shows if avatars spawn. No purchase has been completed, so purchase handling is untested.

## Open items
- Set the server size to 2.
- No computer opponent.
