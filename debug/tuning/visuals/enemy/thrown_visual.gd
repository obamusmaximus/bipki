extends TuningVisual
## Debug: side view of three drones thrown at a wall at 20, 40 and 60 m/s. They fall at `thrown_gravity_scale` of normal
## gravity; at the wall each takes `damage_per_speed` per m/s of impact above `impact_threshold`, and bounces back with
## `bounce` of its speed. Bodies are `body_radius`. For `knockback_max_distance`, the dashed line is where a drone that
## has hit nothing regains control.

const DT := 1.0 / 60.0
const SPEEDS: Array[float] = [20.0, 40.0, 60.0]
const WALL_X := 50.0
const START := Vector2(0.0, 14.0)


static func covers() -> Dictionary:
	return {"EnemyStats": ["body_radius", "impact_threshold", "damage_per_speed", "thrown_gravity_scale", "bounce", "knockback_max_distance"]}


func setup() -> void:
	ppm = NEAR
	origin = Vector2(30.0, 220.0)
	caption = "Side view: drones thrown at a wall"


func paint() -> void:
	grid(10.0)
	ground()
	draw_rect(Rect2(w(WALL_X, 40.0), Vector2(size.x, 40.0 * ppm)), Color(INK, 0.18))
	draw_line(w(WALL_X, 0.0), w(WALL_X, 40.0), INK, 1.5)
	if is_focus("knockback_max_distance"):
		var reach: float = f("knockback_max_distance")
		dashed(w(reach, 0.0), w(reach, 40.0), ACCENT)
		text(w(reach, 36.0) + Vector2(-4.0, 0.0), "%s m" % num(reach), ACCENT, HORIZONTAL_ALIGNMENT_RIGHT, 10)
	var radius: float = f("body_radius")
	var g: float = 9.8 * f("thrown_gravity_scale")
	var now: float = phase(2.4)
	for k: int in SPEEDS.size():
		var pos: Vector2 = START + Vector2(0.0, k * 4.0 - 4.0)
		var vel := Vector2(SPEEDS[k], 0.0)
		var points := PackedVector2Array([wv(pos)])
		var time: float = 0.0
		var hit_at: float = -1.0
		var damage: float = 0.0
		while time < 2.4:
			vel.y -= g * DT
			pos += vel * DT
			if hit_at < 0.0 and pos.x + radius >= WALL_X:
				pos.x = WALL_X - radius
				damage = maxf(vel.x - f("impact_threshold"), 0.0) * f("damage_per_speed")
				vel.x = -vel.x * f("bounce")
				hit_at = time
			if pos.y < radius:
				pos.y = radius
				vel = Vector2(vel.x * 0.7, 0.0)
			time += DT
			points.append(wv(pos))
		draw_polyline(points, Color(ACCENT if focus_any(["thrown_gravity_scale", "bounce"]) else PATH, 0.5), 1.0, true)
		var i_now: int = clampi(int(now / DT), 0, points.size() - 1)
		drone(points[i_now], ENEMY, radius)
		if hit_at >= 0.0 and now >= hit_at:
			var label: String = num(damage) if damage > 0.0 else "no damage"
			text(w(WALL_X, START.y + k * 4.0 - 4.0) + Vector2(-8.0, -radius * ppm - 4.0), label, hl("damage_per_speed", INK) if damage > 0.0 else hl("impact_threshold", DIM), HORIZONTAL_ALIGNMENT_RIGHT, 10)
		text(points[0] + Vector2(-4.0, -8.0), "%s m/s" % num(SPEEDS[k]), DIM, HORIZONTAL_ALIGNMENT_LEFT, 10)
