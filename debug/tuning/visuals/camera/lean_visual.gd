extends TuningVisual
## Debug: the camera lean on the view. A frame stands for the screen with a horizon; it rolls into sideways movement
## (the speed swings left and right), at most `lean_degrees` from `lean_reference_speed`, following at
## `lean_smoothing`. For the wall run roll, a run starts and ends with the wall on the left.

const PERIOD := 4.0
const SIDE_SPEED := 25.0


static func covers() -> Dictionary:
	return {"CameraFeel": ["lean_enabled", "lean_degrees", "lean_reference_speed", "lean_smoothing", "wall_run_roll_degrees"]}


func setup() -> void:
	units = Units.NONE
	caption = "The screen rolling into sideways movement"


func paint() -> void:
	var wall_mode: bool = is_focus("wall_run_roll_degrees")
	var dt: float = 1.0 / 60.0
	var roll: float = 0.0
	var side: float = 0.0
	var time: float = 0.0
	var now: float = phase(PERIOD)
	while time <= now:
		var target: float
		if wall_mode:
			target = f("wall_run_roll_degrees") if time > 0.5 and time < 2.8 else 0.0
		else:
			side = SIDE_SPEED * sin(TAU * time / PERIOD)
			target = f("lean_degrees") * clampf(side / maxf(f("lean_reference_speed"), 0.01), -1.0, 1.0) if on("lean_enabled") else 0.0
		roll += (target - roll) * (1.0 - exp(-f("lean_smoothing") * dt))
		time += dt
	var center := Vector2(180.0, 125.0)
	var half := Vector2(120.0, 70.0)
	var r: float = deg_to_rad(roll)
	var corners := PackedVector2Array()
	for c: Vector2 in [Vector2(-1, -1), Vector2(1, -1), Vector2(1, 1), Vector2(-1, 1), Vector2(-1, -1)]:
		corners.append(center + (c * half).rotated(r))
	draw_polyline(corners, INK, 1.5, true)
	# The world's horizon stays level; the frame turns around it.
	draw_line(center + Vector2(-150.0, 10.0), center + Vector2(150.0, 10.0), DIM, 1.0)
	if wall_mode and absf(roll) > 0.5:
		draw_rect(Rect2(0.0, 40.0, 30.0, 170.0), Color(INK, 0.2))
		text(Vector2(34.0, 60.0), "wall", DIM)
	elif not wall_mode:
		arrow(center + Vector2(0.0, 90.0), center + Vector2(side * 2.5, 90.0), PATH, 2.0)
		text(center + Vector2(0.0, 112.0), "sideways %s m/s" % num(side), PATH, HORIZONTAL_ALIGNMENT_CENTER, 10)
	text(Vector2(size.x - 10.0, 34.0), "roll %s°" % num(roll), ACCENT, HORIZONTAL_ALIGNMENT_RIGHT)
