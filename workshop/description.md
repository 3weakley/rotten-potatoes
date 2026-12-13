[h1]Rotten Potatoes[/h1]

Recreates Lex Looter's removed mod [noparse][Cheat] Cursed Character[/noparse]. Lex Looter is the original idea and creator. This version is by Fast Eddie (Eddie Weakley).

[h2]Rotten toggle[/h2]
Adds a [b]Rotten[/b] On/Off toggle on the Character Select screen. Needs the Abyssal Terrors DLC, since curse mechanics come from it.

Hover tip: [i]1.5x curse, starts with 5 Curse. Solo only.[/i]

When it's On, the character you pick gets a fixed 1.5x curse, with no randomness. Good effects are multiplied by 1.5 and downsides divided by 1.5, using the game's own curse function. The character starts the run with 5 Curse.

[list]
[*] The character card shows the cursed stats as soon as you toggle.
[*] Controller support: down from the toggle goes into the character grid, and up from the top row returns to it.
[*] It works in solo only. The toggle is hidden in co-op.
[*] Starting item counts are kept, so Creature gets one cursed Fish Hook, not two.
[*] Mutant safeguard: next-level XP is floored at -99 to avoid an infinite level-up loop.
[/list]

[h2]Known limitation[/h2]
The game's own curse code can't curse Farmer, and probably Glutton. Their "stat while at max HP" perk is missing a field the curse code expects, so they stay uncursed.

[h2]Requirements[/h2]
Brotato 1.2.0.6, Godot 3.7, ModLoader 6.3.0, and the Abyssal Terrors DLC.

[h2]Settings[/h2]
The setting is saved in [code]user://fasteddie_rotten_potatoes.cfg[/code].

Version 1.2.2.
