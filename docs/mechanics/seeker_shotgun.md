# Seeker shotgun (the jet's main weapon)

Read this before working on the seeker shotgun or its pellets. Update it at the end of the task (see `docs/mechanics/README.md`). Name tunables, never their values.

**Scripts:** `jet/seeker_shotgun.gd` (`SeekerShotgun`, child of `JetLoadout`), `jet/pellets.gd` (`Pellets`), `jet/pellet_tracers.gd` (`PelletTracers`). Tunables: `SeekerShotgunStats` (tuning panel tab "Jet").
**Related:** the tracks it aims at in `jet_tracking.md`; the kit and its weapon rules in `jet.md`; damage numbers in `combat.md`.

## Intent
The jet kit's main weapon, built to start small toward the kit's goal of handling many enemies at once. A spread of homing pellets either sinks into one or two enemies for massive damage (aimed point blank, or few tracks) or chips at many (many tracks). No cooldown and no fuel cost. The homing must leave aim mattering (the user's call): a pellet that can't make the turn gives up rather than circling back.

## How it works
- **Firing (`SeekerShotgun`):** each press of `fire` (LMB, no cooldown, locked out by the afterburner) sends `pellet_count` pellets from `muzzle_offset` in a `spread_degrees` cone at the crosshair's point (within `aim_range`). The tracks are dealt out to the pellets newest pickup first, round again (7 tracked: the newest gets two of 8; `Tracking.get_targets` is oldest first).
- **Flight (`Pellets`, one node for all pellets, plain data, top level in world space):** a pellet flies straight for `homing_delay`, then turns toward its enemy at up to `turn_rate` (point blank, everything lands in the enemy in front). Once its enemy is out of reach, it gives up and flies straight on until `lifetime`, like a seeker out of fuel. Out of reach means its speed is above the speed whose arc reaches the enemy (turn rate × distance / 2 sin of the angle off the nose, counted as 90 degrees past 90), i.e. it would orbit. So a shot fired past a close enemy misses: aim still matters. `brake_into_turns` (off) brakes into the turn instead: down to that speed, no lower than `min_speed_share`, then back up at `speed_recovery`. With its enemy gone, or no tracks, it flies straight. Any world or enemy contact (a `pellet_radius` sphere cast) stops it, dealing `damage` to an enemy; `lifetime` ends it.
- **Tracers (`PelletTracers`, one `ImmediateMesh` for all):** each pellet's path over the last `tracer_time` is drawn as a camera-facing additive ribbon that narrows and fades to the tail.
- **Sound:** a synthesized crack per shot (`shot_db`).
- **Rewind:** pellets aren't saved. They are dropped when the player goes down and at the restore (`SeekerShotgun.clear`).

## Settled (don't re-open without a reason from playtesting)
- **Give up, don't brake:** an out-of-reach pellet flies off like a seeker out of fuel. Braking stays available behind `brake_into_turns`.

## Tried and passed on
- Pellets homing at a fixed speed and turn rate to the end: one passing an enemy closer than its turning radius circled it until `lifetime` (8 of 16 close pass-bys in a headless test).
- Braking into the turn as the default (hit 16 of 16 close pass-bys): it made shooting brainless. Kept behind `brake_into_turns`.

## Known issues and parked
- With `brake_into_turns` on, the braked hook back from a close enemy well off the crosshair can hit the world behind it first.
- Pellets on an enemy that dies mid-flight fly straight on (retargeting to another track is a candidate).
- There is no hit spark, view model or recoil yet.
