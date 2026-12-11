extends TuningVisual
## Debug: the minimap at 1:1 (before HUD scale): a small block of buildings projected at `pitch_degrees` and
## `yaw_degrees`, fitted into the panel with `view_padding`, with the player dot circling over it (glow, drop line,
## fading trail) and two enemy dots. Drawn with the live look.

const BUILDINGS: Array[AABB] = [
	AABB(Vector3(-40, 0, -40), Vector3(30, 50, 30)),
	AABB(Vector3(10, 0, -40), Vector3(30, 25, 30)),
	AABB(Vector3(-40, 0, 10), Vector3(30, 30, 30)),
	AABB(Vector3(10, 0, 10), Vector3(30, 70, 30)),
]
const GROUND := AABB(Vector3(-50, 0, -50), Vector3(100, 0, 100))


static func covers() -> Dictionary:
	return {"MinimapStats": ["minimap_visible", "minimap_scale", "minimap_opacity", "background_color", "corner_radius", "pitch_degrees",
		"yaw_degrees", "view_padding", "wire_color", "wire_alpha", "wire_width", "show_ground_outline", "dot_radius", "dot_color",
		"glow_radius", "glow_strength", "show_drop_line", "trail_seconds", "trail_width", "trail_color", "show_enemies",
		"enemy_dot_color", "enemy_dot_radius"]}


func setup() -> void:
	units = Units.PIXELS
	caption = "Minimap over a small block"


func paint() -> void:
	if not on("minimap_visible"):
		text(size * 0.5, "minimap hidden", ACCENT, HORIZONTAL_ALIGNMENT_CENTER, 14)
		return
	var panel: Vector2 = (stats as MinimapStats).panel_size()
	panel = panel.min(size - Vector2(8.0, 8.0))
	var box := Rect2((size - panel) * 0.5, panel)
	var style := StyleBoxFlat.new()
	style.bg_color = col("background_color")
	style.set_corner_radius_all(int(f("corner_radius")))
	draw_style_box(style, box)
	# Fit the projected corners into the box.
	var corners := PackedVector2Array()
	for b: AABB in BUILDINGS:
		for i: int in 8:
			corners.append(_project(b.get_endpoint(i)))
	var bounds := Rect2(corners[0], Vector2.ZERO)
	for c: Vector2 in corners:
		bounds = bounds.expand(c)
	var inner: Rect2 = box.grow(-f("view_padding"))
	var fit: float = minf(inner.size.x / maxf(bounds.size.x, 0.01), inner.size.y / maxf(bounds.size.y, 0.01))
	var offset: Vector2 = inner.get_center() - bounds.get_center() * fit
	var to_px := func(p: Vector3) -> Vector2:
		return _project(p) * fit + offset
	var opacity: float = f("minimap_opacity")
	var wire := Color(col("wire_color"), f("wire_alpha") * opacity)
	if on("show_ground_outline"):
		_box_edges(GROUND, to_px, Color(wire, wire.a * 0.6))
	for b: AABB in BUILDINGS:
		_box_edges(b, to_px, wire)
	# Trail and player.
	var trail_seconds: float = maxf(f("trail_seconds"), 0.05)
	var trail := PackedVector2Array()
	var trail_colors := PackedColorArray()
	for i: int in 31:
		var s: float = t - trail_seconds * (1.0 - i / 30.0)
		trail.append(to_px.call(_player_at(s)))
		trail_colors.append(Color(col("trail_color"), opacity * i / 30.0))
	draw_polyline_colors(trail, trail_colors, f("trail_width"), true)
	var player: Vector3 = _player_at(t)
	var dot: Vector2 = to_px.call(player)
	if on("show_drop_line"):
		draw_line(dot, to_px.call(Vector3(player.x, 0.0, player.z)), Color(col("dot_color"), 0.5 * opacity), 1.0)
	var glow: float = f("glow_radius")
	for k: int in 6:
		var r: float = lerpf(f("dot_radius"), glow, k / 5.0)
		draw_circle(dot, r, Color(col("dot_color"), f("glow_strength") * opacity * 0.18 * (1.0 - k / 6.0)))
	draw_circle(dot, f("dot_radius"), Color(col("dot_color"), opacity))
	if on("show_enemies"):
		for k: int in 2:
			var a: float = t * 0.4 + k * PI
			var enemy := Vector3(cos(a) * 25.0, 30.0 + k * 15.0, sin(a) * 25.0)
			var at: Vector2 = to_px.call(enemy)
			if on("show_drop_line"):
				draw_line(at, to_px.call(Vector3(enemy.x, 0.0, enemy.z)), Color(col("enemy_dot_color"), 0.4 * opacity), 1.0)
			draw_circle(at, f("enemy_dot_radius"), Color(col("enemy_dot_color"), opacity))


func _player_at(s: float) -> Vector3:
	return Vector3(cos(s * 0.7) * 45.0, 40.0 + sin(s * 1.3) * 20.0, sin(s * 0.7) * 45.0)


## Orthographic view: turned by yaw, tilted by pitch (90 looks straight down).
func _project(p: Vector3) -> Vector2:
	var yaw: float = deg_to_rad(f("yaw_degrees"))
	var pitch: float = deg_to_rad(f("pitch_degrees"))
	var x: float = p.x * cos(yaw) - p.z * sin(yaw)
	var z: float = p.x * sin(yaw) + p.z * cos(yaw)
	return Vector2(x, z * sin(pitch) - p.y * cos(pitch))


func _box_edges(b: AABB, to_px: Callable, color: Color) -> void:
	var width: float = f("wire_width")
	for edge: Vector2i in [Vector2i(0, 1), Vector2i(1, 3), Vector2i(3, 2), Vector2i(2, 0), Vector2i(4, 5), Vector2i(5, 7), Vector2i(7, 6), Vector2i(6, 4),
			Vector2i(0, 4), Vector2i(1, 5), Vector2i(2, 6), Vector2i(3, 7)]:
		var a: Vector2 = to_px.call(b.get_endpoint(edge.x))
		var c: Vector2 = to_px.call(b.get_endpoint(edge.y))
		if a.distance_to(c) > 0.1:
			draw_line(a, c, color, width, true)
