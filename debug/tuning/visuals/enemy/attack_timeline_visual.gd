extends TuningVisual
## Debug: 30 seconds of four drones' beam attacks, one lane each. Each waits `opening_delay` plus a random share of
## `cooldown` before its first charge; the attack coordinator lets at most `max_attackers` charge or aim at once and keeps
## `min_gap` between one charge starting and the next. Orange is charging, red the locked aim, faint the cooldown.

const LANES := Rect2(70.0, 40.0, 275.0, 160.0)
const SECONDS := 30.0
const DT := 0.05
const DRONES := 4
## Fixed "random" shares of the cooldown each drone waits at first.
const FIRST_SHARE: Array[float] = [0.1, 0.35, 0.6, 0.85]


static func covers() -> Dictionary:
	return {"DroneStats": ["opening_delay", "cooldown"], "AttackCoordinatorStats": ["max_attackers", "min_gap"]}


func setup() -> void:
	units = Units.NONE
	caption = "Four drones' attacks over 30 s"


func paint() -> void:
	var drone_stats: Resource = other("DroneStats")
	var coordinator: Resource = other("AttackCoordinatorStats")
	var opening: float = float(drone_stats.get("opening_delay"))
	var cooldown: float = float(drone_stats.get("cooldown"))
	var charge: float = float(drone_stats.get("charge_time"))
	var aim: float = float(drone_stats.get("aim_delay"))
	var max_attackers: int = int(coordinator.get("max_attackers"))
	var min_gap: float = float(coordinator.get("min_gap"))
	var lane_h: float = LANES.size.y / DRONES
	# State per drone: 0 waiting, 1 charging, 2 aiming. Timer counts down.
	var state: Array[int] = []
	var timer: Array[float] = []
	for i: int in DRONES:
		state.append(0)
		timer.append(opening + cooldown * FIRST_SHARE[i])
	var last_start: float = -INF
	var time: float = 0.0
	while time < SECONDS:
		var attacking: int = 0
		for i: int in DRONES:
			if state[i] != 0:
				attacking += 1
		for i: int in DRONES:
			var x: float = _x(time)
			var y: float = LANES.position.y + lane_h * i + lane_h * 0.5
			timer[i] -= DT
			match state[i]:
				0:
					if timer[i] <= 0.0 and attacking < max_attackers and time - last_start >= min_gap:
						state[i] = 1
						timer[i] = charge
						last_start = time
						attacking += 1
					else:
						draw_line(Vector2(x, y), Vector2(_x(time + DT), y), Color(INK, 0.12 if timer[i] > 0.0 else 0.4), 6.0)
				1:
					draw_line(Vector2(x, y), Vector2(_x(time + DT), y), ACCENT, 10.0)
					if timer[i] <= 0.0:
						state[i] = 2
						timer[i] = aim
				2:
					draw_line(Vector2(x, y), Vector2(_x(time + DT), y), ENEMY, 10.0)
					if timer[i] <= 0.0:
						state[i] = 0
						timer[i] = cooldown
		time += DT
	for i: int in DRONES:
		text(Vector2(LANES.position.x - 8.0, LANES.position.y + lane_h * (i + 0.5) + 4.0), "drone %d" % (i + 1), DIM, HORIZONTAL_ALIGNMENT_RIGHT, 10)
	var cursor: float = _x(fmod(t * 4.0, SECONDS))
	draw_line(Vector2(cursor, LANES.position.y), Vector2(cursor, LANES.end.y), Color(INK, 0.3))
	text(Vector2(LANES.end.x, LANES.end.y + 14.0), "30 s", DIM, HORIZONTAL_ALIGNMENT_RIGHT, 10)
	text(Vector2(LANES.position.x, LANES.end.y + 14.0), "brighter grey: ready, waiting its turn", DIM, HORIZONTAL_ALIGNMENT_LEFT, 10)


func _x(seconds: float) -> float:
	return LANES.position.x + clampf(seconds / SECONDS, 0.0, 1.0) * LANES.size.x
