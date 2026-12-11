extends TuningVisual
## Debug: the throw's HUD at 1:1 (before HUD scale): the power ring round the crosshair and the time-left ring outside
## it, the release prediction line and its impact marker, filling as a throw is drawn back.


static func covers() -> Dictionary:
	return {"TrajectoryArcStats": ["throw_color", "throw_opacity", "throw_width", "throw_marker_radius", "throw_gauge_radius", "throw_gauge_width"]}


func setup() -> void:
	units = Units.PIXELS
	caption = "The throw's HUD, drawing back over a second"


func paint() -> void:
	var center := Vector2(130.0, 130.0)
	var cycle: float = phase(1.6)
	var power: float = clampf(cycle / 1.2, 0.0, 1.0)
	var left: float = 1.0 - clampf(cycle / 1.4, 0.0, 1.0)
	var radius: float = f("throw_gauge_radius")
	var width: float = f("throw_gauge_width")
	var color: Color = col("throw_color").lerp(Color(1.0, 0.2, 0.1), power)
	draw_arc(center, radius, 0.0, TAU, 64, Color(1.0, 1.0, 1.0, 0.15), width, true)
	if power > 0.005:
		draw_arc(center, radius, -PI * 0.5, -PI * 0.5 + TAU * power, 64, color, width, true)
	if left > 0.005:
		draw_arc(center, radius + width * 1.8, -PI * 0.5, -PI * 0.5 + TAU * left, 64, Color(0.5, 0.85, 1.0, 0.8), width * 0.5, true)
	draw_circle(center, 2.0, INK)
	# The release prediction: a curve from the drone out to an impact.
	var from := Vector2(70.0, 70.0)
	var to: Vector2 = from.lerp(Vector2(330.0, 190.0), 0.4 + 0.6 * power)
	var control: Vector2 = (from + to) * 0.5 + Vector2(0.0, -40.0)
	var points := PackedVector2Array()
	for i: int in 21:
		var s: float = i / 20.0
		points.append(from.lerp(control, s).lerp(control.lerp(to, s), s))
	var line_color := Color(col("throw_color"), f("throw_opacity"))
	draw_polyline(points, line_color, f("throw_width"), true)
	ring(to, f("throw_marker_radius"), line_color, 2.0)
	draw_circle(from, 7.0, ENEMY)
	text(Vector2(size.x - 10.0, 34.0), "power %d%%" % int(power * 100.0), color, HORIZONTAL_ALIGNMENT_RIGHT)
