extends TuningVisual
## Debug: side view out to 800 m with a tower every 50 m, each tinted toward the horizon colour by the fog at its
## distance: none before `fog_begin`, building along `fog_curve` to `fog_amount` at `fog_end`. The fog's share is
## plotted above. `shadow_distance` marks how far out shadows are drawn.

const STEP := 50.0


static func covers() -> Dictionary:
	return {"NightStats": ["fog_begin", "fog_end", "fog_curve", "fog_amount", "shadow_distance", "ambient_energy"]}


func setup() -> void:
	ppm = VAST
	origin = Vector2(16.0, 210.0)
	caption = "Side view: fog over distance"


func paint() -> void:
	var horizon: Color = col("horizon_color")
	draw_rect(Rect2(Vector2.ZERO, size), horizon.darkened(0.3))
	ground(0.0, Color(INK, 0.4))
	var tower := Color(0.75, 0.8, 0.9).darkened(1.0 - clampf(f("ambient_energy"), 0.1, 1.0))
	var d: float = STEP
	while d * ppm < size.x:
		var amount: float = _fog(d)
		var base: Vector2 = w(d, 0.0)
		draw_rect(Rect2(base + Vector2(-3.0, -40.0), Vector2(6.0, 40.0)), tower.lerp(horizon, amount))
		d += STEP
	player_side(w(0.0, 0.0))
	# The fog curve above.
	var points := PackedVector2Array()
	for i: int in 121:
		var dist: float = (size.x - origin.x) / ppm * i / 120.0
		points.append(Vector2(origin.x + dist * ppm, 100.0 - _fog(dist) * 70.0))
	draw_line(Vector2(origin.x, 100.0), Vector2(size.x, 100.0), FAINT)
	draw_line(Vector2(origin.x, 30.0), Vector2(size.x, 30.0), FAINT)
	draw_polyline(points, ACCENT, 2.0, true)
	for marker: Array in [["fog_begin", "begin"], ["fog_end", "end"], ["shadow_distance", "shadows"]]:
		var x: float = w(f(marker[0]), 0.0).x
		dashed(Vector2(x, 30.0), Vector2(x, origin.y), hl(marker[0], DIM))
		text(Vector2(x + 3.0, 112.0 if marker[0] != "shadow_distance" else 124.0), "%s %s m" % [marker[1], num(f(marker[0]))], hl(marker[0], DIM), HORIZONTAL_ALIGNMENT_LEFT, 10)
	text(Vector2(origin.x + 2.0, 26.0), "fog %s" % num(f("fog_amount")), DIM, HORIZONTAL_ALIGNMENT_LEFT, 10)


func _fog(distance: float) -> float:
	var begin: float = f("fog_begin")
	var end: float = maxf(f("fog_end"), begin + 0.01)
	var k: float = clampf((distance - begin) / (end - begin), 0.0, 1.0)
	return pow(k, maxf(f("fog_curve"), 0.01)) * f("fog_amount")
