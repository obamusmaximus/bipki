extends TuningVisual
## Debug: top-down surge. A surge sets `surge_speed` at once along the keys; then the look turns right and the velocity
## follows it at `surge_steer_accel` (a high value turns almost at once, a low one drifts wide).

const DT := 1.0 / 60.0
const SECONDS := 1.4
const TURN_AT := 0.5


static func covers() -> Dictionary:
	return {"JetStats": ["surge_speed", "surge_steer_accel"]}


func setup() -> void:
	ppm = NEAR
	origin = Vector2(60.0, 225.0)
	caption = "Top-down: surge forward, then the look turns right"


func paint() -> void:
	grid(10.0)
	var speed: float = f("surge_speed")
	var vel := Vector2(0.0, speed)
	var pos := Vector2.ZERO
	var points := PackedVector2Array([pos])
	var wanted_points := PackedVector2Array([pos])
	var wanted_pos := Vector2.ZERO
	var time: float = 0.0
	while time < SECONDS:
		var target: Vector2 = Vector2(0.0, speed) if time < TURN_AT else Vector2(speed, 0.0)
		vel = vel.move_toward(target, f("surge_steer_accel") * DT)
		pos += vel * DT
		wanted_pos += target * DT
		points.append(pos)
		wanted_points.append(wanted_pos)
		time += DT
	var wanted_px := PackedVector2Array()
	for p: Vector2 in wanted_points:
		wanted_px.append(wv(p))
	draw_polyline(wanted_px, FAINT, 1.0, true)
	var path_px := PackedVector2Array()
	for p: Vector2 in points:
		path_px.append(wv(p))
	draw_polyline(path_px, ACCENT, 2.0, true)
	var i_now: int = clampi(int(phase(SECONDS + 0.5) / DT), 0, points.size() - 1)
	var at: Vector2 = path_px[i_now]
	player_top(at, path_px[mini(i_now + 1, path_px.size() - 1)] - at)
	text(Vector2(size.x - 10.0, 34.0), "%s m/s; faint: the look's path" % num(speed), DIM, HORIZONTAL_ALIGNMENT_RIGHT)
