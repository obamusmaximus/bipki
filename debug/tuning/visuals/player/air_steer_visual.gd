extends TuningVisual
## Debug: top-down air steering. The player flies forward, then holds a key to the right. Fast (at or above
## `air_turn_min_speed`) the turn rate turns the velocity without adding speed; slow, or with the turn rate off,
## the key adds speed toward `air_speed` at `air_acceleration`. The fast flight is drawn in blue, a slow start in grey.

const DT := 1.0 / 60.0
const DURATION := 2.6
const KEY_AT := 0.4
const FAST := 20.0
const SLOW := 3.0


static func covers() -> Dictionary:
	return {"PlayerStats": ["air_speed", "air_acceleration", "air_turn_rate_enabled", "air_turn_rate_degrees", "air_turn_min_speed"]}


func setup() -> void:
	ppm = NEAR
	origin = Vector2(110.0, 222.0)
	caption = "Top-down: fly forward, then hold right"


func paint() -> void:
	grid(10.0)
	var fast: PackedVector2Array = _simulate(FAST)
	var slow: PackedVector2Array = _simulate(SLOW)
	var turn_color: Color = ACCENT if focus_any(["air_turn_rate_degrees", "air_turn_rate_enabled"]) else PATH
	var push_color: Color = ACCENT if focus_any(["air_speed", "air_acceleration", "air_turn_min_speed"]) else DIM
	_draw_path(fast, turn_color)
	_draw_path(slow, push_color)
	var i: int = clampi(int(phase(DURATION + 0.6) / DT), 0, fast.size() - 1)
	for path: PackedVector2Array in [fast, slow]:
		var a: Vector2 = wv(path[i])
		var b: Vector2 = wv(path[mini(i + 1, path.size() - 1)])
		player_top(a, b - a)
	var key_on: bool = phase(DURATION + 0.6) >= KEY_AT
	text(Vector2(size.x - 10.0, 34.0), "D held" if key_on else "no key", ACCENT if key_on else DIM, HORIZONTAL_ALIGNMENT_RIGHT)
	var mode: String = "turn rate %s°/s" % num(f("air_turn_rate_degrees")) if on("air_turn_rate_enabled") else "turn rate off"
	text(Vector2(size.x - 10.0, 48.0), "blue: %s m/s, %s" % [num(FAST), mode], turn_color, HORIZONTAL_ALIGNMENT_RIGHT)
	text(Vector2(size.x - 10.0, 62.0), "grey: %s m/s start, push to %s" % [num(SLOW), num(f("air_speed"))], push_color, HORIZONTAL_ALIGNMENT_RIGHT)


func _draw_path(path: PackedVector2Array, color: Color) -> void:
	var px := PackedVector2Array()
	for p: Vector2 in path:
		px.append(wv(p))
	draw_polyline(px, Color(color, 0.8), 1.5, true)


## Positions over DURATION for a flight starting at `speed` straight ahead, the right key held from KEY_AT.
func _simulate(speed: float) -> PackedVector2Array:
	var pos := Vector2.ZERO
	var vel := Vector2(0.0, speed)
	var points := PackedVector2Array([pos])
	var time: float = 0.0
	while time < DURATION:
		if time >= KEY_AT:
			vel = _steer(vel, Vector2.RIGHT)
		pos += vel * DT
		time += DT
		points.append(pos)
	return points


## Steering.air in 2D.
func _steer(vel: Vector2, wanted: Vector2) -> Vector2:
	if on("air_turn_rate_enabled") and vel.length() >= f("air_turn_min_speed"):
		var limit: float = deg_to_rad(f("air_turn_rate_degrees")) * DT
		# Screen and world turn the same way here, since y is "forward" on both.
		return vel.rotated(clampf(vel.angle_to(wanted), -limit, limit))
	var along: float = vel.dot(wanted)
	if along >= f("air_speed"):
		return vel
	return vel + wanted * minf(f("air_acceleration") * DT, f("air_speed") - along)
