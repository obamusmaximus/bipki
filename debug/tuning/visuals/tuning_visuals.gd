class_name TuningVisuals
extends RefCounted
## Debug: finds the animated diagram (a TuningVisual) for a tunable. Each diagram script says which tunables it covers
## (`covers()`); list a new diagram in SCRIPTS. A tunable inherited from a base stats class (EnemyStats for DroneStats)
## is found under the base class's name.

const SCRIPTS: Array[Script] = [
	# Player
	preload("res://debug/tuning/visuals/player/jump_visual.gd"),
	preload("res://debug/tuning/visuals/player/air_steer_visual.gd"),
	preload("res://debug/tuning/visuals/player/speed_curve_visual.gd"),
	preload("res://debug/tuning/visuals/player/bunnyhop_visual.gd"),
	preload("res://debug/tuning/visuals/player/wall_run_speed_visual.gd"),
	preload("res://debug/tuning/visuals/player/wall_run_angle_visual.gd"),
	preload("res://debug/tuning/visuals/player/wall_run_side_visual.gd"),
	preload("res://debug/tuning/visuals/player/trajectory_visual.gd"),
	preload("res://debug/tuning/visuals/player/obstacle_assist_visual.gd"),
	preload("res://debug/tuning/visuals/player/edge_visual.gd"),
	preload("res://debug/tuning/visuals/player/melee_visual.gd"),
	# Grapple and combat
	preload("res://debug/tuning/visuals/grapple/launch_visual.gd"),
	preload("res://debug/tuning/visuals/grapple/swing_visual.gd"),
	preload("res://debug/tuning/visuals/grapple/strike_visual.gd"),
	preload("res://debug/tuning/visuals/grapple/enemy_lock_visual.gd"),
	preload("res://debug/tuning/visuals/grapple/throw_aim_visual.gd"),
	preload("res://debug/tuning/visuals/grapple/rope_retract_visual.gd"),
	preload("res://debug/tuning/visuals/grapple/rope_look_visual.gd"),
	preload("res://debug/tuning/visuals/grapple/throw_gauge_visual.gd"),
	preload("res://debug/tuning/visuals/shared/time_scale_visual.gd"),
	preload("res://debug/tuning/visuals/shared/key_hold_visual.gd"),
	# Camera
	preload("res://debug/tuning/visuals/camera/fov_visual.gd"),
	preload("res://debug/tuning/visuals/camera/shake_visual.gd"),
	preload("res://debug/tuning/visuals/camera/walk_bob_visual.gd"),
	preload("res://debug/tuning/visuals/camera/lean_visual.gd"),
	# HUD
	preload("res://debug/tuning/visuals/hud/visor_visual.gd"),
	preload("res://debug/tuning/visuals/hud/ability_visual.gd"),
	preload("res://debug/tuning/visuals/hud/speedometer_visual.gd"),
	preload("res://debug/tuning/visuals/hud/damage_number_visual.gd"),
	preload("res://debug/tuning/visuals/hud/minimap_visual.gd"),
	# Jet
	preload("res://debug/tuning/visuals/jet/hover_visual.gd"),
	preload("res://debug/tuning/visuals/jet/surge_visual.gd"),
	preload("res://debug/tuning/visuals/jet/fuel_visual.gd"),
	preload("res://debug/tuning/visuals/jet/scanner_visual.gd"),
	preload("res://debug/tuning/visuals/jet/track_marker_visual.gd"),
	preload("res://debug/tuning/visuals/jet/seeker_visual.gd"),
	# Enemies
	preload("res://debug/tuning/visuals/enemy/drone_ring_visual.gd"),
	preload("res://debug/tuning/visuals/enemy/drone_flight_visual.gd"),
	preload("res://debug/tuning/visuals/enemy/beam_visual.gd"),
	preload("res://debug/tuning/visuals/enemy/attack_timeline_visual.gd"),
	preload("res://debug/tuning/visuals/enemy/thrown_visual.gd"),
	# Level
	preload("res://debug/tuning/visuals/level/moon_visual.gd"),
	preload("res://debug/tuning/visuals/level/sky_visual.gd"),
	preload("res://debug/tuning/visuals/level/fog_visual.gd"),
	preload("res://debug/tuning/visuals/level/arena_grid_visual.gd"),
	# Water
	preload("res://debug/tuning/visuals/water/wave_profile_visual.gd"),
	preload("res://debug/tuning/visuals/water/wave_direction_visual.gd"),
	preload("res://debug/tuning/visuals/water/calm_visual.gd"),
	preload("res://debug/tuning/visuals/water/shore_visual.gd"),
	preload("res://debug/tuning/visuals/water/glitter_visual.gd"),
]

## "Class.prop" to the diagram script, built on first use.
static var _lookup: Dictionary = {}


## A new diagram for `prop` of `resource`, or null when it has none.
static func create(resource: Resource, prop: String) -> TuningVisual:
	var script: Script = find(resource, prop)
	if script == null:
		return null
	var visual: TuningVisual = script.new()
	visual.stats = resource
	visual.prop = prop
	return visual


## The diagram script for `prop` of `resource`, or null.
static func find(resource: Resource, prop: String) -> Script:
	if _lookup.is_empty():
		_build()
	var current: Script = resource.get_script() as Script
	while current != null:
		var key: String = "%s.%s" % [current.get_global_name(), prop]
		if _lookup.has(key):
			return _lookup[key]
		current = current.get_base_script()
	return null


static func _build() -> void:
	for script: Script in SCRIPTS:
		var covered: Dictionary = script.call("covers")
		for stats_class: String in covered:
			for name: String in covered[stats_class]:
				_lookup["%s.%s" % [stats_class, name]] = script
