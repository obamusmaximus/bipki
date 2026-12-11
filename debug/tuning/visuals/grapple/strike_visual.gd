extends TuningVisual
## Debug: top-down launch at an enemy. A drone crosses and then jinks; the launch leads `strike_lead` of its motion and
## turns back onto the interception at up to `strike_turn_rate_degrees`, for at most `strike_max_time`. The faint line is
## an unguided launch straight at where the drone was. The wedge is the steering that still counts as "toward it"
## (`strike_veer_degrees`); steering outside it ends the guidance.

const DT := 1.0 / 60.0
const SPEED := 32.0
const ENEMY_START := Vector2(-14.0, 34.0)
const ENEMY_SPEED := 14.0
const JINK_AT := 0.5


static func covers() -> Dictionary:
	return {"GrappleStats": ["strike_lead", "strike_turn_rate_degrees", "strike_veer_degrees", "strike_max_time"]}


func setup() -> void:
	ppm = NEAR
	origin = Vector2(180.0, 220.0)
	caption = "Top-down: launch at a moving drone"


func paint() -> void:
	grid(10.0)
	var guided: Array[Vector2] = []
	var enemy: Array[Vector2] = []
	var hit_index: int = _simulate(guided, enemy)
	var straight_end: Vector2 = ENEMY_START.normalized() * SPEED * 1.4
	dashed(w(0.0, 0.0), wv(straight_end), FAINT)
	for i: int in range(1, enemy.size()):
		draw_line(wv(enemy[i - 1]), wv(enemy[i]), Color(ENEMY, 0.35), 1.0, true)
	for i: int in range(1, guided.size()):
		draw_line(wv(guided[i - 1]), wv(guided[i]), ACCENT if prop != "strike_veer_degrees" else PATH, 2.0, true)
	var veer: float = deg_to_rad(f("strike_veer_degrees"))
	var toward: float = (wv(ENEMY_START) - origin).angle()
	wedge(origin, 60.0, toward - veer, toward + veer, Color(hl("strike_veer_degrees", PATH), 0.14))
	text(origin + Vector2(24.0, 0.0), "veer %s°" % num(f("strike_veer_degrees")), hl("strike_veer_degrees", DIM))
	var total: int = maxi(guided.size(), enemy.size())
	var i_now: int = clampi(int(phase(total * DT + 0.6) / DT), 0, total - 1)
	var p: Vector2 = guided[mini(i_now, guided.size() - 1)]
	var next: Vector2 = guided[mini(i_now + 1, guided.size() - 1)]
	player_top(wv(p), wv(next) - wv(p))
	drone(wv(enemy[mini(i_now, enemy.size() - 1)]))
	var result: String = "hit" if hit_index >= 0 else "missed (guidance ended)"
	text(Vector2(size.x - 10.0, 34.0), "lead %s, turn %s°/s: %s" % [num(f("strike_lead")), num(f("strike_turn_rate_degrees")), result], DIM, HORIZONTAL_ALIGNMENT_RIGHT)


## Fills the player's and the enemy's paths; returns the step of the hit, or -1.
func _simulate(player_path: Array[Vector2], enemy_path: Array[Vector2]) -> int:
	var pos := Vector2.ZERO
	var enemy_pos: Vector2 = ENEMY_START
	var enemy_vel := Vector2(ENEMY_SPEED, 0.0)
	var vel: Vector2 = _wanted(pos, enemy_pos, enemy_vel)
	var time: float = 0.0
	var guiding: bool = true
	player_path.append(pos)
	enemy_path.append(enemy_pos)
	while time < 2.5:
		if time >= JINK_AT:
			enemy_vel = Vector2(ENEMY_SPEED * 0.3, ENEMY_SPEED)
		if guiding and (time > f("strike_max_time") or vel.dot(enemy_pos - pos) <= 0.0):
			guiding = false
		if guiding:
			var wanted: Vector2 = _wanted(pos, enemy_pos, enemy_vel)
			var limit: float = deg_to_rad(f("strike_turn_rate_degrees")) * DT
			vel = vel.rotated(clampf(vel.angle_to(wanted), -limit, limit))
		pos += vel * DT
		enemy_pos += enemy_vel * DT
		time += DT
		player_path.append(pos)
		enemy_path.append(enemy_pos)
		if pos.distance_to(enemy_pos) < 1.6:
			return player_path.size() - 1
	return -1


## The velocity at SPEED that meets the enemy, leading `strike_lead` of its motion.
func _wanted(from: Vector2, target: Vector2, target_vel: Vector2) -> Vector2:
	var lead_vel: Vector2 = target_vel * f("strike_lead")
	var time: float = from.distance_to(target) / SPEED
	for i: int in 4:
		time = from.distance_to(target + lead_vel * time) / SPEED
	return (target + lead_vel * time - from).normalized() * SPEED
