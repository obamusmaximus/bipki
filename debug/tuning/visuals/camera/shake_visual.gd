extends TuningVisual
## Debug: the camera shake on the view. A frame stands for the screen; each attach (every 1.5 s) adds `grapple_shake`
## trauma, which decays at `shake_decay`. The frame moves by up to `shake_max_offset` and rolls by up to
## `shake_max_roll_degrees`, scaled by trauma squared. The wall run's steady shake is `wall_run_shake`. The offset is
## shown at 300 px per metre of frustum offset.

const OFFSET_PX_PER_M := 300.0
const PERIOD := 1.5


static func covers() -> Dictionary:
	return {"CameraFeel": ["grapple_shake", "shake_max_offset", "shake_max_roll_degrees", "shake_decay", "wall_run_shake"]}


func setup() -> void:
	units = Units.NONE
	caption = "The screen shaking (grapple attaches)"


func paint() -> void:
	var trauma: float
	if is_focus("wall_run_shake"):
		trauma = f("wall_run_shake")
		caption = "The screen shaking (wall run)"
	else:
		var since: float = phase(PERIOD)
		trauma = maxf(f("grapple_shake") - f("shake_decay") * since, 0.0)
	var amount: float = trauma * trauma
	var jitter := Vector2(sin(t * 47.0) + sin(t * 29.0) * 0.5, cos(t * 53.0) + cos(t * 31.0) * 0.5) / 1.5
	var offset: Vector2 = jitter * f("shake_max_offset") * amount * OFFSET_PX_PER_M
	var roll: float = deg_to_rad(f("shake_max_roll_degrees")) * amount * sin(t * 41.0)
	var center := Vector2(150.0, 125.0)
	var half := Vector2(110.0, 65.0)
	draw_rect(Rect2(center - half, half * 2.0), FAINT, false, 1.0)
	var corners := PackedVector2Array()
	for c: Vector2 in [Vector2(-1, -1), Vector2(1, -1), Vector2(1, 1), Vector2(-1, 1), Vector2(-1, -1)]:
		corners.append(center + offset + (c * half).rotated(roll))
	draw_polyline(corners, INK, 1.5, true)
	# A horizon line in the frame, so the roll reads.
	draw_line(center + offset + Vector2(-half.x, 20.0).rotated(roll), center + offset + Vector2(half.x, 20.0).rotated(roll), DIM, 1.0, true)
	draw_circle(center + offset, 2.0, INK)
	# Trauma bar.
	var bar := Rect2(300.0, 50.0, 12.0, 150.0)
	draw_rect(bar, FAINT)
	draw_rect(Rect2(bar.position.x, bar.end.y - bar.size.y * trauma, bar.size.x, bar.size.y * trauma), ACCENT)
	text(Vector2(bar.get_center().x, bar.end.y + 14.0), "trauma", DIM, HORIZONTAL_ALIGNMENT_CENTER, 10)
	text(Vector2(size.x - 10.0, 34.0), "%s" % num(trauma), ACCENT, HORIZONTAL_ALIGNMENT_RIGHT)
