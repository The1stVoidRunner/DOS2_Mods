# Random Skill Changes

Version 1.4

Some skill changes me and my friend came up with while keeping it balanced (for the most part).

| Skill | Change | Original |
|---|---|---|
| Farsight | Costs 0 SP | 1 SP |
| Farsight | Costs 1 Memory | 2 Memory |
| Onslaught | 100% basic attack damage per hit | 60% |
| Onslaught | Costs 3 SP | 2 SP |
| Blitz Attack | Hits up to 3 enemies | 2 enemies |
| Elemental Arrowheads | 5m range | 3m |
| Provoke | Costs 1 AP | 2 AP |
| Provoke | 10m radius | 4m |
| Provoke | Lasts 3 turns | 1 turn |
| Leadership | 13m range | 8m |
| Leadership | The leader gets the bonus too | Allies only |

## Requirements

- Divinity: Original Sin 2 - Definitive Edition
- [Norbyte's Script Extender](https://github.com/Norbyte/ositools/releases) (v56 or newer)

## Optional mod menu

Install [LeaderLib](https://steamcommunity.com/sharedfiles/filedetails/?id=1499447796) to get a settings menu in the game's options. You can turn each skill's changes on or off and adjust these values:

| Setting | Range | Default |
|---|---|---|
| Farsight SP cost | 0 to 3 | 0 |
| Onslaught damage per hit | 60% to 150% | 100% |
| Onslaught SP cost | 0 to 3 | 3 |
| Blitz Attack max enemies | 2 to 6 | 3 |
| Elemental Arrowheads range | 3m to 13m | 5m |
| Provoke AP cost | 0 to 4 | 1 |
| Provoke radius | 4m to 13m | 10m |
| Leader bonus | On or off | On |

In multiplayer, the host's settings apply to everyone. Farsight's Memory cost isn't part of the menu, and Provoke's duration can only be turned on or off with the rest of its changes.

## Compatibility

- Already includes the 13m range and leader bonus from [Lead Your Party](../Lead-Your-Party). If you use both, the range comes from Lead Your Party.
- Conflicts with other mods that change the same skills.

## Uninstalling

The leader's bonus is stored in your save, so go back to a save from before you installed this version.

## Scripts

| File | What it does |
|---|---|
| `BootstrapServer.lua` | Runs the checks once a second |
| `Settings.lua` | Reads the mod menu and changes the skills |
| `LeaderBonus.lua` | Gives leaders their own bonus |
| `LeadershipRange.lua` | Uses the range from Lead Your Party if it's installed |
| `MenuText.lua` | Text for the mod menu |
| `Shared.lua` | Name and description of the Leadership status |
| `BootstrapClient.lua` | Cleans up names in tooltips |
