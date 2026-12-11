extends TuningVisual
## Debug: the speedometer at 1:1 (before HUD scale), drawn like SpeedReadout, with the speed swinging from standing to
## the soft speed limit and back, followed at `speedometer_smoothing`. The crosshair is at the left for the offset.

const PERIOD := 5.0


static func covers() -> Dictionary:
	return {"HudStats": ["speedometer_size", "speedometer_offset_x", "speedometer_offset_y", "speedometer_warn_start", "speedometer_smoothing",
		"speedometer_color", "speedometer_warn_color", "speedometer_max_color", "speedometer_track_color", "speedometer_back_color"]}


func setup() -> void:
	units = Units.PIXELS
	caption = "Speedometer, speed sweeping to the limit"


func paint() -> void:
	var limit: float = maxf(fo("PlayerStats", "soft_speed_limit"), 1.0)
	# The shown speed, smoothed from the true one, simulated up to now.
	var dt: float = 1.0 / 60.0
	var shown: float = 0.0
	var time: float = 0.0
	var now: float = phase(PERIOD)
	var real: float = 0.0
	while time <= now:
		real = limit * (0.5 - 0.5 * cos(TAU * time / PERIOD)) * (1.0 if time < PERIOD * 0.5 or time > PERIOD * 0.6 else 0.6)
		var smoothing: float = f("speedometer_smoothing")
		shown = real if smoothing <= 0.0 else shown + (real - shown) * (1.0 - exp(-smoothing * dt))
		time += dt
	var crosshair := Vector2(60.0, size.y * 0.5)
	draw_circle(crosshair, 2.0, INK)
	ring(crosshair, 6.0, INK)
	var radius: float = f("speedometer_size") * 0.5
	var center: Vector2 = crosshair + Vector2(f("speedometer_offset_x"), f("speedometer_offset_y"))
	if focus_any(["speedometer_offset_x", "speedometer_offset_y"]):
		dashed(crosshair, center, ACCENT)
	var width: float = maxf(radius * 0.16, 3.0)
	var arc_radius: float = radius - width * 0.5
	var ratio: float = shown / limit
	var start: float = SpeedReadout.START_ANGLE
	var sweep: float = SpeedReadout.SWEEP
	draw_circle(center, radius + 2.0, col("speedometer_back_color"))
	draw_arc(center, arc_radius, start, start + sweep, 64, col("speedometer_track_color"), width, true)
	var warn: float = clampf(f("speedometer_warn_start"), 0.0, 1.0)
	if warn < 1.0:
		draw_arc(center, arc_radius, start + sweep * warn, start + sweep, 64, Color(col("speedometer_max_color"), 0.35), width, true)
	var tint: Color = _tint(ratio)
	var filled: float = clampf(ratio, 0.0, 1.0)
	if filled > 0.002:
		draw_arc(center, arc_radius, start, start + sweep * filled, 64, tint, width, true)
		draw_circle(center + Vector2.from_angle(start + sweep * filled) * arc_radius, width * 0.8, Color(1.0, 1.0, 1.0, 0.95))
	var number_size: int = roundi(f("speedometer_size") * 0.34)
	draw_string(_font, Vector2(center.x - radius, center.y + number_size * 0.3), str(roundi(shown)), HORIZONTAL_ALIGNMENT_CENTER, radius * 2.0, number_size, tint.lerp(Color.WHITE, 0.35))
	text(Vector2(size.x - 10.0, 34.0), "true speed %s m/s" % num(real), DIM, HORIZONTAL_ALIGNMENT_RIGHT)


## SpeedReadout._tint.
func _tint(ratio: float) -> Color:
	var warn: float = clampf(f("speedometer_warn_start"), 0.0, 0.99)
	var amount: float = clampf(inverse_lerp(warn, 1.0, ratio), 0.0, 1.0)
	if amount < 0.5:
		return col("speedometer_color").lerp(col("speedometer_warn_color"), amount * 2.0)
	return col("speedometer_warn_color").lerp(col("speedometer_max_color"), (amount - 0.5) * 2.0)
