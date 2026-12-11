extends TuningVisual
## Debug: side view of one beam attack. The orb grows to `charge_orb_size` over `charge_time`, the aim locks and the
## thin warning line shows for `aim_delay` (the dodge window: the player steps aside), then the beam (radius
## `beam_radius`) fires and fades over `fire_fade_time`. For `beam_range` the view zooms out to the full reach.


static func covers() -> Dictionary:
	return {"DroneStats": ["charge_time", "aim_delay", "beam_radius", "beam_range", "charge_orb_size", "warning_radius", "fire_fade_time", "damage"]}


func setup() -> void:
	ppm = FAR if is_focus("beam_range") else NEAR
	origin = Vector2(20.0, 210.0)
	caption = "Side view: charge, aim, fire"


func paint() -> void:
	grid(50.0 if ppm == FAR else 10.0)
	ground()
	var charge: float = f("charge_time")
	var aim: float = f("aim_delay")
	var fade: float = f("fire_fade_time")
	var total: float = charge + aim + fade + 1.0
	var time: float = phase(total)
	var source := Vector2(4.0, 18.0)
	var target_start := Vector2(55.0, 0.0)
	var aim_point: Vector2 = target_start + Vector2(0.0, 0.9)
	var player_at: Vector2 = target_start
	if time > charge + aim * 0.4:
		player_at = target_start + Vector2(minf((time - charge - aim * 0.4) * 8.0, 4.0), 0.0) # Steps aside.
	drone(wv(source))
	var dir: Vector2 = (aim_point - source).normalized()
	var beam_end: Vector2 = source + dir * f("beam_range")
	var phase_name: String
	if time < charge:
		var k: float = time / maxf(charge, 0.01)
		draw_circle(wv(source + dir * 1.5), maxf(f("charge_orb_size") * 0.5 * k * ppm, 1.0), hl("charge_orb_size", ACCENT))
		phase_name = "charging %s / %s s" % [num(time), num(charge)]
	elif time < charge + aim:
		draw_line(wv(source), wv(beam_end), hl("warning_radius", ENEMY), maxf(f("warning_radius") * 2.0 * ppm, 1.0), true)
		phase_name = "aim locked: %s s to dodge" % num(charge + aim - time)
	elif time < charge + aim + fade:
		var k: float = 1.0 - (time - charge - aim) / maxf(fade, 0.01)
		draw_line(wv(source), wv(beam_end), Color(hl("beam_radius", ENEMY), k), maxf(f("beam_radius") * 2.0 * ppm, 1.0), true)
		phase_name = "fired"
	else:
		phase_name = "reloading"
	player_side(wv(player_at))
	text(Vector2(size.x - 10.0, 34.0), phase_name, INK, HORIZONTAL_ALIGNMENT_RIGHT)
	if is_focus("beam_range") or is_focus("damage"):
		text(Vector2(size.x - 10.0, 48.0), "%s m reach, %s damage" % [num(f("beam_range")), num(f("damage"))], ACCENT, HORIZONTAL_ALIGNMENT_RIGHT)
