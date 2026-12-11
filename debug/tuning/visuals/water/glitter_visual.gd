extends TuningVisual
## Debug: top-down patch of sea seen by a camera 15 m up at the bottom middle, the moon low ahead and a lamp to the left.
## Each facet (one square per half `quad_size`, a triangle) tilts with the waves; it glitters where it mirrors a light into the eye at
## least as closely as `glitter_threshold`, in `glitter_color` at `glitter_strength` for the moon and in the lamp's
## colour (scaled by `lamp_glitter`, fading with distance) for the lamp. A closer threshold narrows the path.

const EYE_HEIGHT := 15.0
const LAMP := Vector3(-25.0, 4.0, 30.0)


static func covers() -> Dictionary:
	return {"WaterStats": ["glitter_color", "glitter_strength", "glitter_threshold", "lamp_glitter"]}


func setup() -> void:
	ppm = NEAR
	origin = Vector2(180.0, 235.0)
	caption = "Top-down: glitter toward the moon (ahead) and a lamp"


func paint() -> void:
	draw_rect(Rect2(Vector2.ZERO, size), col("deep_color"))
	var el: float = deg_to_rad(fo("NightStats", "moon_elevation"))
	var to_moon := Vector3(0.0, sin(el), cos(el)) # Straight ahead (forward is +z here, up the screen).
	var eye := Vector3(0.0, EYE_HEIGHT, 0.0)
	var threshold: float = f("glitter_threshold")
	var step: float = maxf(fo("WaterStats", "quad_size") * 0.5, 1.0)
	var warm: Color = _other_color("NightStats", "warm_color")
	var cell: Vector2 = Vector2.ONE * maxf(step * ppm - 1.0, 2.0)
	var z: float = step * 0.5
	while z < size.y / ppm:
		var x: float = -size.x * 0.5 / ppm
		while x < size.x * 0.5 / ppm:
			var p := Vector3(x, 0.0, z)
			# A facet normal tilted by two moving waves.
			var tilt := Vector2(sin(x * 0.31 + t * 1.3) + 0.6 * sin(z * 0.47 - t * 1.7 + x * 0.2), cos(z * 0.29 - t * 1.1) + 0.6 * sin(x * 0.53 + t * 0.9))
			var normal := Vector3(tilt.x * 0.25, 1.0, tilt.y * 0.25).normalized()
			var to_eye: Vector3 = (eye - p).normalized()
			var at: Vector2 = w(x, z)
			var moon_mirror: float = to_moon.reflect(normal).dot(to_eye)
			if moon_mirror >= threshold:
				draw_rect(Rect2(at - cell * 0.5, cell), Color(col("glitter_color"), clampf(f("glitter_strength") * 0.5, 0.1, 1.0)))
			var to_lamp: Vector3 = (LAMP - p).normalized()
			if to_lamp.reflect(normal).dot(to_eye) >= threshold:
				var falloff: float = 1.0 / (1.0 + (LAMP - p).length_squared() * 0.002)
				draw_rect(Rect2(at - cell * 0.5, cell), Color(warm, clampf(f("lamp_glitter") * 0.15 * falloff, 0.05, 1.0)))
			x += step
		z += step
	draw_circle(w(LAMP.x, LAMP.z), 4.0, warm)
	draw_circle(origin + Vector2(0.0, -4.0), 4.0, INK)
	text(origin + Vector2(10.0, -2.0), "camera, %s m up" % num(EYE_HEIGHT), DIM, HORIZONTAL_ALIGNMENT_LEFT, 10)
	text(Vector2(size.x * 0.5, 30.0), "moon ahead, %s° up" % num(fo("NightStats", "moon_elevation")), DIM, HORIZONTAL_ALIGNMENT_CENTER, 10)


func _other_color(stats_class: String, name: String) -> Color:
	return other(stats_class).get(name) as Color
