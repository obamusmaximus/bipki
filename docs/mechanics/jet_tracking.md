# Jet tracking (scanner, scouting, track markers)

Read this before working on the jet's tracking or anything that aims at tracked enemies. Update it at the end of the task (see `docs/mechanics/README.md`). Name tunables, never their values.

**Scripts:** `jet/tracking.gd` (`Tracking`), `jet/scanner_shape.gd` (`ScannerShape`), `jet/hud/scanner_frame.gd` (`ScannerFrame`), `jet/hud/track_markers.gd` (`TrackMarkers`). Tunables: `TrackingStats` (tuning panel tab "Jet").
**Related:** the kit and its afterburner (which scouts) in `jet.md`; the weapons that use the tracks in `seeker_shotgun.md` and `bombardment.md`.

## Intent
The jet kit's weapons are smart: they aim at what the player has tracked rather than at the crosshair, so one shot can deal with many enemies. Tracking is passive (no key): keeping an enemy in the scanner picks it up, and the afterburner scouts everything nearby.

## How it works
- **Tracking:** `Tracking` (a child of `JetLoadout`, ticked in `begin_frame`) keeps the set of tracked enemies the weapons aim at, and reports changes with `tracks_changed`. It works automatically, with no key, in game time. `get_targets` lists them in pickup order, oldest first: a refresh keeps an enemy's place, a track that ran out and is picked up again goes to the end.
- **Scanner:** a pyramid in front of the view. On screen it is a rectangle `scanner_share` of the screen in the middle, so it scales with the FOV (`DynamicFov` included). Its edges bow by `frame_edge_curve` (the corners stay put). `ScannerShape` holds the shape, and both the scanner test and the HUD frame use it, so the frame is exact. An enemy that stays in it, within `scanner_range` and in sight (a ray from the camera that hits no World), for `scanner_pickup_time` is tracked for `track_time`. Leaving it before then starts the pickup over. A tracked enemy in the scanner has its track refreshed to at least `track_time`. The scanner holds up to `max_tracks`.
- **Scouting:** while the afterburner burns, every enemy in sight within `scout_range`, in any direction, is tracked at once for `scout_track_time`. Scouting isn't limited by `max_tracks`, but the scanner adds nothing while that many or more are tracked.
- A track ends when its time runs out or its enemy dies.
- **Tracking HUD:** a thin blue frame shows the scanner (`ScannerFrame`). Thin red rectangles mark tracked enemies (`TrackMarkers`), `marker_world_size` across in the world (at least `marker_min_px`). They blink at `marker_blink_rate` during the last `marker_blink_time` of a track. Above each, a green health bar blinks with it: one segment per `health_bar_segment_hp` of the enemy's max health (enemy health is meant to be a multiple of it), so tougher types get more, narrower segments. Both are full screen in the Hud's `Underlay`, unscaled by the HUD scale, because they match the 3D view.
- **Rewind:** tracks aren't saved. They are dropped when the player goes down (`Tracking.clear`, so no markers show during the playback) and the player comes back with none.

## Known issues and parked
- **Placeholder to tune:** `scanner_range` was picked without a brief.
- Enemies tracked behind the camera (scouting) have no marker, and there is no sign of a pickup in progress. Edge arrows and a filling marker are candidates.
