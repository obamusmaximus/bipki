extends TuningVisual
## Debug: isometric view of the scanner: the pyramid in front of the view (`scanner_share` of the FOV on both axes,
## `scanner_range` long). Drones drift through it; one inside fills a ring over `scanner_pickup_time` and is then
## tracked (red, with a bar for the `track_time` left), up to `max_tracks` at once. For scouting, the sphere of
## `scout_range` round the player tracks every drone inside it at once, for `scout_track_time`.

const H_FOV := 100.0
const V_FOV := 65.0
const DRONES := 8

var _dwell: Array[float] = []
var _track: Array[float] = []
var _pickup_order: Array[int] = []
var _last_t: float = 0.0


static func covers() -> Dictionary:
	return {"TrackingStats": ["scanner_share", "scanner_range", "scanner_pickup_time", "track_time", "max_tracks", "scout_range", "scout_track_time"]}


func setup() -> void:
	ppm = FAR
	origin = Vector2(40.0, 120.0)
	for i: int in DRONES:
		_dwell.append(0.0)
		_track.append(0.0)


func paint() -> void:
	var scouting: bool = focus_any(["scout_range", "scout_track_time"])
	caption = "Isometric: scouting during the afterburner" if scouting else "Isometric: the scanner ahead of the view"
	var dt: float = clampf(t - _last_t, 0.0, 0.1)
	_last_t = t
	var range_m: float = f("scanner_range")
	var share: float = f("scanner_share")
	var tan_h: float = tan(deg_to_rad(H_FOV * 0.5)) * share
	var tan_v: float = tan(deg_to_rad(V_FOV * 0.5)) * share
	# Ground grid.
	for k: int in range(-4, 5):
		draw_line(iso(_cam(0.0, k * 25.0, -10.0)), iso(_cam(220.0, k * 25.0, -10.0)), GRID)
	for k: int in 10:
		draw_line(iso(_cam(k * 25.0, -100.0, -10.0)), iso(_cam(k * 25.0, 100.0, -10.0)), GRID)
	if scouting:
		var r: float = f("scout_range")
		var ring_points := PackedVector2Array()
		for k: int in 49:
			var a: float = TAU * k / 48.0
			ring_points.append(iso(_cam(cos(a) * r, sin(a) * r, 0.0)))
		draw_polyline(ring_points, ACCENT, 1.5, true)
		var top := PackedVector2Array()
		for k: int in 49:
			var a: float = TAU * k / 48.0
			top.append(iso(_cam(cos(a) * r, 0.0, sin(a) * r)))
		draw_polyline(top, Color(ACCENT, 0.4), 1.0, true)
	else:
		var color: Color = ACCENT if focus_any(["scanner_share", "scanner_range"]) else PATH
		var far: Array[Vector2] = []
		for c: Vector2 in [Vector2(-1, -1), Vector2(1, -1), Vector2(1, 1), Vector2(-1, 1)]:
			far.append(iso(_cam(range_m, c.x * range_m * tan_h, c.y * range_m * tan_v)))
		for k: int in 4:
			draw_line(origin, far[k], Color(color, 0.6), 1.0, true)
			draw_line(far[k], far[(k + 1) % 4], color, 1.5, true)
	player_top(origin, Vector2.RIGHT)
	# Drones: update dwell and tracks, then draw.
	var tracked: int = 0
	for i: int in DRONES:
		if _track[i] > 0.0:
			tracked += 1
	for i: int in DRONES:
		var p: Vector3 = _drone(i)
		var local: Vector3 = _local(p)
		var inside: bool
		if scouting:
			inside = local.length() <= f("scout_range")
			if inside:
				_track[i] = maxf(_track[i], f("scout_track_time"))
		else:
			inside = local.x > 0.0 and local.x < range_m and absf(local.y) < local.x * tan_h and absf(local.z) < local.x * tan_v
			if inside and (_track[i] > 0.0 or tracked < int(f("max_tracks"))):
				_dwell[i] += dt
				if _dwell[i] >= f("scanner_pickup_time"):
					if _track[i] <= 0.0:
						tracked += 1
					_track[i] = f("track_time")
			else:
				_dwell[i] = 0.0
		_track[i] = maxf(_track[i] - dt, 0.0)
		var at: Vector2 = iso(p)
		draw_line(at, iso(Vector3(p.x, -10.0, p.z)), FAINT, 1.0)
		var is_tracked: bool = _track[i] > 0.0
		drone(at, ENEMY if is_tracked else Color(INK, 0.45), 2.0)
		if not scouting and _dwell[i] > 0.0 and not is_tracked:
			var k: float = clampf(_dwell[i] / maxf(f("scanner_pickup_time"), 0.01), 0.0, 1.0)
			draw_arc(at, 7.0, -PI * 0.5, -PI * 0.5 + TAU * k, 24, hl("scanner_pickup_time", INK), 1.5, true)
		if is_tracked:
			var full: float = f("scout_track_time") if scouting else f("track_time")
			var share_left: float = _track[i] / maxf(full, 0.01)
			draw_rect(Rect2(at + Vector2(-8.0, -10.0), Vector2(16.0 * share_left, 2.0)), hl("track_time", ENEMY) if not scouting else hl("scout_track_time", ENEMY))
	var used: int = 0
	for i: int in DRONES:
		if _track[i] > 0.0:
			used += 1
	text(Vector2(size.x - 10.0, 34.0), "%d tracked%s" % [used, "" if scouting else " of max %d" % int(f("max_tracks"))], hl("max_tracks", DIM), HORIZONTAL_ALIGNMENT_RIGHT)


## A point from view space (forward, right, up), in metres.
func _cam(forward: float, right: float, up: float) -> Vector3:
	return Vector3(forward + right, up, right - forward) * 0.7071


func _local(p: Vector3) -> Vector3:
	return Vector3((p.x - p.z) * 0.7071, (p.x + p.z) * 0.7071, p.y)


func _drone(i: int) -> Vector3:
	var a: float = t * (0.15 + 0.04 * i) + i * 2.1
	var forward: float = 40.0 + fposmod(i * 37.0 + t * 6.0 * (1 + i % 3), 180.0)
	var right: float = sin(a) * 70.0
	var up: float = cos(a * 1.3) * 22.0
	return _cam(forward, right, up)
