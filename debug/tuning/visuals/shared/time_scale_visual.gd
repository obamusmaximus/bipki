extends TuningVisual
## Debug: game time against real time, for everything that bends time: the hit-stop, the throw's bullet time, the
## melee slow motion and the rewind. The dashed diagonal is normal speed; a flatter line is slower, a falling one runs
## backwards. A dot below rolls along at the current game speed, so the slow-down can be felt.

const GRAPH := Rect2(40.0, 34.0, 300.0, 150.0)
const DT := 1.0 / 240.0
const LEAD := 0.3 # Real seconds of normal speed before the event.

enum Mode { HIT_STOP, BULLET_TIME, MELEE, REWIND }

var _mode: Mode = Mode.BULLET_TIME


static func covers() -> Dictionary:
	return {
		"GrappleStats": ["hit_stop_enabled", "hit_stop_scale", "hit_stop_time", "throw_duration", "bullet_time_scale", "bullet_time_ease", "bullet_time_audio_speed"],
		"PlayerStats": ["melee_slowmo_time"],
		"RewindStats": ["slow_seconds", "reverse_seconds", "reverse_ease", "resume_seconds", "rewind_seconds", "snapshot_interval"],
	}


func setup() -> void:
	units = Units.NONE
	if stats is RewindStats:
		_mode = Mode.REWIND
		caption = "Game time over real time: a death, then the rewind"
	elif stats is PlayerStats:
		_mode = Mode.MELEE
		caption = "Game time over real time: a melee hit's slow motion"
	elif prop.begins_with("hit_stop"):
		_mode = Mode.HIT_STOP
		caption = "Game time over real time: the hook bites"
	else:
		caption = "Game time over real time: a full throw"


func paint() -> void:
	var curve: PackedVector2Array = _curve() # x: real s, y: game s
	var x_max: float = curve[curve.size() - 1].x
	var y_min: float = 0.0
	var y_max: float = 0.0
	for p: Vector2 in curve:
		y_min = minf(y_min, p.y)
		y_max = maxf(y_max, p.y)
	y_max = maxf(y_max, x_max * 0.4)
	var span: float = y_max - y_min
	graph_frame(GRAPH, x_max, span, "s real", "s game")
	var to_px := func(p: Vector2) -> Vector2:
		return graph_pt(GRAPH, x_max, span, p.x, p.y - y_min)
	dashed(to_px.call(Vector2(0.0, 0.0)), to_px.call(Vector2(minf(x_max, y_max), minf(x_max, y_max))), FAINT)
	var line := PackedVector2Array()
	for p: Vector2 in curve:
		line.append(to_px.call(p))
	draw_polyline(line, ACCENT, 2.0, true)
	if _mode == Mode.REWIND:
		# Snapshots along the game clock: the rewind lands on one of these.
		var interval: float = maxf(f("snapshot_interval"), 0.02)
		var tick: float = 0.0
		while tick <= y_max:
			var at: Vector2 = to_px.call(Vector2(0.0, tick))
			draw_line(at, at + Vector2(5.0, 0.0), hl("snapshot_interval", DIM), 1.0)
			tick += interval
	# Now: a cursor and the rolling dot.
	var now: float = phase(x_max + 0.4)
	var index: int = clampi(int(now / (x_max / (curve.size() - 1))), 0, curve.size() - 1)
	var here: Vector2 = curve[index]
	var next: Vector2 = curve[mini(index + 1, curve.size() - 1)]
	var speed: float = (next.y - here.y) / maxf(next.x - here.x, 0.0001)
	draw_circle(to_px.call(here), 3.0, INK)
	var lane_y: float = GRAPH.end.y + 34.0
	draw_line(Vector2(GRAPH.position.x, lane_y), Vector2(GRAPH.end.x, lane_y), FAINT, 1.0)
	var roll: float = fposmod(here.y - y_min, 2.0) / 2.0
	draw_circle(Vector2(GRAPH.position.x + roll * GRAPH.size.x, lane_y), 5.0, PATH)
	text(Vector2(GRAPH.end.x, lane_y - 8.0), "game speed %s" % num(speed), INK, HORIZONTAL_ALIGNMENT_RIGHT, 10)
	if _mode == Mode.BULLET_TIME and is_focus("bullet_time_audio_speed"):
		var depth: float = clampf((1.0 - speed) / maxf(1.0 - f("bullet_time_scale"), 0.01), 0.0, 1.0)
		text(Vector2(GRAPH.position.x, lane_y - 8.0), "audio at %s speed" % num(lerpf(1.0, f("bullet_time_audio_speed"), depth)), ACCENT, HORIZONTAL_ALIGNMENT_LEFT, 10)
	if _mode == Mode.HIT_STOP and not on("hit_stop_enabled"):
		text(GRAPH.get_center(), "hit-stop off", ACCENT, HORIZONTAL_ALIGNMENT_CENTER, 14)


