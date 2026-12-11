extends TuningVisual
## Debug: the whole screen in miniature (2560 x 1440 shrunk to fit), with the HUD's corner and edge panels placed by
## `edge_margin` and sized by `hud_scale`, then bent by the visor (`visor_curve_x`, `visor_curve_y`) with the same
## forward map as visor.gdshader. The grid is the flat HUD plane, so the bend reads. A dot slides across it.

const SCREEN := Vector2(2560.0, 1440.0)
const VIEW := Rect2(14.0, 30.0, 332.0, 186.75)
## Panel sizes at HUD scale 1 (px): corners and edge midpoints.
const PANEL := Vector2(280.0, 150.0)
const EDGE_PANEL := Vector2(220.0, 60.0)


static func covers() -> Dictionary:
	return {"HudStats": ["hud_scale", "edge_margin", "visor_curve_x", "visor_curve_y"]}


func setup() -> void:
	units = Units.NONE
	caption = "The screen, HUD panels bent by the visor"


func paint() -> void:
	draw_rect(VIEW, Color(0.0, 0.0, 0.0, 0.35))
	draw_rect(VIEW, FAINT, false, 1.0)
	var grid_color: Color = Color(ACCENT, 0.35) if prop.begins_with("visor") else GRID
	for i: int in 17:
		var u: float = -1.0 + 2.0 * i / 16.0
		_warped_line(Vector2(u, -1.0), Vector2(u, 1.0), grid_color, 1.0)
	for i: int in 11:
		var v: float = -1.0 + 2.0 * i / 10.0
		_warped_line(Vector2(-1.0, v), Vector2(1.0, v), grid_color, 1.0)
	var hud_scale: float = f("hud_scale")
	var margin: float = f("edge_margin")
	var color: Color = ACCENT if focus_any(["hud_scale", "edge_margin"]) else INK
	for corner: Vector2 in [Vector2(-1, -1), Vector2(1, -1), Vector2(-1, 1), Vector2(1, 1)]:
		_panel(corner, PANEL * hud_scale, margin, color)
	for edge: Vector2 in [Vector2(0, -1), Vector2(0, 1), Vector2(-1, 0), Vector2(1, 0)]:
		_panel(edge, EDGE_PANEL * hud_scale, margin, Color(color, 0.6))
	# The centre group stays flat.
	draw_circle(VIEW.get_center(), 2.0, INK)
	var slide := Vector2(sin(t * 0.6), sin(t * 0.37) * 0.8)
	draw_circle(_to_view(_warp(slide)), 3.0, PATH)
	text(Vector2(size.x - 10.0, size.y - 6.0), "x %s°  y %s°  scale %s" % [num(f("visor_curve_x")), num(f("visor_curve_y")), num(hud_scale)], DIM, HORIZONTAL_ALIGNMENT_RIGHT, 10)


## A panel anchored at `anchor` (-1, 0 or 1 per axis), `margin` px in from the edges.
func _panel(anchor: Vector2, panel: Vector2, margin: float, color: Color) -> void:
	var half_screen: Vector2 = SCREEN * 0.5
	var center: Vector2 = anchor * (half_screen - Vector2(margin, margin) - panel * 0.5 * anchor.abs())
	var a: Vector2 = (center - panel * 0.5) / half_screen
	var b: Vector2 = (center + panel * 0.5) / half_screen
	_warped_line(Vector2(a.x, a.y), Vector2(b.x, a.y), color, 1.5)
	_warped_line(Vector2(b.x, a.y), Vector2(b.x, b.y), color, 1.5)
	_warped_line(Vector2(b.x, b.y), Vector2(a.x, b.y), color, 1.5)
	_warped_line(Vector2(a.x, b.y), Vector2(a.x, a.y), color, 1.5)


func _warped_line(from: Vector2, to: Vector2, color: Color, width: float) -> void:
	var points := PackedVector2Array()
	for i: int in 17:
		points.append(_to_view(_warp(from.lerp(to, i / 16.0))))
	draw_polyline(points, color, width, true)


## visor.gdshader's forward map, flat HUD (-1..1) to screen (-1..1).
func _warp(hud: Vector2) -> Vector2:
	var ax: float = deg_to_rad(f("visor_curve_x"))
	var ay: float = deg_to_rad(f("visor_curve_y"))
	var x: float = hud.x
	var y: float = hud.y
	if ax > 0.0001:
		x = tan(hud.x * ax) / tan(ax)
	if ay > 0.0001:
		y = tan(hud.y * ay) / tan(ay)
	x *= cos(ay) / cos(hud.y * ay)
	y *= cos(ax) / cos(hud.x * ax)
	return Vector2(x, y)


func _to_view(screen: Vector2) -> Vector2:
	return VIEW.get_center() + screen * VIEW.size * 0.5
