extends TuningVisual
## Debug: top-down strip of sea along the island's cliff (left), shaded like foam.gdshaderinc: the foam band up to
## `foam_width` out with its edge eaten by drifting noise (`foam_raggedness`, `foam_noise_scale`, `foam_speed`), and
## the lines of foam (`band_*`) travelling in from `band_reach`, broken by noise, thinning into the band.

const CELL := 4.0 # px per shaded cell


static func covers() -> Dictionary:
	return {"WaterStats": ["foam_color", "foam_width", "foam_raggedness", "foam_noise_scale", "foam_speed", "foam_glow",
		"band_spacing", "band_speed", "band_width", "band_reach", "band_breakup"]}


func setup() -> void:
	ppm = NEAR
	origin = Vector2(30.0, 0.0)
	caption = "Top-down: the shore, cliff on the left"


func paint() -> void:
	var deep: Color = col("deep_color")
	var foam: Color = col("foam_color")
	draw_rect(Rect2(Vector2.ZERO, size), deep)
	draw_rect(Rect2(0.0, 0.0, origin.x, size.y), Color(0.25, 0.27, 0.3))
	var y: float = 0.0
	while y < size.y:
		var x: float = origin.x
		while x < size.x:
			var p := Vector2((x - origin.x) / ppm, y / ppm)
			var amount: float = maxf(_foam(p, p.x), _bands(p, p.x))
			if amount > 0.0:
				draw_rect(Rect2(x, y, CELL, CELL), Color(foam, amount))
			x += CELL
		y += CELL
	for marker: Array in [["foam_width", f("foam_width")], ["band_reach", f("band_reach")]]:
		var mx: float = origin.x + float(marker[1]) * ppm
		if is_focus(marker[0]):
			dashed(Vector2(mx, 20.0), Vector2(mx, size.y), ACCENT)
	text(Vector2(size.x - 10.0, 34.0), "lines every %s m, moving in at %s m/s" % [num(f("band_spacing")), num(f("band_speed"))], DIM, HORIZONTAL_ALIGNMENT_RIGHT)


func _foam(p: Vector2, distance_m: float) -> float:
	var shore: float = 1.0 - distance_m / maxf(f("foam_width"), 0.01)
	if shore <= 0.0:
		return 0.0
	var scale_m: float = maxf(f("foam_noise_scale"), 0.01)
	var q: Vector2 = p / scale_m
	var drift: float = t * f("foam_speed") / scale_m
	var n: float = 0.65 * _noise(q + Vector2(drift, 0.3 * drift)) + 0.35 * _noise(q * 2.3 - Vector2(0.4 * drift, drift))
	return 1.0 if shore - f("foam_raggedness") * n > 0.0 else 0.0


func _bands(p: Vector2, distance_m: float) -> float:
	var reach: float = f("band_reach")
	if distance_m <= 0.0 or distance_m >= reach:
		return 0.0
	var spacing: float = maxf(f("band_spacing"), 0.1)
	var behind: float = fposmod((distance_m + t * f("band_speed")) / spacing, 1.0) * spacing
	var fade_in: float = smoothstep(reach, reach * 0.6, distance_m)
	var thin_out: float = smoothstep(f("foam_width") * 0.5, f("foam_width") * 1.5, distance_m)
	var width: float = f("band_width") * fade_in * thin_out
	if behind > width:
		return 0.0
	var n: float = _noise(p / maxf(f("foam_noise_scale"), 0.01) * 0.7 + Vector2(13.0, 7.0) + Vector2.ONE * t * 0.05)
	return 1.0 if n >= f("band_breakup") else 0.0


## foam.gdshaderinc's value noise.
func _noise(p: Vector2) -> float:
	var i: Vector2 = p.floor()
	var fr: Vector2 = p - i
	fr = fr * fr * (Vector2(3.0, 3.0) - 2.0 * fr)
	var a: float = _hash(i)
	var b: float = _hash(i + Vector2(1.0, 0.0))
	var c: float = _hash(i + Vector2(0.0, 1.0))
	var d: float = _hash(i + Vector2(1.0, 1.0))
	return lerpf(lerpf(a, b, fr.x), lerpf(c, d, fr.x), fr.y)


func _hash(p: Vector2) -> float:
	return fposmod(sin(p.x * 127.1 + p.y * 311.7) * 43758.5453, 1.0)
