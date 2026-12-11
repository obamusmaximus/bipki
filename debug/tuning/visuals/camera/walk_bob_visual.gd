extends TuningVisual
## Debug: the walk bob seen from behind the player: the camera's path (bob up and down twice per sway left and right)
## traced at 40x, with footstep ticks at `steps_per_second`. The bob blends in when walking starts and out when it
## stops (`bob_blend_speed`).

const ZOOM := 40.0
const WALK_FOR := 2.5
const STAND_FOR := 1.2


static func covers() -> Dictionary:
	return {
		"CameraFeel": ["bob_height", "bob_sway", "bob_step_speed", "bob_blend_speed"],
		"PlayerStats": ["steps_per_second"],
	}


func setup() -> void:
	ppm = CLOSE * ZOOM
	origin = Vector2(180.0, 120.0)
	units = Units.NONE
	caption = "Camera path from behind, at 40x"


func paint() -> void:
	var feel: Resource = other("CameraFeel")
	var height: float = float(feel.get("bob_height"))
	var sway: float = float(feel.get("bob_sway"))
	var speed: float = float(feel.get("bob_step_speed"))
	var blend_speed: float = float(feel.get("bob_blend_speed"))
	# The full path, faint.
	var path := PackedVector2Array()
	for i: int in 65:
		var a: float = TAU * i / 64.0
		path.append(origin + Vector2(sin(a) * sway, -absf(cos(a)) * height) * ZOOM * CLOSE)
	draw_polyline(path, FAINT, 1.0, true)
	# Now, with the blend.
	var cycle: float = phase(WALK_FOR + STAND_FOR)
	var walking: bool = cycle < WALK_FOR
	var blend: float = 1.0 - exp(-blend_speed * cycle) if walking else exp(-blend_speed * (cycle - WALK_FOR))
	var a_now: float = t * speed * 0.5
	var at: Vector2 = origin + Vector2(sin(a_now) * sway, -absf(cos(a_now)) * height) * ZOOM * CLOSE * blend
	draw_circle(at, 4.0, ACCENT if focus_any(["bob_height", "bob_sway", "bob_step_speed", "bob_blend_speed"]) else INK)
	measure(origin + Vector2(-sway * ZOOM * CLOSE - 14.0, 0.0), origin + Vector2(-sway * ZOOM * CLOSE - 14.0, -height * ZOOM * CLOSE), "%s cm" % num(height * 100.0), hl("bob_height", DIM), Vector2(-40.0, 4.0))
	measure(origin + Vector2(-sway * ZOOM * CLOSE, 24.0), origin + Vector2(sway * ZOOM * CLOSE, 24.0), "%s cm each way" % num(sway * 100.0), hl("bob_sway", DIM), Vector2(-30.0, 14.0))
	text(Vector2(size.x - 10.0, 34.0), "walking" if walking else "stopped", INK if walking else DIM, HORIZONTAL_ALIGNMENT_RIGHT)
	# Footsteps lane.
	var steps: float = fo("PlayerStats", "steps_per_second")
	var lane_y: float = size.y - 34.0
	draw_line(Vector2(20.0, lane_y), Vector2(size.x - 20.0, lane_y), FAINT)
	var window: float = 2.0
	var k: int = 0
	while steps > 0.0 and k / steps <= window:
		var x: float = 20.0 + (k / steps) / window * (size.x - 40.0)
		draw_line(Vector2(x, lane_y - 6.0), Vector2(x, lane_y + 6.0), hl("steps_per_second", DIM), 2.0)
		k += 1
	var cursor: float = 20.0 + fmod(t, window) / window * (size.x - 40.0)
	draw_line(Vector2(cursor, lane_y - 10.0), Vector2(cursor, lane_y + 10.0), Color(INK, 0.4))
	text(Vector2(20.0, lane_y + 20.0), "footsteps: %s per second (2 s shown)" % num(steps), hl("steps_per_second", DIM), HORIZONTAL_ALIGNMENT_LEFT, 10)
