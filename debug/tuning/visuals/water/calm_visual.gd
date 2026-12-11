extends TuningVisual
## Debug: the share of the wave height kept at each distance from the island's cliffs (shore.gdshaderinc): damped to
## `shore_calm_level` at the cliffs, full by `shore_calm_reach`, then calming to flat water between `calm_begin` and
## `calm_end`. The cliff is on the left; the sea below is drawn with that share of a moving wave (height not to scale).

const GRAPH := Rect2(40.0, 40.0, 300.0, 100.0)


static func covers() -> Dictionary:
	return {"WaterStats": ["calm_begin", "calm_end", "shore_calm_reach", "shore_calm_level"]}


func setup() -> void:
	ppm = VAST
	origin = Vector2(GRAPH.position.x, 200.0)
	caption = "Wave height kept by distance from the cliffs"


func paint() -> void:
	var reach: float = GRAPH.size.x / ppm
	graph_frame(GRAPH, reach, 1.0, "m", "share")
	var points := PackedVector2Array()
	for i: int in 151:
		var d: float = reach * i / 150.0
		points.append(graph_pt(GRAPH, reach, 1.0, d, _share(d)))
	draw_polyline(points, ACCENT, 2.0, true)
	for marker: String in ["calm_begin", "calm_end", "shore_calm_reach"]:
		var x: float = graph_pt(GRAPH, reach, 1.0, f(marker), 0.0).x
		if x <= GRAPH.end.x:
			dashed(Vector2(x, GRAPH.position.y), Vector2(x, GRAPH.end.y), hl(marker, FAINT))
	# The sea, side on.
	draw_rect(Rect2(0.0, origin.y - 30.0, origin.x, size.y), Color(INK, 0.25))
	var sea := PackedVector2Array()
	var x_px: float = origin.x
	while x_px <= size.x:
		var d: float = (x_px - origin.x) / ppm
		var h: float = sin(x_px * 0.12 - t * 3.0) * 10.0 * _share(d)
		sea.append(Vector2(x_px, origin.y - h))
		x_px += 2.0
	if sea.size() >= 2:
		draw_polyline(sea, PATH, 1.5, true)


## shore.gdshaderinc's share of the wave height `d` metres from the cliffs.
func _share(d: float) -> float:
	var far_calm: float = 1.0 - smoothstep(f("calm_begin"), maxf(f("calm_end"), f("calm_begin") + 0.01), d)
	var shore_calm: float = lerpf(f("shore_calm_level"), 1.0, smoothstep(0.0, maxf(f("shore_calm_reach"), 0.01), d))
	return far_calm * shore_calm
