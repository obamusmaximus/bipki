# bipki

A first-person momentum game in Godot 4 (GDScript, GL Compatibility renderer), in the spirit of Titanfall's movement. Two ability sets exist: a grappling hook (launch, swing, throw enemies) and an experimental jetpack (hover, surge, afterburner, homing weapons). It's in development: there are test levels, no finished game.

**Working on the code?** Start with [AGENTS.md](AGENTS.md).

## Run it
Needs Godot 4.7 (standard build, no C#). The commands assume `godot` is on your `PATH`.

1. After a fresh clone, import the assets once: `godot --headless --path . --import`
2. Play the main scene (the island): `godot --path .`
3. Play another level: `godot --path . res://levels/arena/arena.tscn` or `res://levels/city/city.tscn`
4. Open the editor: `godot --path . --editor`

## Controls
| Input | Jetpack (current default) | Grapple |
|---|---|---|
| WASD, mouse | Move, look | Move, look |
| Space | Jump, double jump | Jump, double jump |
| Shift | Tap: hover on or off. Hold with a movement key: surge. Keep only forward held: afterburner | Reel in while swinging |
| Left mouse | Fire the seeker shotgun | Hold: swing |
| Right mouse | (unused) | Launch. Hold on an enemy: throw |
| Esc | Pause menu (with the tuning panel in debug builds) | Same |
| L | Save a playtest log | Same |

To switch ability set, change `loadout_scene` on the root of `player/player.tscn` to `jet/jet_loadout.tscn` or `player/grapple_loadout.tscn`. There is no in-game picker yet.

## Folders
| Folder | Holds |
|---|---|
| `player/` | The shared player body, and the grapple loadout |
| `jet/` | The jetpack loadout, its weapon and its HUD |
| `enemy/` | Enemy base class, drones, spawner, attack coordinator |
| `hud/`, `menus/` | HUD shell and elements, pause menu and settings |
| `levels/` | `island/` (main scene), `arena/` (testing box), `city/` (procedural) |
| `world/` | City building blocks: roads, building catalogue, mesh batching, ground |
| `effects/` | Particles, and the water shader |
| `rewind/` | Death rewind: snapshots, restore, playback |
| `tuning/` | Every tunable number: one stats class per owner, values in `.tres` files |
| `debug/` | Dev-only tools: tuning panel, playtest log |
| `IMPORTS/` | Third-party model kits by [Kenney](https://kenney.nl) (licence files are in the kit folders that shipped one) |
| `docs/` | Mechanic docs and tool notes |

Not in git: `.godot/` (generated cache), `playtest_logs/`, and `addons/script-ide/` (an optional editor plugin the game doesn't need).

## Docs
- [AGENTS.md](AGENTS.md): where an agent or new contributor starts
- [CLAUDE.md](CLAUDE.md): project rules, workflow, glossary
- [STATUS.md](STATUS.md): current state, goals, next steps
- [GAME_DESIGN.md](GAME_DESIGN.md): design decisions and open questions
- [docs/mechanics/](docs/mechanics/README.md): one doc per mechanic
- [docs/testing.md](docs/testing.md), [docs/tuning_panel.md](docs/tuning_panel.md), [docs/playtest_log.md](docs/playtest_log.md): testing and debug tools
