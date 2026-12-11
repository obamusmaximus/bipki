extends TuningVisual
## Debug: side view of the trajectory prediction and the HUD arc drawn from it. A player in flight; ahead of them the
## predicted path over `prediction_seconds` in steps of `prediction_step`, a probe sphere swept along it, stopping at
## the building it would hit. The arc's look (colour, opacity, width, fade) is drawn as the HUD draws it.

const DT := 1.0 / 60.0
const LAUNCH := Vector2(24.0, 14.0)
const BUILDING := Rect2(52.0, 0.0, 16.0, 13.0) # x, bottom, width, height in metres.


static func covers() -> Dictionary:
	return {
		"PlayerStats": ["prediction_seconds", "prediction_step", "prediction_probe_radius"],
		"TrajectoryArcStats": ["arc_visible", "arc_opacity", "arc_width", "arc_color", "arc_fade_power", "arc_hide_behind_buildings", "arc_min_speed"],
	}


func setup() -> void:
	ppm = NEAR
	origin = Vector2(20.0, 215.0)
	caption = "Side view: the predicted path ahead of a flight"


func paint() -> void:
	grid(10.0)
	ground()
	var top_left: Vector2 = w(BUILDING.position.x, BUILDING.size.y)
	draw_rect(Rect2(top_left, BUILDING.size * ppm), Color(INK, 0.18))
	draw_rect(Rect2(top_left, BUILDING.size * ppm), Color(INK, 0.5), false, 1.0)
	var period: float = 2.0
	var time: float = phase(period)
	var pos: Vector2 = _flight(time)
	var vel: Vector2 = (_flight(time + DT) - pos) / DT
	player_side(wv(pos))
	if stats is PlayerStats:
		_prediction(pos, vel)
	else:
		_hud_arc(pos, vel)


## The prediction samples, the probe at each and the hit.
func _prediction(pos: Vector2, vel: Vector2) -> void:
	var player: PlayerStats = stats
	var samples: PackedVector2Array = _predict(pos, vel, player.prediction_seconds, player.prediction_step)
	var probe_px: float = player.prediction_probe_radius * ppm
	for i: int in samples.size():
		var at: Vector2 = wv(samples[i])
		draw_circle(at, 1.5, hl("prediction_step", PATH))
		if is_focus("prediction_probe_radius"):
			ring(at, maxf(probe_px, 1.0), Color(ACCENT, 0.6))
	for i: int in range(1, samples.size()):
		draw_line(wv(samples[i - 1]), wv(samples[i]), hl("prediction_seconds", Color(PATH, 0.6)), 1.0, true)
	if _hits(samples[samples.size() - 1]):
		ring(wv(samples[samples.size() - 1]), 6.0, ENEMY, 1.5)
	text(Vector2(size.x - 10.0, 34.0), "%s s ahead, %d steps" % [num(player.prediction_seconds), samples.size() - 1], DIM, HORIZONTAL_ALIGNMENT_RIGHT)


## The arc as the HUD draws it.
func _hud_arc(pos: Vector2, vel: Vector2) -> void:
	var arc: TrajectoryArcStats = stats
	if not arc.arc_visible:
		text(Vector2(size.x - 10.0, 34.0), "arc hidden", ACCENT, HORIZONTAL_ALIGNMENT_RIGHT)
		return
	if vel.length() < arc.arc_min_speed:
		return
	var samples: PackedVector2Array = _predict(pos, vel, 1.5, 0.05)
	for i: int in range(1, samples.size()):
		var k: float = float(i) / (samples.size() - 1)
		var alpha: float = arc.arc_opacity * pow(1.0 - k, arc.arc_fade_power)
		var color := Color(arc.arc_color, alpha)
		if is_focus("arc_color") or is_focus("arc_opacity"):
			color.a = minf(1.0, alpha * 2.0)
		draw_line(wv(samples[i - 1]), wv(samples[i]), color, arc.arc_width, true)
	text(Vector2(size.x - 10.0, 34.0), "width %s px, fade power %s" % [num(arc.arc_width), num(arc.arc_fade_power)], DIM, HORIZONTAL_ALIGNMENT_RIGHT)


func _flight(time: float) -> Vector2:
	var g: float = 25.0
	return Vector2(LAUNCH.x * time, 2.0 + LAUNCH.y * time - 0.5 * g * time * time)


func _predict(pos: Vector2, vel: Vector2, seconds: float, step: float) -> PackedVector2Array:
	var samples := PackedVector2Array([pos])
	var p: Vector2 = pos
	var v: Vector2 = vel
	var time: float = 0.0
	var dt: float = maxf(step, 0.005)
	while time < seconds:
		v.y -= 25.0 * dt
		p += v * dt
		time += dt
		samples.append(p)
		if _hits(p) or p.y < 0.0:
			break
	return samples


func _hits(p: Vector2) -> bool:
	var radius: float = f("prediction_probe_radius") if stats is PlayerStats else 0.45
	return p.x + radius >= BUILDING.position.x and p.x - radius <= BUILDING.end.x and p.y - radius <= BUILDING.size.y
