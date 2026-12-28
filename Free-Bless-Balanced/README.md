# Free Bless - Balanced (Innate)

Version 1.1.1

| | This mod | Original |
|---|---|---|
| Source cost | 0 SP | 1 SP |
| AP cost | 2 AP | 1 AP |
| Cooldown | 5 turns | 3 turns |
| Memory cost | 0 | 1 |

## Requirements

- Divinity: Original Sin 2 - Definitive Edition
- [Norbyte's Script Extender](https://github.com/Norbyte/ositools/releases) (v56 or newer), only if you add the mod to a save where someone already has Bless

New saves should work without the Script Extender.

## The disappearing Bless bug

Spells that cost 0 Memory are treated as innate by the game. If a character had learned Bless but didn't have it memorized when the mod was added, the game stopped showing the spell anywhere.

Since version 1.1, the mod finds party members with this problem, teaches them Bless again as an innate skill, and puts it on the first free hotbar slot.

Without the Script Extender, you can fix it by hand:

1. Disable the mod and load your save.
2. Memorize Bless on every character who knows it.
3. Save, enable the mod again, and load that save.
