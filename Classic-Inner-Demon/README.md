# Classic Inner Demon

Version 1.0

Brings back the original Inner Demon: the full horned, clawed demon with glowing eyes, instead of the purple cloud.

When Divinity: Original Sin 2 first came out, casting Inner Demon put a huge horned demon at your back. A later patch removed its body and left a purple cloud with glowing eyes.

This mod only changes how Inner Demon looks. The skill's stats, cost, duration and granted skills are the same.

## Requirements

- Divinity: Original Sin 2 - Definitive Edition

It doesn't need the Script Extender or any other mods.

## How it works

The demon's model, textures and skin shader are still in the game's files, but nothing shows them anymore. The mod hooks them back up:

| Part | What the mod does |
|---|---|
| `RootTemplates` | Gives the invisible item that Inner Demon equips its demon body back, at full size |
| `Content` | Sets up the body with the original skin, and makes the see-through patches a little softer than the original's |
| `Assets` | Adds the effect from the release version of the game |
| `Stats` | Makes the Inner Demon status use that effect instead of the purple cloud |

## Compatibility

It may conflict with mods that change the Inner Demon status or its appearance. If the demon doesn't show up, try moving this mod lower in your load order.

If Inner Demon was already active when you added the mod, cast it again to see the change.

## Credits

The demon model, textures and effects were made by Larian Studios.
