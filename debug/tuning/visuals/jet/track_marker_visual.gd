extends TuningVisual
## Debug: the tracking HUD. For the scanner frame: the screen in miniature with the frame at `scanner_share` of it,
## edges bowed by `frame_edge_curve`. For the markers: drones at 25, 70 and 200 m at 1:1 (on a 2560 px wide screen
## with a 100 degree view), each marker `marker_world_size` across but never under `marker_min_px`, with its health bar
## in segments of `health_bar_segment_hp`. The far one's track is ending, so it blinks.

const SCREEN_WIDTH := 2560.0
const H_FOV := 100.0
const DISTANCES: Array[float] = [25.0, 70.0, 200.0]
const HEALTH_LEFT: Array[float] = [1.0, 0.6, 0.3]


static func covers() -> Dictionary:
	return {"TrackingStats": ["frame_color", "frame_width", "frame_edge_curve", "marker_color", "marker_width", "marker_world_size",
		"marker_min_px", "marker_blink_time", "marker_blink_rate", "health_bar_segment_hp", "health_bar_color", "health_bar_empty_color",
		"health_bar_height", "health_bar_gap", "health_bar_offset", "health_bar_min_width"]}


func paint() -> void:
	if prop.begins_with("frame"):
		_frame()
	else:
		_markers()


func _frame() -> void:
	units = Units.NONE
	caption = "The screen in miniature, scanner frame inside"
	var view := Rect2(20.0, 30.0, 320.0, 180.0)
	draw_rect(view, Color(0.0, 0.0, 0.0, 0.35))
	draw_rect(view, FAINT, false, 1.0)
	var share: float = fo("TrackingStats", "scanner_share")
	var half: Vector2 = view.size * 0.5 * share
	var center: Vector2 = view.get_center()
	var bow: float = f("frame_edge_curve") * half.y * 2.0
	var corners: Array[Vector2] = [center + Vector2(-half.x, -half.y), center + Vector2(half.x, -half.y), center + Vector2(half.x, half.y), center + Vector2(-half.x, half.y)]
	for k: int in 4:
		var a: Vector2 = corners[k]
		var b: Vector2 = corners[(k + 1) % 4]
		var outward: Vector2 = ((a + b) * 0.5 - center).normalized()
		var points := PackedVector2Array()
		for i: int in 17:
			var s: float = i / 16.0
			points.append(a.lerp(b, s) + outward * bow * 4.0 * s * (1.0 - s))
		draw_polyline(points, col("frame_color"), f("frame_width"), true)
	draw_circle(center, 2.0, INK)


func _markers() -> void:
	units = Units.PIXELS
	caption = "Track markers at 25, 70 and 200 m"
	var focal: float = SCREEN_WIDTH * 0.5 / tan(deg_to_rad(H_FOV * 0.5))
	var max_health: float = fo("DroneStats", "max_health")
	var segment_hp: float = maxf(f("health_bar_segment_hp"), 1.0)
	var segments: int = maxi(1, ceili(max_health / segment_hp))
	for i: int in DISTANCES.size():
		var center := Vector2(70.0 + i * 115.0, 140.0 + sin(t * 0.8 + i) * 6.0)
		var marker_px: float = maxf(f("marker_world_size") * focal / DISTANCES[i], f("marker_min_px"))
		var drone_px: float = maxf(1.0 * focal / DISTANCES[i], 2.0)
		draw_colored_polygon(PackedVector2Array([center + Vector2(0, -drone_px * 0.5), center + Vector2(drone_px * 0.5, 0), center + Vector2(0, drone_px * 0.5), center + Vector2(-drone_px * 0.5, 0)]), Color(ENEMY, 0.6))
		# The last one's track is ending: it blinks.
		var visible_now: bool = true
		if i == DISTANCES.size() - 1:
			var blink_window: float = f("marker_blink_time")
			var left: float = blink_window - phase(blink_window + 1.0)
			if left > 0.0:
				visible_now = fmod(left * f("marker_blink_rate"), 1.0) > 0.5
		if visible_now:
			var rect := Rect2(center - Vector2.ONE * marker_px * 0.5, Vector2.ONE * marker_px)
			draw_rect(rect, col("marker_color"), false, f("marker_width"))
			_health_bar(rect, segments, HEALTH_LEFT[i])
		text(center + Vector2(0.0, 70.0), "%s m" % num(DISTANCES[i]), DIM, HORIZONTAL_ALIGNMENT_CENTER, 10)
	text(Vector2(size.x - 10.0, 34.0), "%s hp = %d segments" % [num(max_health), segments], hl("health_bar_segment_hp", DIM), HORIZONTAL_ALIGNMENT_RIGHT)


func _health_bar(marker: Rect2, segments: int, left: float) -> void:
	var width: float = maxf(marker.size.x, f("health_bar_min_width"))
	var height: float = f("health_bar_height")
	var gap: float = f("health_bar_gap")
	var x0: float = marker.get_center().x - width * 0.5
	var y: float = marker.position.y - f("health_bar_offset") - height
	var seg_w: float = (width - gap * (segments - 1)) / segments
	for s: int in segments:
		var filled: bool = (s + 0.5) / segments <= left
		draw_rect(Rect2(x0 + s * (seg_w + gap), y, seg_w, height), col("health_bar_color") if filled else col("health_bar_empty_color"))
