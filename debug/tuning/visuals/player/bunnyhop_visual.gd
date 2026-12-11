extends TuningVisual
## Debug: side view of a chain of hops, the view following the player. Each landing opens the grace window (orange
## strip: `bunnyhop_window` at the landing speed, as ground covered) with the buffer before it (blue strip:
## `bunnyhop_buffer_time`). Each hop keeps `bunnyhop_speed_keep` of the speed above walking.

const START_SPEED := 32.0
const HOPS := 7


static func covers() -> Dictionary:
	return {"PlayerStats": ["bunnyhop_enabled", "bunnyhop_window", "bunnyhop_buffer_time", "bunnyhop_speed_keep"]}


func setup() -> void:
	ppm = BODY
	caption = "Side view: hopping on every landing (view follows)"


func paint() -> void:
	var hops: Array[Vector3] = _hops() # x: start (m), y: speed (m/s), z: airtime (s)
	var total: float = 0.0
	for hop: Vector3 in hops:
		total += hop.z
	var time: float = phase(total + 0.5)
	# Find the hop and the position in it.
	var x: float = 0.0
	var y: float = 0.0
	var elapsed: float = 0.0
	for hop: Vector3 in hops:
		if time <= elapsed + hop.z:
			var local: float = time - elapsed
			x = hop.x + hop.y * local
			y = _height(local)
			break
		elapsed += hop.z
		x = hop.x + hop.y * hop.z
	origin = Vector2(110.0 - x * ppm, 200.0)
	ground()
	var g_window: Color = hl("bunnyhop_window", Color(ACCENT, 0.55))
	for i: int in hops.size():
		var hop: Vector3 = hops[i]
		var land_x: float = hop.x + hop.y * hop.z
		var next_speed: float = hops[i + 1].y if i + 1 < hops.size() else hop.y
		if on("bunnyhop_enabled") and hop.y > f("move_speed"):
			var window_m: float = f("bunnyhop_window") * hop.y
			var buffer_m: float = f("bunnyhop_buffer_time") * hop.y
			draw_rect(Rect2(w(land_x, 0.0) + Vector2(0.0, -3.0), Vector2(window_m * ppm, 6.0)), g_window)
			draw_rect(Rect2(w(land_x - buffer_m, 0.0) + Vector2(0.0, -3.0), Vector2(buffer_m * ppm, 6.0)), hl("bunnyhop_buffer_time", Color(PATH, 0.55)))
		text(w(hop.x + hop.y * hop.z * 0.5, 0.0) + Vector2(0.0, -48.0), "%s m/s" % num(hop.y), hl("bunnyhop_speed_keep", INK), HORIZONTAL_ALIGNMENT_CENTER)
		# The arc.
		var points := PackedVector2Array()
		for k: int in 25:
			var s: float = hop.z * k / 24.0
			points.append(w(hop.x + hop.y * s, _height(s)))
		draw_polyline(points, Color(PATH, 0.6), 1.5, true)
		if i + 1 < hops.size() and next_speed <= f("move_speed") + 0.01 and hop.y > f("move_speed") + 0.01:
			text(w(land_x, 0.0) + Vector2(4.0, 16.0), "no hop: walking speed", ACCENT)
	player_side(w(x, y))
	text(Vector2(size.x - 10.0, 34.0), "orange: window %s s   blue: buffer %s s" % [num(f("bunnyhop_window")), num(f("bunnyhop_buffer_time"))], DIM, HORIZONTAL_ALIGNMENT_RIGHT)


## Each hop's start x, horizontal speed and airtime.
func _hops() -> Array[Vector3]:
	var result: Array[Vector3] = []
	var speed: float = START_SPEED
	var x: float = 0.0
	var air: float = _airtime()
	for i: int in HOPS:
		result.append(Vector3(x, speed, air))
		x += speed * air
		if on("bunnyhop_enabled") and speed > f("move_speed"):
			speed = f("move_speed") + (speed - f("move_speed")) * f("bunnyhop_speed_keep")
		else:
			speed = minf(speed, f("move_speed"))
	return result


## Height (m) `s` seconds into a full jump.
func _height(s: float) -> float:
	var g: float = maxf(f("gravity"), 0.01)
	var v: float = f("jump_speed")
	var up: float = v / g
	if s <= up:
		return v * s - 0.5 * g * s * s
	var top: float = v * v / (2.0 * g)
	var d: float = s - up
	return maxf(top - 0.5 * g * f("fall_gravity_scale") * d * d, 0.0)


func _airtime() -> float:
	var g: float = maxf(f("gravity"), 0.01)
	var v: float = f("jump_speed")
	var top: float = v * v / (2.0 * g)
	return v / g + sqrt(2.0 * top / (g * maxf(f("fall_gravity_scale"), 0.01)))
