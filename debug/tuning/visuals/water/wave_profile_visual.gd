extends TuningVisual
## Debug: a cut through the sea along the first wave's direction, with the player standing on it for scale. The surface
## is the waves.gdshaderinc sum (count, heights, lengths, falloffs, speed), sampled at every `quad_size` like the mesh,
## and each column is shaded like shading.gdshaderinc with the moon to the right: the light in `ramp_steps` steps
## (`ramp_contrast` from flat water), crests lighter and troughs darker (`crest_tint`), facets flat or smooth
## (`facet_amount`).

const GRAVITY := 9.81


static func covers() -> Dictionary:
	return {"WaterStats": ["quad_size", "wave_count", "wave_height", "wavelength", "wavelength_falloff", "height_falloff", "wave_speed",
		"deep_color", "shallow_color", "ramp_steps", "ramp_contrast", "crest_tint", "light_strength", "facet_amount"]}


func setup() -> void:
	ppm = BODY
	origin = Vector2(0.0, 140.0)
	caption = "A cut through the waves, moon to the right"


func paint() -> void:
	draw_rect(Rect2(Vector2.ZERO, size), col("deep_color").darkened(0.6))
	var quad: float = maxf(f("quad_size"), 0.25)
	var span: float = size.x / ppm
	var total_height: float = 0.0
	var amp: float = f("wave_height")
	for i: int in int(f("wave_count")):
		total_height += amp
		amp *= f("height_falloff")
	var el: float = deg_to_rad(fo("NightStats", "moon_elevation"))
	var to_moon := Vector2(cos(el), sin(el))
	var x: float = 0.0
	while x < size.x:
		var m: float = x / ppm
		var a: float = floorf(m / quad) * quad
		var b: float = a + quad
		var ha: float = _height(a)
		var hb: float = _height(b)
		var facet_slope: float = (hb - ha) / quad
		var smooth_slope: float = _slope(m)
		var slope: float = lerpf(smooth_slope, facet_slope, f("facet_amount"))
		var normal := Vector2(-slope, 1.0).normalized()
		var h: float = lerpf(ha, hb, (m - a) / quad)
		var facet_mid: float = (ha + hb) * 0.5
		var color: Color = _shade(normal.dot(to_moon), sin(el), facet_mid / maxf(total_height, 0.001))
		var top: Vector2 = w(m, h)
		draw_line(top, Vector2(top.x, size.y), color, 1.0)
		x += 1.0
	# Vertices of the mesh.
	if is_focus("quad_size"):
		var v: float = 0.0
		while v <= span:
			draw_circle(w(v, _height(v)), 2.0, ACCENT)
			v += quad
	dashed(w(0.0, 0.0), w(span, 0.0), FAINT)
	var stand: float = span * 0.3
	player_side(w(stand, _height(stand)))
	text(Vector2(size.x - 10.0, 34.0), "crest to trough up to %s m" % num(total_height * 2.0), hl("wave_height", DIM), HORIZONTAL_ALIGNMENT_RIGHT)


## waves.gdshaderinc's wave_sum height along the cut.
func _height(m: float) -> float:
	return _sum(m).x


func _slope(m: float) -> float:
	return _sum(m).y


func _sum(m: float) -> Vector2:
	var result := Vector2.ZERO
	var amplitude: float = f("wave_height")
	var length_m: float = f("wavelength")
	var spread: float = deg_to_rad(f("direction_spread"))
	for i: int in int(f("wave_count")):
		var side: float = 1.0 if i % 2 == 0 else -1.0
		var off: float = spread * side * floori((i + 1) / 2.0)
		var k: float = TAU / maxf(length_m, 0.01)
		var omega: float = sqrt(GRAVITY * k) * f("wave_speed")
		var along: float = cos(off)
		var wave_phase: float = k * along * m - omega * t + i * 1.7
		result.x += amplitude * sin(wave_phase)
		result.y += amplitude * k * along * cos(wave_phase)
		amplitude *= f("height_falloff")
		length_m *= f("wavelength_falloff")
	return result


## shading.gdshaderinc's light ramp and crest tone.
func _shade(n_dot_l: float, flat_n_dot_l: float, height: float) -> Color:
	var steps: float = float(maxi(int(f("ramp_steps")), 2))
	var shade: float = clampf(0.5 + (n_dot_l - flat_n_dot_l) * f("ramp_contrast"), 0.0, 1.0)
	var ramp: float = clampf(floorf(shade * steps) / (steps - 1.0), 0.0, 1.0)
	var band: float = clampf(floorf((clampf(height, -1.0, 1.0) * 0.5 + 0.5) * steps) / (steps - 1.0), 0.0, 1.0)
	var tone: float = 1.0 + f("crest_tint") * (band * 2.0 - 1.0)
	var deep: Color = col("deep_color")
	var shallow: Color = col("shallow_color")
	var lit: Color = deep + shallow * ramp * f("light_strength") * maxf(flat_n_dot_l, 0.2)
	return Color(lit.r * tone, lit.g * tone, lit.b * tone, 1.0)
