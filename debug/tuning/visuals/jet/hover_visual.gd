extends TuningVisual
## Debug: side view of switching hover on mid-fall. The player was falling fast and moving fast; in hover the fall
## settles (`hover_vertical_damping` against `hover_gravity_scale` of the air gravity) and the horizontal speed brakes to
## `hover_strafe_speed` at `hover_strafe_accel` with W held. The faint line is the same fall without hover.

const DT := 1.0 / 60.0
const SECONDS := 3.5
const START := Vector2(32.0, -12.0) # Horizontal and vertical speed when hover goes on.


static func covers() -> Dictionary:
	return {"JetStats": ["hover_gravity_scale", "hover_strafe_speed", "hover_strafe_accel", "hover_vertical_damping"]}


func setup() -> void:
	ppm = NEAR
	origin = Vector2(20.0, 225.0)
	caption = "Side view: hover on while falling, W held"


func paint() -> void:
	grid(10.0)
	ground()
	var g: float = fo("PlayerStats", "gravity")
	var fall_scale: float = fo("PlayerStats", "fall_gravity_scale")
	var hover := PackedVector2Array()
	var free := PackedVector2Array()
	var speeds: Array[float] = []
	var pos := Vector2(0.0, 30.0)
	var vel: Vector2 = START
	var free_pos: Vector2 = pos
	var free_vel: Vector2 = START
	var time: float = 0.0
	while time < SECONDS:
		hover.append(pos)
		free.append(free_pos)
		speeds.append(vel.x)
		vel.y -= g * (fall_scale if vel.y < 0.0 else 1.0) * f("hover_gravity_scale") * DT
		vel.y /= 1.0 + f("hover_vertical_damping") * DT
		vel.x = move_toward(vel.x, f("hover_strafe_speed"), f("hover_strafe_accel") * DT)
		pos += vel * DT
		pos.y = maxf(pos.y, 0.0)
		free_vel.y -= g * (fall_scale if free_vel.y < 0.0 else 1.0) * DT
		free_pos += free_vel * DT
		free_pos.y = maxf(free_pos.y, 0.0)
		time += DT
	var free_px := PackedVector2Array()
	for p: Vector2 in free:
		free_px.append(wv(p))
	draw_polyline(free_px, FAINT, 1.0, true)
	var vertical: bool = focus_any(["hover_gravity_scale", "hover_vertical_damping"])
	for i: int in range(1, hover.size()):
		draw_line(wv(hover[i - 1]), wv(hover[i]), ACCENT if vertical else PATH, 2.0, true)
		# Dots every 0.25 s: their spacing is the horizontal speed.
		if i % 15 == 0:
			draw_circle(wv(hover[i]), 2.0, PATH if vertical else ACCENT)
	var i_now: int = clampi(int(phase(SECONDS + 0.5) / DT), 0, hover.size() - 1)
	player_side(wv(hover[i_now]))
	text(Vector2(size.x - 10.0, 34.0), "forward %s m/s" % num(speeds[i_now]), hl("hover_strafe_speed", INK), HORIZONTAL_ALIGNMENT_RIGHT)
	text(Vector2(size.x - 10.0, 48.0), "dots every 0.25 s", DIM, HORIZONTAL_ALIGNMENT_RIGHT, 10)
