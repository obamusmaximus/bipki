extends TuningVisual
## Debug: where drones hold around their target. Isometric: the standoff sphere, the goal rings at `standoff` plus each of
## `ring_margins`, at each of `goal_heights`, with drones spread at least `goal_separation_degrees` apart (seen from the
## target). Top-down, for the ranges: `seek_range`, and the band (`goal_keep_min` to `goal_keep_max` beyond the standoff)
## the player can move within before a drone picks a new goal.

const DRONES := 4


static func covers() -> Dictionary:
	return {"DroneStats": ["standoff", "ring_margins", "goal_heights", "goal_separation_degrees", "seek_range", "goal_keep_min", "goal_keep_max"]}


func paint() -> void:
	if focus_any(["seek_range", "goal_keep_min", "goal_keep_max"]):
		_ranges()
	else:
		_rings()


func _rings() -> void:
	ppm = NEAR
	origin = Vector2(180.0, 175.0)
	caption = "Isometric: goal rings round the player"
	var standoff: float = f("standoff")
	var margins: PackedFloat32Array = stats.get("ring_margins")
	var heights: PackedFloat32Array = stats.get("goal_heights")
	# Standoff sphere: its equator and outline.
	_circle(standoff, 0.0, hl("standoff", DIM), 1.0)
	draw_arc(iso(Vector3.ZERO), standoff * ppm, 0.0, TAU, 48, Color(hl("standoff", DIM), 0.4), 1.0, true)
	for margin: float in margins:
		for h: float in heights:
			var color: Color = PATH
			if is_focus("ring_margins") or is_focus("goal_heights"):
				color = ACCENT
			_circle(standoff + margin, h, Color(color, 0.35), 1.0)
	player_side(iso(Vector3.ZERO))
	# Drones on the nearest ring, spread by the separation, turning slowly.
	var separation: float = deg_to_rad(maxf(f("goal_separation_degrees"), 1.0))
	var radius: float = standoff + (margins[0] if margins.size() > 0 else 0.0)
	var h0: float = heights[0] if heights.size() > 0 else 0.0
	for i: int in DRONES:
		var a: float = t * 0.15 + i * separation
		var p := Vector3(cos(a) * radius, h0 + 1.0, sin(a) * radius)
		draw_line(iso(Vector3.ZERO + Vector3.UP), iso(p), Color(hl("goal_separation_degrees", DIM), 0.4), 1.0, true)
		drone(iso(p))
	text(Vector2(size.x - 10.0, 34.0), "%d rings x %d heights, %s° apart" % [margins.size(), heights.size(), num(rad_to_deg(separation))], DIM, HORIZONTAL_ALIGNMENT_RIGHT)


func _ranges() -> void:
	ppm = FAR
	origin = Vector2(180.0, 128.0)
	caption = "Top-down: seek range and goal keeping"
	var standoff: float = f("standoff")
	ring(origin, f("seek_range") * ppm, hl("seek_range", DIM), 1.5)
	text(origin + Vector2(0.0, -f("seek_range") * ppm - 4.0), "seek %s m" % num(f("seek_range")), hl("seek_range", DIM), HORIZONTAL_ALIGNMENT_CENTER, 10)
	# A drone holds its goal; the band around it is where the player may wander.
	var goal: Vector2 = origin + Vector2(standoff + 5.0, 0.0) * ppm
	var inner: float = (standoff + f("goal_keep_min")) * ppm
	var outer: float = (standoff + f("goal_keep_max")) * ppm
	var band_color: Color = ACCENT if focus_any(["goal_keep_min", "goal_keep_max"]) else PATH
	draw_arc(goal, (inner + outer) * 0.5, 0.0, TAU, 64, Color(band_color, 0.15), outer - inner, true)
	ring(goal, standoff * ppm, FAINT)
	drone(goal)
	var player: Vector2 = origin + Vector2(cos(t * 0.5), sin(t * 0.7)) * Vector2(28.0, 22.0) * ppm
	var d: float = player.distance_to(goal) / ppm
	var keeps: bool = d >= standoff + f("goal_keep_min") and d <= standoff + f("goal_keep_max")
	player_top(player, Vector2.UP, INK if keeps else ENEMY)
	text(Vector2(size.x - 10.0, 34.0), "keeps its goal" if keeps else "picks a new goal", INK if keeps else ENEMY, HORIZONTAL_ALIGNMENT_RIGHT)


## A horizontal circle of `radius` at height `h`, in isometric.
func _circle(radius: float, h: float, color: Color, width: float) -> void:
	var points := PackedVector2Array()
	for k: int in 49:
		var a: float = TAU * k / 48.0
		points.append(iso(Vector3(cos(a) * radius, h, sin(a) * radius)))
	draw_polyline(points, color, width, true)
