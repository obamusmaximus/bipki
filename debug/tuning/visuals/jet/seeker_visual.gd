extends TuningVisual
## Debug: top-down seeker shotgun shot, simulated like Pellets. `pellet_count` pellets leave in a fan of
## `spread_degrees`, fly straight for `homing_delay`, then turn at `turn_rate` toward their tracked drone (dealt out
## newest first). The drone close beside the player is inside the turning circle: its pellets give up, or with
## `brake_into_turns` slow into the turn (down to `min_speed_share`, back up at `speed_recovery`). Tracers are the last
## `tracer_time` of each path.

const DT := 1.0 / 120.0
const PERIOD := 1.6
## Tracked drones, newest pickup first.
const TARGETS: Array[Vector2] = [Vector2(-9.0, 5.0), Vector2(22.0, 40.0), Vector2(-18.0, 30.0)]


static func covers() -> Dictionary:
	return {"SeekerShotgunStats": ["pellet_count", "speed", "spread_degrees", "lifetime", "pellet_radius", "homing_delay", "turn_rate",
		"brake_into_turns", "min_speed_share", "speed_recovery", "tracer_time", "tracer_width", "tracer_color"]}


func setup() -> void:
	ppm = NEAR
	origin = Vector2(180.0, 215.0)
	caption = "Top-down: one shot at three tracked drones"


func paint() -> void:
	grid(10.0)
	var turn: float = deg_to_rad(maxf(f("turn_rate"), 1.0))
	var radius: float = f("speed") / turn
	if focus_any(["turn_rate", "speed", "brake_into_turns"]):
		ring(w(-radius, 0.0), radius * ppm, Color(ACCENT, 0.35))
		ring(w(radius, 0.0), radius * ppm, Color(ACCENT, 0.35))
		text(w(radius * 2.0, 0.0) + Vector2(-4.0, -6.0), "turning circle", ACCENT, HORIZONTAL_ALIGNMENT_RIGHT, 10)
	for target: Vector2 in TARGETS:
		drone(wv(target))
		ring(wv(target), maxf((1.0 + f("pellet_radius")) * ppm, 3.0), Color(ENEMY, 0.3))
	player_top(origin, Vector2.UP)
	var now: float = phase(PERIOD)
	var count: int = maxi(int(f("pellet_count")), 1)
	var spread: float = deg_to_rad(f("spread_degrees"))
	var hits: int = 0
	for i: int in count:
		var a: float = lerpf(-spread, spread, (i + 0.5) / count) if count > 1 else 0.0
		var path: PackedVector2Array = _fly(Vector2(sin(a), cos(a)), TARGETS[i % TARGETS.size()], now)
		if path.size() > 0 and path[path.size() - 1].x > 1.0e8:
			hits += 1
			path.remove_at(path.size() - 1)
		_tracer(path)
	text(Vector2(size.x - 10.0, 34.0), "%d of %d pellets hit" % [hits, count], DIM, HORIZONTAL_ALIGNMENT_RIGHT)


## The pellet's positions up to `until` seconds. A hit appends a far-away marker point.
func _fly(direction: Vector2, target: Vector2, until: float) -> PackedVector2Array:
	var pos := Vector2.ZERO
	var dir: Vector2 = direction
	var speed: float = f("speed")
	var homing: bool = true
	var points := PackedVector2Array([pos])
	var time: float = 0.0
	var lifetime: float = f("lifetime")
	while time < until and time < lifetime:
		speed = minf(speed + f("speed_recovery") * DT, f("speed"))
		if time >= f("homing_delay") and homing:
			var to_target: Vector2 = target - pos
			if not on("brake_into_turns") and _arc_speed(dir, to_target) < speed:
				homing = false
			else:
				var limit: float = deg_to_rad(f("turn_rate")) * DT
				dir = dir.rotated(clampf(dir.angle_to(to_target), -limit, limit))
				if on("brake_into_turns"):
					speed = clampf(minf(speed, _arc_speed(dir, target - pos)), f("speed") * f("min_speed_share"), f("speed"))
		pos += dir * speed * DT
		time += DT
		points.append(pos)
		if pos.distance_to(target) <= 1.0 + f("pellet_radius"):
			if until - time > f("tracer_time"):
				points = PackedVector2Array() # Its tracer has faded.
			points.append(Vector2(1.0e9, 0.0))
			return points
	if time >= lifetime:
		return PackedVector2Array()
	return points


## The last `tracer_time` of the path, fading and narrowing toward its tail.
func _tracer(path: PackedVector2Array) -> void:
	if path.size() < 2:
		return
	var keep: int = maxi(2, int(f("tracer_time") / DT))
	var start: int = maxi(0, path.size() - keep)
	var color: Color = col("tracer_color")
	var width: float = maxf(f("tracer_width") * ppm * 4.0, 1.0)
	for i: int in range(start + 1, path.size()):
		var k: float = float(i - start) / (path.size() - start)
		draw_line(wv(path[i - 1]), wv(path[i]), Color(color, color.a * k), width * k + 0.5, true)
	draw_circle(wv(path[path.size() - 1]), 1.5, color)


## Pellets._arc_speed in 2D.
func _arc_speed(direction: Vector2, to_target: Vector2) -> float:
	var distance: float = to_target.length()
	var angle: float = absf(direction.angle_to(to_target))
	if distance < 0.0001 or angle < 0.0001:
		return INF
	var bend: float = sin(angle) if angle < PI * 0.5 else 1.0
	return deg_to_rad(f("turn_rate")) * distance / (2.0 * bend)
