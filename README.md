# Rotten Potatoes

![Rotten Potatoes](workshop/thumbnail.jpg)

**[Subscribe on the Steam Workshop](https://steamcommunity.com/sharedfiles/filedetails/?id=3855891455)**

Rotten Potatoes is a ModLoader mod for Brotato 1.2.0.6 (Godot 3.7, ModLoader 6.3.0). It recreates Lex Looter's removed mod **[Cheat] Cursed Character**. Lex Looter is the original idea and creator.

This version is by Fast Eddie (Eddie Weakley). The current release is **1.2.2**.

## Requirements

- Brotato 1.2.0.6
- Godot 3.7
- ModLoader 6.3.0
- Abyssal Terrors DLC, since curse mechanics come from it

## Rotten toggle

The mod adds a **Rotten** On/Off toggle on the Character Select screen. The hover tip reads:

> 1.5x curse, starts with 5 Curse. Solo only.

When it's On, the character you pick gets a fixed 1.5x curse, with no randomness. Good effects are multiplied by 1.5 and downsides divided by 1.5, using the game's own curse function. The character starts the run with 5 Curse.

- The character card shows the cursed stats as soon as you toggle.
- Controller support: down from the toggle goes into the character grid, and up from the top row returns to it.
- It works in solo only. The toggle is hidden in co-op.
- Starting item counts are kept, so Creature gets one cursed Fish Hook, not two.
- Mutant safeguard: next-level XP is floored at -99 to avoid an infinite level-up loop.

## Known limitation

The game's own curse code can't curse Farmer, and probably Glutton. Their "stat while at max HP" perk is missing a field the curse code expects, so they stay uncursed.

## Install

**[Subscribe on the Steam Workshop](https://steamcommunity.com/sharedfiles/filedetails/?id=3855891455)** (Workshop ID 3855891455).

For manual or dev use, put the `FastEddie-RottenPotatoes` folder in the game's `mods-unpacked` directory when running from the Godot editor.

## Settings

The setting is saved in `user://fasteddie_rotten_potatoes.cfg`.

## Build a Workshop zip

`scripts/build.sh` writes `dist/FastEddie-RottenPotatoes.zip`. The zip root is `mods-unpacked/FastEddie-RottenPotatoes/`, which is the layout ModLoader and the Steam Workshop expect. `dist/` is gitignored.

```bash
./scripts/build.sh
```

## Releasing an update

1. Run `scripts/build.sh`.
2. With Steam running, open Brotato's `GodotWorkshopUtility.exe` from the game folder. The game folder needs a `steam_appid.txt` containing `1942280`.
3. Select `dist/FastEddie-RottenPotatoes.zip`.
4. Enter Workshop ID `3855891455`.
5. Upload.

## Layout

| Path | What it is |
| --- | --- |
| `FastEddie-RottenPotatoes/` | The mod folder (manifest `version_number` 1.2.2) |
| `scripts/build.sh` | Builds the Workshop/ModLoader zip |
| `workshop/description.md` | Steam Workshop description |
| `CHANGELOG.md` | Version history |
| `LICENSE` | MIT |

## Changelog

See [CHANGELOG.md](CHANGELOG.md).

- **1.2.2** fixed the doubled starting items (Creature's Fish Hook).
- **1.2.1** renamed the label to Rotten and made the hover tip readable.
- **1.2.0** went back to a toggle with the fixed 1.5x curse and starting Curse 5.
- **1.1** tried a 0-3 curse-level slider, dropped as too strong.
- **1.0** was the original toggle with a random 10-70% curse.

## License

[MIT](LICENSE). Copyright (c) 2026 Eddie Weakley (Fast Eddie).
