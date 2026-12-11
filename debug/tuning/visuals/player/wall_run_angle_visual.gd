extends TuningVisual
## Debug: top-down angles of the wall run, with the wall as the vertical bar. Shows, by the tunable in focus: which
## approaches graze into a run and which hit head-on, the look turn that starts a run from a head-on latch, the looks
## that need no W held, the view nudge away from the wall, and the speeds of a jump off and of the press into it.

const RUN_SPEED := 20.0


static func covers() -> Dictionary:
	return {"PlayerStats": ["wall_run_max_approach_degrees", "wall_run_head_on_turn_degrees", "wall_run_no_key_degrees",
		"wall_run_look_nudge_degrees", "wall_run_look_nudge_time", "wall_run_jump_away_speed", "wall_run_stick_speed"]}


func setup() -> void:
	ppm = BODY
	origin = Vector2(150.0, 150.0)
	caption = "Top-down, wall on the left"


func paint() -> void:
	grid(1.0)
	draw_rect(Rect2(origin.x - 6.0, 0.0, 6.0, size.y), INK)
	match prop:
		"wall_run_head_on_turn_degrees":
			_head_on_turn()
		"wall_run_no_key_degrees":
			_no_key()
		"wall_run_look_nudge_degrees", "wall_run_look_nudge_time":
			_nudge()
		"wall_run_jump_away_speed", "wall_run_stick_speed":
			_speeds()
		_:
			_approach()


## Approach angles sweep from along the wall to straight at it.
func _approach() -> void:
	var max_deg: float = f("wall_run_max_approach_degrees")
	# Incoming directions are drawn as rays ending at the contact point.
	var sweep: float = 0.5 - 0.5 * cos(t * 0.9)
	var angle: float = lerpf(5.0, 89.0, sweep)
	var graze: bool = angle <= max_deg
	var into: Vector2 = Vector2(-sin(deg_to_rad(angle)), -cos(deg_to_rad(angle))) # Travel: toward the wall (left) and up.
	var travel_screen := Vector2(into.x, into.y)
	var contact: Vector2 = origin
	# Graze zone: travel within max_deg of the wall direction.
	var limit: float = deg_to_rad(max_deg)
	wedge(contact, 70.0, PI * 0.5, PI * 0.5 - limit, Color(hl("wall_run_max_approach_degrees", PATH), 0.15))
	draw_line(contact, contact + Vector2(sin(limit), cos(limit)) * 70.0, hl("wall_run_max_approach_degrees", PATH), 1.0, true)
	text(contact + Vector2(sin(limit), cos(limit)) * 74.0, "%s°" % num(max_deg), hl("wall_run_max_approach_degrees", PATH))
	arrow(contact - travel_screen * 80.0, contact, INK, 1.5)
	player_top(contact - travel_screen * 80.0 * (1.0 - fmod(t, 1.0)), travel_screen)
	if graze:
		arrow(contact, contact + Vector2(0.0, -60.0), PATH, 2.0)
		text(contact + Vector2(10.0, -50.0), "grazes: wall run", PATH)
	else:
		text(contact + Vector2(10.0, -40.0), "head-on: latch / slide", ENEMY)
	text(contact + Vector2(14.0, 80.0), "incoming at %s° to the wall" % num(angle), DIM)


## Latched head-on, facing the wall; the look turns toward parallel.
func _head_on_turn() -> void:
	var limit: float = f("wall_run_head_on_turn_degrees")
	var at: Vector2 = origin + Vector2(PLAYER_RADIUS * ppm + 1.0, 0.0)
	var sweep: float = 0.5 - 0.5 * cos(t * 1.1)
	var look_deg: float = lerpf(0.0, 90.0, sweep) # 0 = facing the wall, 90 = along it (up).
	var look: Vector2 = Vector2(-cos(deg_to_rad(look_deg)), -sin(deg_to_rad(look_deg)))
	# The run zone: within `limit` of parallel (up the wall).
	wedge(at, 80.0, -PI * 0.5, -PI * 0.5 - deg_to_rad(limit), Color(ACCENT, 0.18))
	draw_line(at, at + Vector2.from_angle(-PI * 0.5 - deg_to_rad(limit)) * 80.0, ACCENT, 1.0, true)
	text(at + Vector2(8.0, -70.0), "%s° from parallel" % num(limit), ACCENT)
	var starts: bool = 90.0 - look_deg <= limit
	arrow(at, at + look * 60.0, PATH if starts else INK, 2.0)
	player_top(at, look)
	text(at + Vector2(12.0, 40.0), "run starts up the wall" if starts else "latched, facing the wall", PATH if starts else DIM)


