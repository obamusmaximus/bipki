extends TuningVisual
## Debug: speed over a wall run. A slow latch accelerates up to `wall_run_accel_max_speed`; a fast latch keeps its
## speed until `wall_run_compress_delay`, then the compressor brings it down to `wall_run_max_speed`.

const DT := 1.0 / 60.0
const SECONDS := 8.0
const GRAPH := Rect2(40.0, 34.0, 300.0, 168.0)


static func covers() -> Dictionary:
	return {"PlayerStats": ["wall_run_min_speed", "wall_run_end_speed", "wall_run_max_speed", "wall_run_compress_delay",
		"wall_run_compress_rate", "wall_run_accel", "wall_run_accel_max_speed"]}


func setup() -> void:
	units = Units.NONE
	caption = "Horizontal speed along the wall"


func paint() -> void:
	var fast_start: float = f("wall_run_max_speed") * 1.4
	var top: float = maxf(fast_start, f("wall_run_accel_max_speed")) * 1.1
	graph_frame(GRAPH, SECONDS, top, "s", "m/s")
	graph_level(GRAPH, top, f("wall_run_max_speed"), "max %s" % num(f("wall_run_max_speed")), hl("wall_run_max_speed", DIM))
	graph_level(GRAPH, top, f("wall_run_accel_max_speed"), "accel to %s" % num(f("wall_run_accel_max_speed")), hl("wall_run_accel_max_speed", DIM))
	graph_level(GRAPH, top, f("wall_run_min_speed"), "latch %s" % num(f("wall_run_min_speed")), hl("wall_run_min_speed", DIM))
	graph_level(GRAPH, top, f("wall_run_end_speed"), "ends %s" % num(f("wall_run_end_speed")), hl("wall_run_end_speed", DIM))
	var delay_x: float = graph_pt(GRAPH, SECONDS, top, f("wall_run_compress_delay"), 0.0).x
	draw_rect(Rect2(GRAPH.position.x, GRAPH.position.y, delay_x - GRAPH.position.x, GRAPH.size.y), Color(hl("wall_run_compress_delay", DIM), 0.1))
	var slow_color: Color = ACCENT if focus_any(["wall_run_accel", "wall_run_accel_max_speed", "wall_run_min_speed"]) else PATH
	var fast_color: Color = ACCENT if focus_any(["wall_run_compress_rate", "wall_run_compress_delay", "wall_run_max_speed"]) else PATH
	_run(f("wall_run_min_speed"), top, slow_color)
	_run(fast_start, top, Color(fast_color, 0.8))
	var x: float = graph_pt(GRAPH, SECONDS, 1.0, phase(SECONDS + 1.0), 0.0).x
	if x <= GRAPH.end.x:
		draw_line(Vector2(x, GRAPH.position.y), Vector2(x, GRAPH.end.y), Color(INK, 0.25), 1.0)


func _run(start: float, top: float, color: Color) -> void:
	var speed: float = start
	var points := PackedVector2Array()
	var time: float = 0.0
	while time <= SECONDS:
		points.append(graph_pt(GRAPH, SECONDS, top, time, speed))
		if speed < f("wall_run_accel_max_speed"):
			speed = minf(speed + f("wall_run_accel") * DT, f("wall_run_accel_max_speed"))
		if time >= f("wall_run_compress_delay") and speed > f("wall_run_max_speed"):
			speed = maxf(speed - f("wall_run_compress_rate") * DT, f("wall_run_max_speed"))
		time += DT
	draw_polyline(points, color, 2.0, true)
