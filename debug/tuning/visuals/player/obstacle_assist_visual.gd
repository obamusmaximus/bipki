extends TuningVisual
## Debug: top-down obstacle assist. A player flies at a building's face near its corner. Once a hit is predicted within
## `assist_lookahead`, a sideways push (up to `assist_max_accel` times `assist_strength`) steers the path past the corner
## with `assist_clearance` to spare. The unassisted path is the faint line into the wall.

const DT := 1.0 / 60.0
const SPEED := 30.0
const FACE_Y := 42.0 # The building's face, metres ahead of the start.
const CORNER_X := 6.0 # The building spans x below this.
const DURATION := 2.2


static func covers() -> Dictionary:
	return {"PlayerStats": ["assist_strength", "assist_lookahead", "assist_clearance", "assist_min_speed", "assist_max_accel"]}


func setup() -> void:
	ppm = NEAR
	origin = Vector2(130.0, 228.0)
	caption = "Top-down: flying at a building's corner"


func paint() -> void:
	grid(10.0)
	var face: Vector2 = w(-40.0, FACE_Y + 12.0)
	var corner: Vector2 = w(CORNER_X, FACE_Y)
	draw_rect(Rect2(face, corner - face), Color(INK, 0.2))
	draw_line(w(-40.0, FACE_Y), corner, INK, 2.0)
	# Clearance line beside the corner.
	var clear_x: float = CORNER_X + f("assist_clearance")
	dashed(w(clear_x, FACE_Y - 6.0), w(clear_x, FACE_Y + 12.0), hl("assist_clearance", DIM))
	measure(corner + Vector2(0.0, 10.0), w(clear_x, FACE_Y) + Vector2(0.0, 10.0), "%s m" % num(f("assist_clearance")), hl("assist_clearance", DIM), Vector2(-6.0, 14.0))
	dashed(w(0.0, 0.0), w(0.0, FACE_Y), FAINT)
	var path: PackedVector2Array = _simulate()
	var color: Color = ACCENT if focus_any(["assist_strength", "assist_max_accel", "assist_lookahead"]) else PATH
	for i: int in range(1, path.size()):
		draw_line(wv(path[i - 1]), wv(path[i]), color, 2.0, true)
	# Where the hit is first acted on.
	var trigger_y: float = FACE_Y - SPEED * minf(f("assist_lookahead"), f("prediction_seconds"))
	dashed(w(-12.0, trigger_y), w(16.0, trigger_y), hl("assist_lookahead", FAINT))
	text(w(-12.0, trigger_y) + Vector2(-4.0, 4.0), "lookahead %s s" % num(f("assist_lookahead")), hl("assist_lookahead", DIM), HORIZONTAL_ALIGNMENT_RIGHT, 10)
	var i_now: int = clampi(int(phase(DURATION + 0.5) / DT), 0, path.size() - 1)
	var a: Vector2 = wv(path[i_now])
	player_top(a, wv(path[mini(i_now + 1, path.size() - 1)]) - a)
	if SPEED < f("assist_min_speed"):
		text(Vector2(size.x - 10.0, 34.0), "%s m/s is below the min speed: no assist" % num(SPEED), ACCENT, HORIZONTAL_ALIGNMENT_RIGHT)
	else:
		text(Vector2(size.x - 10.0, 34.0), "%s m/s" % num(SPEED), DIM, HORIZONTAL_ALIGNMENT_RIGHT)


func _simulate() -> PackedVector2Array:
	var pos := Vector2.ZERO
	var vel := Vector2(0.0, SPEED)
	var points := PackedVector2Array([pos])
	var time: float = 0.0
	var steering: bool = false
	var lookahead: float = minf(f("assist_lookahead"), f("prediction_seconds"))
	while time < DURATION:
		var to_face: float = (FACE_Y - pos.y) / maxf(vel.y, 0.01)
		var needed: float = CORNER_X + f("assist_clearance") - pos.x
		var hit_x: float = pos.x + vel.x * to_face
		var would_hit: bool = pos.y < FACE_Y and hit_x < CORNER_X
		if would_hit and to_face <= lookahead:
			steering = true
		if steering and pos.y < FACE_Y and vel.length() >= f("assist_min_speed"):
			# Push sized to clear by the clearance in the time left.
			var miss: float = needed - vel.x * to_face
			if miss > 0.0:
				var accel: float = 2.0 * miss / maxf(to_face * to_face, 0.01)
				accel = minf(accel, f("assist_max_accel")) * f("assist_strength")
				vel.x += accel * DT
		if pos.y < FACE_Y and pos.y + vel.y * DT >= FACE_Y and pos.x < CORNER_X:
			pos.y = FACE_Y - 0.5 # Hit the wall: stop there.
			points.append(pos)
			break
		pos += vel * DT
		time += DT
		points.append(pos)
	return points