## Game seconds at each real-time sample.
func _curve() -> PackedVector2Array:
	match _mode:
		Mode.HIT_STOP:
			var hold: float = f("hit_stop_time") if on("hit_stop_enabled") else 0.0
			var total: float = LEAD * 2.0 + hold
			return _integrate(total, func(x: float) -> float:
				return f("hit_stop_scale") if x >= LEAD and x < LEAD + hold else 1.0)
		Mode.BULLET_TIME, Mode.MELEE:
			var grapple: Resource = other("GrappleStats")
			var low: float = float(grapple.get("bullet_time_scale"))
			var ease_s: float = maxf(float(grapple.get("bullet_time_ease")), 0.01)
			var hold: float = f("throw_duration") if _mode == Mode.BULLET_TIME else f("melee_slowmo_time")
			var total: float = LEAD * 2.0 + hold + ease_s
			return _integrate(total, func(x: float) -> float:
				var into: float = x - LEAD
				if into < 0.0:
					return 1.0
				if into < hold:
					return maxf(1.0 - (1.0 - low) * into / ease_s, low)
				return minf(low + (1.0 - low) * (into - hold) / ease_s, 1.0))
	return _rewind()


func _integrate(total: float, scale_at: Callable) -> PackedVector2Array:
	var points := PackedVector2Array()
	var game: float = 0.0
	var x: float = 0.0
	while x <= total:
		points.append(Vector2(x, game))
		game += float(scale_at.call(x)) * DT
		x += DT
	return points


func _rewind() -> PackedVector2Array:
	var points := PackedVector2Array()
	var game: float = 0.0
	var x: float = 0.0
	var slow: float = f("slow_seconds")
	var back: float = maxf(f("reverse_seconds"), 0.01)
	var resume: float = f("resume_seconds")
	var lead: float = 1.0
	while x < lead:
		points.append(Vector2(x, game))
		game += DT
		x += DT
	var u: float = 0.0
	while slow > 0.0 and u < 1.0:
		u = (x - lead) / slow
		points.append(Vector2(x, game))
		game += lerpf(1.0, 0.0, smoothstep(0.0, 1.0, u)) * DT
		x += DT
	var top: float = game
	var start: float = x
	while x - start <= back:
		points.append(Vector2(x, top - f("rewind_seconds") * _ease((x - start) / back)))
		x += DT
	game = top - f("rewind_seconds")
	start = x
	while x - start <= resume + 0.5:
		points.append(Vector2(x, game))
		var k: float = clampf((x - start) / resume, 0.0, 1.0) if resume > 0.0 else 1.0
		game += lerpf(0.0, 1.0, smoothstep(0.0, 1.0, k)) * DT
		x += DT
	return points


## RewindSequence._ease.
func _ease(u: float) -> float:
	var p: float = maxf(f("reverse_ease"), 1.0)
	u = clampf(u, 0.0, 1.0)
	if u < 0.5:
		return 0.5 * pow(2.0 * u, p)
	return 1.0 - 0.5 * pow(2.0 - 2.0 * u, p)
