extends TuningVisual
## Debug: top-down melee. The hit sphere sits `melee_reach` ahead of the player with radius `melee_hit_radius` (plus
## each enemy's own radius), and only enemies within `melee_front_degrees` of the look count. For the knockback
## tunables: the velocities just after a hit, the enemy's from the player's speed and the share the player keeps.

const HIT_SPEED := 35.0
const ARROW_SECONDS := 0.05


static func covers() -> Dictionary:
	return {"PlayerStats": ["melee_hit_radius", "melee_reach", "melee_front_degrees", "melee_knockback_scale", "melee_momentum_keep", "melee_min_speed"]}


func setup() -> void:
	ppm = CLOSE
	origin = Vector2(180.0, 200.0)
	caption = "Top-down: the melee hit zone"


func paint() -> void:
	if focus_any(["melee_knockback_scale", "melee_momentum_keep", "melee_min_speed"]):
		_knockback()
		return
	grid(1.0)
	var reach: float = f("melee_reach")
	var radius: float = f("melee_hit_radius")
	var center: Vector2 = w(0.0, reach)
	var half: float = deg_to_rad(f("melee_front_degrees"))
	wedge(origin, 260.0, -PI * 0.5 - half, -PI * 0.5 + half, Color(hl("melee_front_degrees", PATH), 0.1))
	draw_circle(center, radius * ppm, Color(hl("melee_hit_radius", PATH), 0.18))
	ring(center, radius * ppm, hl("melee_hit_radius", PATH), 1.5)
	measure(origin, center, "reach %s" % num(reach), hl("melee_reach", DIM), Vector2(6.0, 0.0))
	player_top(origin, Vector2.UP)
	# Enemies drifting about; red when they would be hit.
	for i: int in 3:
		var angle: float = t * 0.5 + i * TAU / 3.0
		var p := Vector2(cos(angle) * (2.0 + i * 0.6), 1.6 + sin(angle * 1.3) * 2.2)
		var body_r: float = 1.0
		var at: Vector2 = wv(p)
		var in_sphere: bool = p.distance_to(Vector2(0.0, reach)) <= radius + body_r
		var in_front: bool = absf(Vector2.UP.angle_to(Vector2(p.x, -p.y))) <= half
		var hit: bool = in_sphere and in_front
		drone(at, ENEMY if hit else Color(INK, 0.3), body_r)
	text(Vector2(size.x - 10.0, 34.0), "red: would be hit (enemy radius 1 m counts)", DIM, HORIZONTAL_ALIGNMENT_RIGHT)


func _knockback() -> void:
	ppm = BODY
	caption = "Top-down: velocities before and after a hit"
	grid(1.0)
	var at: Vector2 = origin + Vector2(-60.0, 0.0)
	var px_per_speed: float = ARROW_SECONDS * ppm * 4.0
	var hit: bool = HIT_SPEED >= f("melee_min_speed")
	var cycle: float = phase(2.0)
	var before: bool = cycle < 0.8
	if before:
		arrow(at, at + Vector2(0.0, -HIT_SPEED * px_per_speed), PATH, 2.0)
		text(at + Vector2(8.0, -HIT_SPEED * px_per_speed * 0.5), "%s m/s" % num(HIT_SPEED), hl("melee_min_speed", PATH))
	else:
		var keep: float = HIT_SPEED * f("melee_momentum_keep") if hit else HIT_SPEED
		arrow(at, at + Vector2(0.0, -keep * px_per_speed), hl("melee_momentum_keep", PATH), 2.0)
		text(at + Vector2(8.0, -keep * px_per_speed * 0.5 + 10.0), "keeps %s" % num(keep), hl("melee_momentum_keep", PATH))
	player_top(at, Vector2.UP)
	var enemy_at: Vector2 = at + Vector2(0.0, -70.0)
	if not before and hit:
		var knock: float = HIT_SPEED * f("melee_knockback_scale")
		arrow(enemy_at, enemy_at + Vector2(0.0, -knock * px_per_speed), hl("melee_knockback_scale", ENEMY), 2.0)
		text(enemy_at + Vector2(14.0, -20.0), "knocked at %s m/s" % num(knock), hl("melee_knockback_scale", ENEMY))
	drone(enemy_at)
	text(Vector2(size.x - 10.0, 34.0), "min speed %s m/s: %s" % [num(f("melee_min_speed")), "hits" if hit else "no hit"], hl("melee_min_speed", DIM), HORIZONTAL_ALIGNMENT_RIGHT)
	text(Vector2(size.x - 10.0, 48.0), "before" if before else "after the hit", INK, HORIZONTAL_ALIGNMENT_RIGHT)
