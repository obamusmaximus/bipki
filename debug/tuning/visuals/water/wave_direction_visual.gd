extends TuningVisual
## Debug: top-down crests of the summed waves. The first wave travels toward `wave_direction` (compass degrees, north
## up); each next one is turned `direction_spread` further, alternating sides. Each wave's crest lines move with it,
## drawn fainter the lower it is; the arrows show the directions.

const GRAVITY := 9.81


static func covers() -> Dictionary:
	return {"WaterStats": ["wave_direction", "direction_spread"]}


func setup() -> void:
	ppm = NEAR
	origin = Vector2(180.0, 130.0)
	caption = "Top-down: each wave's crests and heading (north up)"


func paint() -> void:
	draw_rect(Rect2(Vector2.ZERO, size), col("deep_color").darkened(0.5))
	var amplitude: float = 1.0
	var length_m: float = f("wavelength")
	var base: float = deg_to_rad(f("wave_direction"))
	var spread: float = deg_to_rad(f("direction_spread"))
	for i: int in int(f("wave_count")):
		var side: float = 1.0 if i % 2 == 0 else -1.0
		var angle: float = base + spread * side * floori((i + 1) / 2.0)
		var dir := Vector2(sin(angle), -cos(angle)) # Screen: x right, y down; north is up.
		var k: float = TAU / maxf(length_m, 0.01)
		var speed: float = sqrt(GRAVITY / k) * f("wave_speed")
		var color := Color(ACCENT if i == 0 else PATH, 0.15 + 0.6 * amplitude)
		# Crest lines: perpendicular to dir, spaced by the wavelength, moving along dir.
		var across: Vector2 = dir.orthogonal()
		var shift: float = fposmod(speed * t, length_m)
		var n: int = -12
		while n <= 12:
			var d: float = (n * length_m + shift) * ppm
			if absf(d) < 260.0:
				var center: Vector2 = origin + dir * d
				draw_line(center - across * 260.0, center + across * 260.0, color, 1.0, true)
			n += 1
		arrow(origin, origin + dir * (40.0 + 30.0 * amplitude), Color(color, 1.0), 2.0)
		amplitude *= f("height_falloff")
		length_m *= f("wavelength_falloff")
	draw_circle(origin, 3.0, INK)
	text(Vector2(origin.x, 30.0), "N", DIM, HORIZONTAL_ALIGNMENT_CENTER)
