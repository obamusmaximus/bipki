extends TuningVisual
## Debug: top-down patch of the arena floor around the crossing of the central scale bars (at 50 m), drifting slowly:
## bold and thin bars at their spacings and widths (never under a pixel), the notches every metre, thin-bar step and
## bold-bar step with their labels, and the cleared band beside the central bars.

const CENTRAL := 50.0


static func covers() -> Dictionary:
	return {"ArenaStats": ["major_spacing", "minor_spacing", "bar_color", "major_width", "minor_width", "central_width", "notch_width",
		"notch_width_mid", "notch_width_long", "notch_length", "notch_length_mid", "notch_length_long", "notch_clear", "clear_band",
		"label_size", "label_size_mid", "label_size_long", "label_color", "wall_color"]}


func setup() -> void:
	ppm = BODY
	caption = "Top-down: the floor where the scale bars cross"


func paint() -> void:
	var drift := Vector2(sin(t * 0.15) * 4.0, cos(t * 0.11) * 3.0)
	var view_center: Vector2 = Vector2(CENTRAL + 6.0, CENTRAL + 4.0) + drift
	origin = size * 0.5 - Vector2(view_center.x, -view_center.y) * ppm
	draw_rect(Rect2(Vector2.ZERO, size), col("wall_color"))
	var bar: Color = col("bar_color")
	var half_view: Vector2 = size * 0.5 / ppm
	var lo: Vector2 = view_center - half_view - Vector2.ONE
	var hi: Vector2 = view_center + half_view + Vector2.ONE
	var clear: float = f("clear_band")
	# Grid bars, left out within the clear band of the central bars.
	for spacing_width: Array in [[f("minor_spacing"), f("minor_width"), false], [f("major_spacing"), f("major_width"), true]]:
		var spacing: float = maxf(spacing_width[0], 0.5)
		var width: float = maxf(spacing_width[1] * ppm, 1.0)
		var v: float = floorf(lo.x / spacing) * spacing
		while v <= hi.x:
			if absf(v - CENTRAL) > 0.01 and (spacing_width[2] or absf(v - CENTRAL) > clear):
				_bar_x(v, lo.y, hi.y, width, bar, clear)
			v += spacing
		v = floorf(lo.y / spacing) * spacing
		while v <= hi.y:
			if absf(v - CENTRAL) > 0.01 and (spacing_width[2] or absf(v - CENTRAL) > clear):
				_bar_y(v, lo.x, hi.x, width, bar, clear)
			v += spacing
	# Central bars.
	var central_px: float = maxf(f("central_width") * ppm, 1.0)
	draw_line(w(CENTRAL, lo.y), w(CENTRAL, hi.y), bar, central_px)
	draw_line(w(lo.x, CENTRAL), w(hi.x, CENTRAL), bar, central_px)
	# Notches and labels along the horizontal central bar.
	var m: float = ceilf(lo.x)
	while m <= hi.x:
		var offset: float = absf(m - CENTRAL)
		if offset >= f("notch_clear"):
			var tier: int = 0
			if absf(fposmod(m, f("major_spacing"))) < 0.01:
				tier = 2
			elif absf(fposmod(m, f("minor_spacing"))) < 0.01:
				tier = 1
			var length: float = [f("notch_length"), f("notch_length_mid"), f("notch_length_long")][tier]
			var width: float = [f("notch_width"), f("notch_width_mid"), f("notch_width_long")][tier]
			var label: float = [f("label_size"), f("label_size_mid"), f("label_size_long")][tier]
			draw_line(w(m, CENTRAL - length), w(m, CENTRAL + length), bar, maxf(width * ppm, 1.0))
			var font_size: int = maxi(int(label * ppm), 4)
			draw_string(_font, w(m, CENTRAL - length - 0.2) + Vector2(-30.0, font_size), str(int(m)), HORIZONTAL_ALIGNMENT_CENTER, 60.0, font_size, col("label_color"))
		m += 1.0
	draw_rect(Rect2(0.0, 0.0, size.x, 22.0), Color(BG, 0.8))


func _bar_x(x: float, y0: float, y1: float, width: float, color: Color, clear: float) -> void:
	# A bar crossing the horizontal central bar is cut out of its clear band.
	if y0 < CENTRAL - clear:
		draw_line(w(x, y0), w(x, minf(y1, CENTRAL - clear)), color, width)
	if y1 > CENTRAL + clear:
		draw_line(w(x, maxf(y0, CENTRAL + clear)), w(x, y1), color, width)


func _bar_y(y: float, x0: float, x1: float, width: float, color: Color, clear: float) -> void:
	if x0 < CENTRAL - clear:
		draw_line(w(x0, y), w(minf(x1, CENTRAL - clear), y), color, width)
	if x1 > CENTRAL + clear:
		draw_line(w(maxf(x0, CENTRAL + clear), y), w(x1, y), color, width)
