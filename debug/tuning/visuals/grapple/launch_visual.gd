extends TuningVisual
## Debug: side view of a launch. The player runs at a building, fires at its face: the tip extends, the launch waits
## `launch_grace`, then adds `launch_speed` toward the aim point (`launch_height_offset` above the hit point) on top of
## `momentum_carry` of the run, with at least `launch_ground_lift` upward. The flight falls at `launch_gravity_scale`
## for `launch_gravity_time` (orange part), then at full gravity.

const DT := 1.0 / 60.0
const BUILDING_X := 24.0
const BUILDING_TOP := 10.0
const HIT_HEIGHT := 6.0
const MID_BODY := 0.9


static func covers() -> Dictionary:
	return {
		"GrappleStats": ["extend_speed", "launch_speed", "launch_height_offset", "launch_grace", "launch_range"],
		"PlayerStats": ["momentum_carry", "launch_ground_lift", "launch_gravity_scale", "launch_gravity_time"],
	}


func setup() -> void:
	ppm = NEAR
	origin = Vector2(30.0, 215.0)
	caption = "Side view: launch from a run at a building's face"


func paint() -> void:
	grid(10.0)
	ground()
	var corner: Vector2 = w(BUILDING_X, BUILDING_TOP)
	draw_rect(Rect2(corner, Vector2(size.x - corner.x, BUILDING_TOP * ppm)), Color(INK, 0.18))
	draw_line(corner, w(BUILDING_X, 0.0), INK, 1.5)
	draw_line(corner, Vector2(size.x, corner.y), INK, 1.5)
	var range_m: float = fo("GrappleStats", "launch_range")
	draw_arc(w(0.0, MID_BODY), range_m * ppm, -PI * 0.5, 0.0, 48, hl("launch_range", FAINT), 1.0, true)
	text(w(range_m, MID_BODY) + Vector2(-4.0, -6.0), "range %s m" % num(range_m), hl("launch_range", DIM), HORIZONTAL_ALIGNMENT_RIGHT, 10)
	var hit := Vector2(BUILDING_X, HIT_HEIGHT)
	var aim := Vector2(BUILDING_X, HIT_HEIGHT + fo("GrappleStats", "launch_height_offset"))
	draw_circle(wv(hit), 3.0, INK)
	draw_circle(wv(aim), 3.0, hl("launch_height_offset", PATH))
	dashed(wv(hit), wv(aim), hl("launch_height_offset", DIM))
	text(wv(aim) + Vector2(-6.0, -4.0), "aim point", hl("launch_height_offset", PATH), HORIZONTAL_ALIGNMENT_RIGHT, 10)
	var start := Vector2(0.0, 0.0)
	var extend_time: float = (hit - (start + Vector2(0.0, MID_BODY))).length() / maxf(fo("GrappleStats", "extend_speed"), 1.0)
	var grace: float = fo("GrappleStats", "launch_grace")
	var flight: PackedVector2Array = _flight(start, aim)
	var low_gravity_steps: int = int(fo("PlayerStats", "launch_gravity_time") / DT)
	for i: int in range(1, flight.size()):
		var color: Color = PATH
		if i <= low_gravity_steps and focus_any(["launch_gravity_scale", "launch_gravity_time"]):
			color = ACCENT
		elif focus_any(["launch_speed", "momentum_carry", "launch_ground_lift"]):
			color = ACCENT
		draw_line(wv(flight[i - 1]), wv(flight[i]), color, 2.0, true)
	if low_gravity_steps < flight.size():
		draw_circle(wv(flight[low_gravity_steps]), 2.5, hl("launch_gravity_time", DIM))
	# Animation: extend, grace, fly.
	var total: float = extend_time + grace + flight.size() * DT + 0.6
	var time: float = phase(total)
	var hand: Vector2 = wv(start + Vector2(0.0, MID_BODY))
	if time < extend_time:
		var tip: Vector2 = hand.lerp(wv(hit), time / maxf(extend_time, 0.001))
		draw_line(hand, tip, hl("extend_speed", INK), 1.0, true)
		draw_circle(tip, 2.5, hl("extend_speed", ACCENT))
		player_side(wv(start))
	elif time < extend_time + grace:
		draw_line(hand, wv(hit), hl("launch_grace", INK), 1.0, true)
		player_side(wv(start))
		text(hand + Vector2(10.0, -30.0), "grace", hl("launch_grace", DIM))
	else:
		var i: int = clampi(int((time - extend_time - grace) / DT), 0, flight.size() - 1)
		player_side(wv(flight[i]))
	text(Vector2(size.x - 10.0, 34.0), "extend %s s + grace %s s" % [num(extend_time), num(grace)], DIM, HORIZONTAL_ALIGNMENT_RIGHT)


## The flight after the launch fires, from standing at `start` having run at walking speed.
func _flight(start: Vector2, aim: Vector2) -> PackedVector2Array:
	var g: float = fo("PlayerStats", "gravity")
	var toward: Vector2 = (aim - (start + Vector2(0.0, MID_BODY))).normalized()
	var vel: Vector2 = Vector2(fo("PlayerStats", "move_speed"), 0.0) * fo("PlayerStats", "momentum_carry")
	vel += toward * fo("GrappleStats", "launch_speed")
	vel.y = maxf(vel.y, fo("PlayerStats", "launch_ground_lift"))
	var pos: Vector2 = start
	var points := PackedVector2Array([pos])
	var time: float = 0.0
	while time < 4.0:
		var g_share: float = fo("PlayerStats", "launch_gravity_scale") if time < fo("PlayerStats", "launch_gravity_time") else (fo("PlayerStats", "fall_gravity_scale") if vel.y < 0.0 else 1.0)
		vel.y -= g * g_share * DT
		var next: Vector2 = pos + vel * DT
		if next.y <= 0.0:
			points.append(Vector2(next.x, 0.0))
			break
		if next.x >= BUILDING_X and next.y <= BUILDING_TOP:
			if pos.y > BUILDING_TOP:
				points.append(Vector2(next.x, BUILDING_TOP)) # Landed on the roof.
			else:
				points.append(Vector2(BUILDING_X, next.y)) # Hit the face.
			break
		pos = next
		time += DT
		points.append(pos)
	return points
