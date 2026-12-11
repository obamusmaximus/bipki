extends TuningVisual
## Debug: speed over time for the drags that shape top speed. Soft speed limit: a long fall pushing up into it and a
## reel boost above it settling back. Air drag: a coast with nothing pushing. Afterburner: a surge held forward
## until it lights, then climbing to its level-off speed.

const DT := 1.0 / 60.0
const GRAPH := Rect2(40.0, 34.0, 300.0, 168.0)
const FALL_ACCEL := 25.0


static func covers() -> Dictionary:
	return {
		"PlayerStats": ["air_drag", "soft_speed_limit_enabled", "soft_speed_limit", "soft_speed_limit_strength"],
		"JetStats": ["afterburner_delay", "afterburner_speed", "afterburner_accel"],
	}


func setup() -> void:
	units = Units.NONE
	caption = "Speed over time"


func paint() -> void:
	if stats is JetStats:
		_afterburner()
	elif is_focus("air_drag"):
		_coast()
	else:
		_soft_limit()


func _soft_limit() -> void:
	var limit: float = f("soft_speed_limit")
	var seconds: float = 6.0
	var top: float = limit * 1.7
	graph_frame(GRAPH, seconds, top, "s", "m/s")
	graph_level(GRAPH, top, limit, "limit %s" % num(limit), hl("soft_speed_limit", DIM))
	var fall: float = 0.0
	var boost: float = limit * 1.5
	var fall_points := PackedVector2Array()
	var boost_points := PackedVector2Array()
	var time: float = 0.0
	while time <= seconds:
		fall_points.append(graph_pt(GRAPH, seconds, top, time, fall))
		boost_points.append(graph_pt(GRAPH, seconds, top, time, boost))
		fall = _limit(_drag(fall + FALL_ACCEL * DT))
		boost = _limit(_drag(boost))
		time += DT
	var color: Color = ACCENT if focus_any(["soft_speed_limit_strength", "soft_speed_limit_enabled"]) else PATH
	draw_polyline(fall_points, color, 2.0, true)
	draw_polyline(boost_points, Color(color, 0.6), 1.5, true)
	text(GRAPH.position + Vector2(GRAPH.size.x * 0.55, GRAPH.size.y - 12.0), "falling (+%s m/s²)" % num(FALL_ACCEL), color)
	text(boost_points[8] + Vector2(6.0, -6.0), "boosted above", Color(color, 0.8))
	if not on("soft_speed_limit_enabled"):
		text(GRAPH.get_center(), "limit off", ACCENT, HORIZONTAL_ALIGNMENT_CENTER, 14)
	_cursor(seconds)


func _coast() -> void:
	var seconds: float = 10.0
	var start: float = 40.0
	graph_frame(GRAPH, seconds, start * 1.1, "s", "m/s")
	var v: float = start
	var points := PackedVector2Array()
	var time: float = 0.0
	while time <= seconds:
		points.append(graph_pt(GRAPH, seconds, start * 1.1, time, v))
		v = _drag(v)
		time += DT
	draw_polyline(points, ACCENT, 2.0, true)
	var after: float = start / pow(1.0 + f("air_drag") * DT, 1.0 / DT)
	text(GRAPH.position + Vector2(60.0, 30.0), "coasting from %s m/s: %s m/s after 1 s" % [num(start), num(after)], ACCENT)
	_cursor(seconds)


func _afterburner() -> void:
	var jet: JetStats = stats
	var seconds: float = jet.afterburner_delay + 8.0
	var top: float = maxf(jet.afterburner_speed, jet.surge_speed) * 1.25
	graph_frame(GRAPH, seconds, top, "s", "m/s")
	graph_level(GRAPH, top, jet.afterburner_speed, "levels off %s" % num(jet.afterburner_speed), hl("afterburner_speed", DIM))
	graph_level(GRAPH, top, jet.surge_speed, "surge %s" % num(jet.surge_speed), DIM)
	var delay_x: float = graph_pt(GRAPH, seconds, top, jet.afterburner_delay, 0.0).x
	draw_rect(Rect2(GRAPH.position.x, GRAPH.position.y, delay_x - GRAPH.position.x, GRAPH.size.y), Color(hl("afterburner_delay", DIM), 0.12))
	text(Vector2(GRAPH.position.x + 4.0, GRAPH.end.y - 6.0), "W held %s s" % num(jet.afterburner_delay), hl("afterburner_delay", DIM), HORIZONTAL_ALIGNMENT_LEFT, 10)
	var speed: float = jet.surge_speed
	var points := PackedVector2Array()
	var time: float = 0.0
	while time <= seconds:
		points.append(graph_pt(GRAPH, seconds, top, time, speed))
		if time >= jet.afterburner_delay:
			var level: float = maxf(jet.afterburner_speed, 1.0)
			speed += jet.afterburner_accel * (1.0 - (speed / level) * (speed / level)) * DT
		time += DT
	draw_polyline(points, hl("afterburner_accel", PATH), 2.0, true)
	_cursor(seconds)


## A sweeping time cursor, so the graph reads as something happening.
func _cursor(seconds: float) -> void:
	var x: float = graph_pt(GRAPH, seconds, 1.0, phase(seconds + 1.0), 0.0).x
	if x <= GRAPH.end.x:
		draw_line(Vector2(x, GRAPH.position.y), Vector2(x, GRAPH.end.y), Color(INK, 0.25), 1.0)


func _drag(v: float) -> float:
	var drag: float = f("air_drag")
	return v / (1.0 + drag * DT) if drag > 0.0 else v


## SoftSpeedLimit.apply on a speed.
func _limit(v: float) -> float:
	if not on("soft_speed_limit_enabled"):
		return v
	var limit: float = maxf(f("soft_speed_limit"), 1.0)
	if v <= limit:
		return v
	var strength: float = f("soft_speed_limit_strength") / (pow(SoftSpeedLimit.REFERENCE_RATIO, SoftSpeedLimit.SHARPNESS) - 1.0)
	var drag: float = strength * (pow(v / limit, SoftSpeedLimit.SHARPNESS) - 1.0)
	return maxf(v - drag * DT, limit)
