# Headless testing

Read before running or writing a headless check. Add a line under Gotchas when a harness trips on something new.

There is no test suite in the repository: checks are throwaway scripts, kept outside the project folder, and the user playtests the feel.

## Commands
From the project root, with `godot` (4.7) on the `PATH`:
- **Import** (after a fresh clone, or a new `class_name` or asset): `godot --headless --path . --import`
- **Smoke test** (load a level, run some frames, quit): `godot --headless --path . res://levels/island/island.tscn --quit-after 120`. Likewise `levels/arena/arena.tscn` and `levels/city/city.tscn`. A clean run prints only the engine's version line; any `ERROR` or `SCRIPT ERROR` is a problem.
- **A test script** (extends `SceneTree`, ends with `quit()`): `godot --headless --path . --script /path/to/test.gd`

## Gotchas

- New `class_name`s need the import command above before headless runs can see them.
- A player death rewinds the level while lives last. The rewind plays out over a few real seconds (`RewindSequence`, pausing the tree in the middle), so wait on `process_frame` until `Rewind._sequence.is_running()` is false before checking the result, and the last one freezes the whole tree. Set a huge `Health` (`health.setup(1.0e9)`) in a test that gets shot.
- `HitStop` and `BulletTime` reset `Engine.time_scale` to 1, so re-set a sped-up scale every frame.
- `EnemyEffects.death` uses `get_tree().current_scene`, which is null when a script adds the level to `root`. The resulting "add_child on null" error is harmless.
- Run one level load per process when comparing several loads.
- A GDScript lambda captures locals by value: assigning to an outer variable inside one (a signal callback collecting results) changes nothing outside. Mutate a container instead (`got[0] = x`).
- The arena is a small walled box with a pillar in front of the spawn view, so projectiles and homing hit geometry within a few dozen metres. Test open-air flight on the island, with the player lifted well above the ground.
- For a deterministic run (comparing a trace before and after a refactor), pass `--fixed-fps 60` and switch off the real-time slow-mo in memory (`GrappleStats.hit_stop_enabled`, `PlayerStats.melee_slowmo_time`); without it the physics step count follows wall time. Don't use it for anything timed in real seconds (bullet time, the rewind sequence): those barely advance at that pace.
- A screenshot script on a small window must set `root.content_scale_mode = Window.CONTENT_SCALE_MODE_DISABLED`, or the project's 2560x1440 stretch shrinks everything to a corner.
