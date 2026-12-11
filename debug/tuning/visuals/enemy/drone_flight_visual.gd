extends TuningVisual
## Debug: top-down drone flight to a goal 60 m away: it speeds up at `acceleration` to its top `speed`, slows at
## `approach_decel` to stop on the goal, and turns its nose at `turn_speed` toward the player. Dots every 0.25 s show
## the speed; the bar under it is the speed against the top speed.

const DT := 1.0 / 60.0
const DISTANCE := 60.0


static func covers() -> Dictionary:
	return {"DroneStats": ["acceleration", "speed", "approach_decel", "turn_speed"]}


func setup() -> void:
	ppm = NEAR
	origin = Vector2(30.0, 130.0)
	caption = "Top-down: a drone flying to its goal"


func paint() -> void:
	grid(10.0)
	var goal := Vector2(DISTANCE, 0.0)
	var player := Vector2(DISTANCE * 0.5, -18.0)
	player_top(wv(player), Vector2.UP)
	ring(wv(goal), 4.0, DIM)
	var pos := Vector2.ZERO
	var speed: float = 0.0
	var facing: float = PI * 0.5
	var points := PackedVector2Array([pos])
	var speeds: Array[float] = [0.0]
	var facings: Array[float] = [facing]
	var time: float = 0.0
	while time < 8.0 and pos.distance_to(goal) > 0.05:
		var left: float = goal.x - pos.x
		var stop_speed: float = sqrt(2.0 * maxf(f("approach_decel"), 0.01) * left)
		var wanted: float = minf(f("speed"), stop_speed)
		speed = move_toward(speed, wanted, (f("acceleration") if wanted > speed else f("approach_decel")) * DT)
		pos.x = minf(pos.x + speed * DT, goal.x)
		var to_player: float = (player - pos).angle()
		facing = rotate_toward(facing, to_player, f("turn_speed") * DT)
		points.append(pos)
		speeds.append(speed)
		facings.append(facing)
		time += DT
	for i: int in points.size():
		if i % 15 == 0:
			draw_circle(wv(points[i]), 1.5, PATH)
	var i_now: int = clampi(int(phase(points.size() * DT + 1.0) / DT), 0, points.size() - 1)
	var at: Vector2 = wv(points[i_now])
	drone(at)
	var nose: Vector2 = Vector2.from_angle(facings[i_now])
	draw_line(at, at + Vector2(nose.x, -nose.y) * 14.0, hl("turn_speed", INK), 2.0, true)
	var bar := Rect2(30.0, 200.0, 300.0, 6.0)
	draw_rect(bar, FAINT)
	draw_rect(Rect2(bar.position, Vector2(bar.size.x * speeds[i_now] / maxf(f("speed"), 0.01), bar.size.y)), ACCENT)
	text(Vector2(bar.end.x, bar.position.y - 4.0), "%s / %s m/s" % [num(speeds[i_now]), num(f("speed"))], INK, HORIZONTAL_ALIGNMENT_RIGHT, 10)
