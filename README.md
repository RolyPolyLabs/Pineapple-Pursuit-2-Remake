# Pineapple Pursuit 2 Remake

Open `project.godot` in Godot 4.4 or newer and press F5.
Change the controls in Project > Project Settings > Input Map.

## Where to change things

| I want to change... | Open this | Then |
|---|---|---|
| Hero speed, dash | `player/player.tscn` | Click Player, use the Inspector |
| An enemy's speed or look | `enemies/*.tscn` | Click the top node for settings, Body for the pictures |
| Which enemies a stage has | `stages/*.tscn` | Click the top node, open Enemies |
| Scenery | `stages/*.tscn` | Drag things around, or add a `palm.tscn` |
| Spikes | `spike_layouts/*.tscn` | Paint tiles |
| A gun | `weapons/*.tres` | Use the Inspector |
| A power-up, perk or hero | `powerups/`, `perks/`, `heroes/` | Use the Inspector |
| Which stages, heroes, perks and power-ups exist | `game/game.tscn` | Use the lists in the Inspector |
| Hearts, pineapple goals | `game/game.tscn` | Rules, in the Inspector |
| How often things appear | `arena/arena.tscn` | Click Arena, or the Timer nodes |
| Menus | `ui/*.tscn` | Drag buttons, pictures and text |
| Sounds | `game/sfx.tscn` | Click a sound, change Stream or Volume |
| Effects | `effects/*.tscn` | |

## Adding things

**Enemy:** right-click `enemies/chomper.tscn`, Duplicate, change its pictures and speed. Then add it to a stage's Enemies list.

**Stage:** duplicate a scene in `stages/`, change its Floor picture, and add it to Stages in `game/game.tscn`.

**Spikes:** duplicate a scene in `spike_layouts/`, repaint it, and add it to Spike Layouts in `game/game.tscn`.

**Hero:** duplicate a hero's two files in `heroes/` (`name.tres` and `name_frames.tres`), change them, and add the first to Heroes in `game/game.tscn`.

**Power-up in stars:** drag a file from `powerups/` (minigun and dual wield are ready) into Star Powerups in `game/game.tscn`.

Speeds are in pixels per step. There are 30 steps a second. The middle of the arena is (0, 0), and y goes down.

Leftover art is in `assets/unused`.
