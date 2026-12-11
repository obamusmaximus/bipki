extends TuningVisual
## Debug: isometric view of a 12 m block and the player under the moon. The shadows fall away from the moon
## (`moon_elevation` above the horizon, from `moon_azimuth`) and are softened by `shadow_blur`. For the lamps, a lamp
## post with its reach (`warm_range`) as a disc on the ground.

const BLOCK := AABB(Vector3(-6.0, 0.0, -6.0), Vector3(12.0, 12.0, 12.0))


static func covers() -> Dictionary:
	return {"NightStats": ["moon_elevation", "moon_azimuth", "moon_color", "moon_energy", "shadow_blur", "warm_range", "warm_color", "warm_energy"]}


func setup() -> void:
	ppm = NEAR
	origin = Vector2(180.0, 150.0)


func paint() -> void:
	if prop.begins_with("warm"):
		_lamp()
		return
	caption = "Isometric: a block's shadow under the moon"
	var floor_points := PackedVector2Array([iso(Vector3(-60, 0, -60)), iso(Vector3(60, 0, -60)), iso(Vector3(60, 0, 60)), iso(Vector3(-60, 0, 60))])
	draw_colored_polygon(floor_points, Color(0.2, 0.23, 0.3).lerp(col("moon_color"), 0.15 * clampf(f("moon_energy"), 0.0, 2.0)))
	for k: int in range(-6, 7):
		draw_line(iso(Vector3(k * 10.0, 0.0, -60.0)), iso(Vector3(k * 10.0, 0.0, 60.0)), GRID)
		draw_line(iso(Vector3(-60.0, 0.0, k * 10.0)), iso(Vector3(60.0, 0.0, k * 10.0)), GRID)
	var el: float = deg_to_rad(clampf(f("moon_elevation"), 1.0, 89.0))
	var az: float = deg_to_rad(f("moon_azimuth"))
	# The view looks toward the moon's side of the sky, so the shadows fall toward the viewer.
	var to_moon := Vector3(-cos(el) * sin(az), sin(el), -cos(el) * cos(az))
	var shift := Vector3(-to_moon.x, 0.0, -to_moon.z) / maxf(to_moon.y, 0.02) # Ground offset per metre of height.
	var light: Color = col("moon_color")
	var energy: float = clampf(f("moon_energy"), 0.0, 2.0)
	# Shadow: the hull of the block's footprint and its top corners pushed along the shift.
	var shadow := PackedVector2Array()
	for corner: Vector3 in [Vector3(-6, 0, -6), Vector3(6, 0, -6), Vector3(6, 0, 6), Vector3(-6, 0, 6)]:
		shadow.append(iso(corner))
		shadow.append(iso(corner + shift * 12.0))
	var hull: PackedVector2Array = Geometry2D.convex_hull(shadow)
	var blur: int = int(f("shadow_blur") * 2.0)
	for k: int in range(blur, -1, -1):
		var grown: Array[PackedVector2Array] = Geometry2D.offset_polygon(hull, k * 1.5)
		if grown.size() > 0:
			draw_colored_polygon(grown[0], Color(0.0, 0.0, 0.0, 0.5 / (blur + 1)))
	var player := Vector3(14.0, 0.0, 4.0)
	draw_line(iso(player), iso(player + shift * PLAYER_HEIGHT), Color(0.0, 0.0, 0.0, 0.5), PLAYER_RADIUS * ppm * 2.0)
	# The block: lit faces by how they face the moon.
	var faces: Array = [
		[Vector3(1, 0, 0), [Vector3(6, 0, -6), Vector3(6, 0, 6), Vector3(6, 12, 6), Vector3(6, 12, -6)]],
		[Vector3(0, 0, 1), [Vector3(-6, 0, 6), Vector3(6, 0, 6), Vector3(6, 12, 6), Vector3(-6, 12, 6)]],
		[Vector3(0, 1, 0), [Vector3(-6, 12, -6), Vector3(6, 12, -6), Vector3(6, 12, 6), Vector3(-6, 12, 6)]],
	]
	for face: Array in faces:
		var normal: Vector3 = face[0]
		var lit: float = maxf(normal.dot(to_moon), 0.0) * energy
		var points := PackedVector2Array()
		for p: Vector3 in face[1]:
			points.append(iso(p))
		draw_colored_polygon(points, Color(0.12, 0.14, 0.2).lerp(light, lit * 0.8))
		draw_polyline(points + PackedVector2Array([points[0]]), Color(INK, 0.3), 1.0, true)
	player_side(iso(player))
	# The moon's direction, as an arrow of light toward the block.
	var moon_at: Vector3 = to_moon * 40.0
	arrow(iso(moon_at), iso(moon_at * 0.45), Color(light, 0.9), 1.5)
	draw_circle(iso(moon_at), 6.0, light)
	text(Vector2(size.x - 10.0, 34.0), "elevation %s°, from %s°" % [num(f("moon_elevation")), num(f("moon_azimuth"))], DIM, HORIZONTAL_ALIGNMENT_RIGHT)


func _lamp() -> void:
	caption = "Isometric: a lamp and its reach"
	var reach: float = f("warm_range")
	var color: Color = col("warm_color")
	var energy: float = clampf(f("warm_energy") / 4.0, 0.05, 1.0)
	for k: int in 8:
		var r: float = reach * (1.0 - k / 8.0)
		var points := PackedVector2Array()
		for i: int in 49:
			var a: float = TAU * i / 48.0
			points.append(iso(Vector3(cos(a) * r, 0.0, sin(a) * r)))
		draw_colored_polygon(points, Color(color, energy * 0.08))
	var edge := PackedVector2Array()
	for i: int in 49:
		var a: float = TAU * i / 48.0
		edge.append(iso(Vector3(cos(a) * reach, 0.0, sin(a) * reach)))
	draw_polyline(edge, hl("warm_range", Color(color, 0.6)), 1.0, true)
	draw_line(iso(Vector3.ZERO), iso(Vector3(0.0, 4.0, 0.0)), INK, 2.0)
	draw_circle(iso(Vector3(0.0, 4.0, 0.0)), 4.0, color)
	player_side(iso(Vector3(reach * 0.5, 0.0, 2.0)))
	text(Vector2(size.x - 10.0, 34.0), "reach %s m" % num(reach), hl("warm_range", DIM), HORIZONTAL_ALIGNMENT_RIGHT)