## Running up the wall; looks turned further than the limit from the travel need no W.
func _no_key() -> void:
	var limit: float = f("wall_run_no_key_degrees")
	var at: Vector2 = origin + Vector2(PLAYER_RADIUS * ppm + 1.0, 30.0)
	arrow(at, at + Vector2(0.0, -70.0), PATH, 2.0)
	text(at + Vector2(6.0, -74.0), "travel", PATH)
	# Free zone: look more than `limit` from travel (up), on both sides.
	var a0: float = -PI * 0.5 + deg_to_rad(limit)
	var a1: float = -PI * 0.5 + TAU - deg_to_rad(limit)
	wedge(at, 70.0, a0, a1, Color(ACCENT, 0.18))
	var look: Vector2 = Vector2.from_angle(-PI * 0.5 + t * 1.2)
	var off: float = rad_to_deg(absf(Vector2.UP.angle_to(look)))
	var free: bool = off > limit
	arrow(at, at + look * 55.0, ACCENT if free else INK, 1.5)
	player_top(at, look)
	text(Vector2(size.x - 10.0, 34.0), "look %s° from travel: %s" % [num(off), "no W needed" if free else "hold W"], ACCENT if free else DIM, HORIZONTAL_ALIGNMENT_RIGHT)


## A run starts: the view turns away from the wall over the nudge time.
func _nudge() -> void:
	var at: Vector2 = origin + Vector2(PLAYER_RADIUS * ppm + 1.0, 40.0)
	var period: float = maxf(f("wall_run_look_nudge_time"), 0.05) + 1.2
	var k: float = clampf(phase(period) / maxf(f("wall_run_look_nudge_time"), 0.001), 0.0, 1.0)
	var eased: float = k * k * (3.0 - 2.0 * k)
	var nudge: float = deg_to_rad(f("wall_run_look_nudge_degrees"))
	var look: Vector2 = Vector2.from_angle(-PI * 0.5 + nudge * eased)
	dashed(at, at + Vector2(0.0, -90.0), DIM)
	wedge(at, 50.0, -PI * 0.5, -PI * 0.5 + nudge, Color(ACCENT, 0.18))
	arrow(at, at + look * 90.0, ACCENT, 2.0)
	player_top(at, look)
	text(at + Vector2(14.0, -60.0), "%s° away over %s s" % [num(f("wall_run_look_nudge_degrees")), num(f("wall_run_look_nudge_time"))], ACCENT)


## Velocity of a jump off the wall (along + away), and the press into it while running.
func _speeds() -> void:
	var at: Vector2 = origin + Vector2(PLAYER_RADIUS * ppm + 1.0, 60.0)
	var px_per_speed: float = 0.25 * ppm # An arrow shows a quarter second of travel.
	arrow(at, at + Vector2(0.0, -RUN_SPEED * px_per_speed), PATH, 1.5)
	text(at + Vector2(-4.0, -RUN_SPEED * px_per_speed - 4.0), "run %s" % num(RUN_SPEED), PATH, HORIZONTAL_ALIGNMENT_RIGHT)
	if is_focus("wall_run_stick_speed"):
		arrow(at, at + Vector2(-f("wall_run_stick_speed") * px_per_speed - 4.0, 0.0), ACCENT, 2.0)
		text(at + Vector2(8.0, 16.0), "presses in at %s m/s" % num(f("wall_run_stick_speed")), ACCENT)
	else:
		var away: float = f("wall_run_jump_away_speed")
		var jump: Vector2 = Vector2(away, -RUN_SPEED) * px_per_speed
		arrow(at, at + Vector2(away * px_per_speed, 0.0), ACCENT, 2.0)
		arrow(at, at + jump, INK, 1.0)
		text(at + Vector2(away * px_per_speed + 4.0, 12.0), "away %s m/s" % num(away), ACCENT)
		text(at + jump + Vector2(4.0, 0.0), "+ up %s m/s" % num(f("wall_run_jump_speed")), DIM)
	player_top(at, Vector2.UP)
	text(Vector2(size.x - 10.0, 34.0), "arrows: a quarter second of travel", DIM, HORIZONTAL_ALIGNMENT_RIGHT)
