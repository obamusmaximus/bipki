extends TuningVisual
## Debug: top-down throw. A drone hangs on the rope ahead-left; the look turns from it toward facing away. The pull point
## is `throw_reach` along the look and `throw_hand_offset` to the right; the drone is thrown from where it hangs toward
## it, at a speed from `throw_min_speed` to `throw_max_speed` by the power (the draw angle here, no flick). Within
## `throw_min_draw_degrees` of the drone a release just lets go. A second drone near the throw's line shows the assist
## bending the throw toward it (`throw_assist_degrees`, `throw_assist_strength`).

const ENEMY_AT := Vector2(-4.0, 6.0)
const OTHER_AT := Vector2(2.5, -4.0)
const ARROW_SECONDS := 0.4


static func covers() -> Dictionary:
	return {"GrappleStats": ["throw_reach", "throw_hand_offset", "throw_min_speed", "throw_max_speed", "throw_draw_weight",
		"throw_min_draw_degrees", "throw_assist_degrees", "throw_assist_strength", "throw_weight_min_sensitivity"]}


func setup() -> void:
	ppm = BODY
	origin = Vector2(180.0, 150.0)
	caption = "Top-down: aiming a throw by turning away"


func paint() -> void:
	grid(5.0)
	var to_enemy: Vector2 = ENEMY_AT.normalized()
	# Look sweeps from the enemy round to facing away (clockwise, toward the right).
	var sweep: float = 0.5 - 0.5 * cos(t * 0.6)
	var angle: float = lerpf(0.0, PI, sweep)
	var look: Vector2 = to_enemy.rotated(-angle)
	var right: Vector2 = Vector2(look.y, -look.x) # World right of the look, with y forward.
	var draw_share: float = angle / PI
	var weights: float = maxf(f("throw_draw_weight"), 0.0) + maxf(f("throw_flick_weight"), 0.0)
	var power: float = maxf(f("throw_draw_weight"), 0.0) * draw_share / weights if weights > 0.0 else draw_share
	var limp: bool = angle < deg_to_rad(f("throw_min_draw_degrees"))
	# The limp zone around the enemy.
	var min_draw: float = deg_to_rad(f("throw_min_draw_degrees"))
	var enemy_screen: float = (wv(ENEMY_AT) - origin).angle()
	wedge(origin, 70.0, enemy_screen - min_draw, enemy_screen + min_draw, Color(hl("throw_min_draw_degrees", DIM), 0.15))
	# Rope, look, pull point.
	draw_line(origin, wv(ENEMY_AT), Color(INK, 0.6), 1.0, true)
	var pull: Vector2 = look * f("throw_reach") + right * f("throw_hand_offset")
	arrow(origin, wv(look * f("throw_reach")), hl("throw_reach", INK), 1.5)
	dashed(wv(look * f("throw_reach")), wv(pull), hl("throw_hand_offset", DIM))
	draw_circle(wv(pull), 3.5, ACCENT if focus_any(["throw_reach", "throw_hand_offset"]) else PATH)
	text(wv(pull) + Vector2(6.0, -6.0), "pull point", DIM, HORIZONTAL_ALIGNMENT_LEFT, 10)
	player_top(origin, Vector2(look.x, -look.y))
	# The other drone and the assist cone around the throw.
	drone(wv(OTHER_AT), Color(ENEMY, 0.6))
	var direction: Vector2 = (pull - ENEMY_AT).normalized()
	var bent: Vector2 = _assist(direction)
	if not limp:
		var speed: float = lerpf(f("throw_min_speed"), f("throw_max_speed"), power)
		var cone: float = deg_to_rad(f("throw_assist_degrees"))
		var dir_screen: float = Vector2(direction.x, -direction.y).angle()
		wedge(wv(ENEMY_AT), 150.0, dir_screen - cone, dir_screen + cone, Color(hl("throw_assist_degrees", PATH), 0.08))
		if bent != direction:
			dashed(wv(ENEMY_AT), wv(ENEMY_AT + direction * speed * ARROW_SECONDS), FAINT)
		var color: Color = ACCENT if focus_any(["throw_min_speed", "throw_max_speed", "throw_draw_weight", "throw_assist_strength", "throw_assist_degrees"]) else PATH
		arrow(wv(ENEMY_AT), wv(ENEMY_AT + bent * speed * ARROW_SECONDS), color, 2.0)
		text(Vector2(size.x - 10.0, 34.0), "power %d%%: %s m/s" % [int(power * 100.0), num(speed)], color, HORIZONTAL_ALIGNMENT_RIGHT)
	else:
		text(Vector2(size.x - 10.0, 34.0), "within %s°: just lets go" % num(f("throw_min_draw_degrees")), hl("throw_min_draw_degrees", DIM), HORIZONTAL_ALIGNMENT_RIGHT)
	drone(wv(ENEMY_AT))
	if is_focus("throw_weight_min_sensitivity"):
		var sensitivity: float = lerpf(1.0, f("throw_weight_min_sensitivity"), draw_share)
		text(Vector2(size.x - 10.0, 48.0), "mouse at %d%% of normal" % int(sensitivity * 100.0), ACCENT, HORIZONTAL_ALIGNMENT_RIGHT)
	text(Vector2(size.x - 10.0, size.y - 10.0), "arrow: %s s of flight" % num(ARROW_SECONDS), DIM, HORIZONTAL_ALIGNMENT_RIGHT, 10)


## EnemyThrow._bend_toward_enemies with the one other drone.
func _assist(direction: Vector2) -> Vector2:
	var limit: float = deg_to_rad(f("throw_assist_degrees"))
	if limit <= 0.0 or f("throw_assist_strength") <= 0.0:
		return direction
	var to_other: Vector2 = (OTHER_AT - ENEMY_AT).normalized()
	var angle: float = absf(direction.angle_to(to_other))
	if angle >= limit:
		return direction
	var fade: float = 1.0 - smoothstep(0.5, 1.0, angle / limit)
	return direction.slerp(to_other, f("throw_assist_strength") * fade)
