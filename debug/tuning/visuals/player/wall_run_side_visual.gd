extends TuningVisual
## Debug: side views of the wall run. Facing the wall: a run sinking under `wall_run_gravity_scale`, then a jump off.
## In profile (wall on the left): a head-on latch sliding down for `wall_run_head_on_time` and letting go, and the jump
## straight back from it; or the climb speed above which a wall isn't latched.

const DT := 1.0 / 60.0
const RUN_SPEED := 20.0
const RUN_TIME := 2.2


static func covers() -> Dictionary:
	return {"PlayerStats": ["wall_run_gravity_scale", "wall_run_jump_speed", "wall_run_head_on_enabled", "wall_run_head_on_time",
		"wall_run_head_on_gravity_scale", "wall_run_head_on_jump_speed", "wall_run_max_rise_speed"]}


func paint() -> void:
	match prop:
		"wall_run_gravity_scale", "wall_run_jump_speed":
			_run()
		"wall_run_max_rise_speed":
			_rise()
		_:
			_head_on()


func _run() -> void:
	ppm = NEAR
	origin = Vector2(24.0, 190.0)
	caption = "Facing the wall: a %s m/s run, then a jump off" % num(RUN_SPEED)
	draw_rect(Rect2(0.0, 40.0, size.x, origin.y - 40.0), Color(INK, 0.06))
	ground()
	var g: float = f("gravity")
	var points := PackedVector2Array()
	var pos := Vector2(0.0, 6.0)
	var vy: float = 0.0
	var time: float = 0.0
	var jump_index: int = 0
	while time < RUN_TIME + 1.5 and pos.y > 0.0:
		points.append(wv(pos))
		if time < RUN_TIME:
			vy -= g * f("wall_run_gravity_scale") * DT
			jump_index = points.size()
		else:
			if jump_index == points.size() - 1:
				vy = f("wall_run_jump_speed")
			vy -= g * (f("fall_gravity_scale") if vy < 0.0 else 1.0) * DT
		pos += Vector2(RUN_SPEED, vy) * DT
		time += DT
	for i: int in range(1, points.size()):
		var color: Color = PATH
		if i < jump_index and is_focus("wall_run_gravity_scale"):
			color = ACCENT
		elif i >= jump_index and is_focus("wall_run_jump_speed"):
			color = ACCENT
		draw_line(points[i - 1], points[i], color, 2.0, true)
	var drop: float = 0.5 * g * f("wall_run_gravity_scale") * RUN_TIME * RUN_TIME
	text(Vector2(size.x - 10.0, 34.0), "sinks %s m over %s s of run" % [num(drop), num(RUN_TIME)], hl("wall_run_gravity_scale", DIM), HORIZONTAL_ALIGNMENT_RIGHT)
	var i_now: int = clampi(int(phase(points.size() * DT + 0.6) / DT), 0, points.size() - 1)
	player_side(points[i_now])


func _head_on() -> void:
	ppm = BODY
	origin = Vector2(40.0, 210.0)
	caption = "Profile, wall on the left: head-on latch"
	draw_rect(Rect2(0.0, 0.0, origin.x, size.y), Color(INK, 0.2))
	ground()
	var g: float = f("gravity")
	var start_y: float = 9.0
	var x: float = PLAYER_RADIUS
	# Slide, then let go and fall.
	var slide := PackedVector2Array()
	var y: float = start_y
	var vy: float = 0.0
	var time: float = 0.0
	var let_go: int = -1
	while y > 0.0 and time < 4.0:
		slide.append(w(x, y))
		var latched: bool = on("wall_run_head_on_enabled") and time < f("wall_run_head_on_time")
		if not latched and let_go < 0:
			let_go = slide.size() - 1
		vy -= g * (f("wall_run_head_on_gravity_scale") if latched else f("fall_gravity_scale")) * DT
		y += vy * DT
		time += DT
	var slide_color: Color = ACCENT if focus_any(["wall_run_head_on_time", "wall_run_head_on_gravity_scale", "wall_run_head_on_enabled"]) else PATH
	draw_polyline(slide, slide_color, 2.0, true)
	if let_go > 0:
		draw_circle(slide[let_go], 3.0, slide_color)
		text(slide[let_go] + Vector2(8.0, 4.0), "lets go after %s s" % num(f("wall_run_head_on_time")), slide_color)
	if not on("wall_run_head_on_enabled"):
		text(Vector2(size.x - 10.0, 34.0), "latch off: falls at once", ACCENT, HORIZONTAL_ALIGNMENT_RIGHT)
	# The jump straight back.
	var jump := PackedVector2Array()
	var p := Vector2(x, start_y)
	var v := Vector2(f("wall_run_head_on_jump_speed"), f("jump_speed"))
	time = 0.0
	while p.y > 0.0 and time < 3.0:
		jump.append(wv(p))
		v.y -= g * (f("fall_gravity_scale") if v.y < 0.0 else 1.0) * DT
		p += v * DT
		time += DT
	draw_polyline(jump, hl("wall_run_head_on_jump_speed", FAINT), 2.0 if is_focus("wall_run_head_on_jump_speed") else 1.0, true)
	text(jump[mini(20, jump.size() - 1)] + Vector2(6.0, -8.0), "jump back %s m/s" % num(f("wall_run_head_on_jump_speed")), hl("wall_run_head_on_jump_speed", DIM))
	var path: PackedVector2Array = jump if is_focus("wall_run_head_on_jump_speed") else slide
	player_side(path[clampi(int(phase(path.size() * DT + 0.6) / DT), 0, path.size() - 1)])


func _rise() -> void:
	ppm = BODY
	origin = Vector2(40.0, 220.0)
	caption = "Profile, wall on the left: rising into it"
	draw_rect(Rect2(0.0, 0.0, origin.x, size.y), Color(INK, 0.2))
	ground()
	var limit: float = f("wall_run_max_rise_speed")
	var speeds: Array[float] = [limit * 0.6, limit * 1.5]
	for i: int in 2:
		var x: float = 2.0 + i * 7.0
		var rise: float = speeds[i]
		var latches: bool = rise <= limit
		var feet: Vector2 = w(x, 4.0)
		arrow(feet + Vector2(0.0, -14.0), feet + Vector2(0.0, -14.0 - rise * 0.25 * ppm), PATH if latches else ENEMY, 2.0)
		player_side(feet)
		text(feet + Vector2(0.0, 30.0), "%s m/s up" % num(rise), INK, HORIZONTAL_ALIGNMENT_CENTER)
		text(feet + Vector2(0.0, 44.0), "latches" if latches else "slides past", PATH if latches else ENEMY, HORIZONTAL_ALIGNMENT_CENTER)
	text(Vector2(size.x - 10.0, 34.0), "latch only below %s m/s up" % num(limit), ACCENT, HORIZONTAL_ALIGNMENT_RIGHT)
