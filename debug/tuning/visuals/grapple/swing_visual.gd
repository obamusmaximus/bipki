extends TuningVisual
## Debug: side view of a swing, simulated from the live values. By the tunable in focus: plain swings (gravity shares
## falling and rising, so each swing grows or dies down), W held (tangent push), a reel (Shift held part-way: the rope
## shortens, the swing speeds up, and it detaches at the shortest rope), a rope too long for the ground (it retracts on
## the way down), or a hook on a wall face hanging from the pushed-out anchor.

const DT := 1.0 / 60.0
const SECONDS := 6.0
const ANCHOR := Vector2(0.0, 24.0)
const MID_BODY := 0.9
const REEL_AT := 1.4
const REEL_FOR := 0.7

enum Mode { PLAIN, STEER, REEL, GROUND, PUSH_OUT }

var _mode: Mode = Mode.PLAIN
var _reeling: Array[bool] = []
var _attached: Array[bool] = []
var _anchor: Vector2 = ANCHOR


static func covers() -> Dictionary:
	return {
		"PlayerStats": ["swing_gravity_scale_falling", "swing_gravity_scale_rising", "swing_steer_acceleration", "swing_steer_speed"],
		"GrappleStats": ["reel_speed", "min_rope_length", "reel_momentum_gain", "reel_momentum_speed_cap", "descent_speed",
			"swing_ground_margin", "anchor_push_out_enabled", "anchor_push_out"],
	}


func setup() -> void:
	ppm = NEAR
	origin = Vector2(180.0, 228.0)
	match prop:
		"swing_steer_acceleration", "swing_steer_speed":
			_mode = Mode.STEER
			caption = "Side view: swinging with W held"
		"reel_speed", "min_rope_length", "reel_momentum_gain", "reel_momentum_speed_cap":
			_mode = Mode.REEL
			caption = "Side view: Shift held part-way through a swing"
		"descent_speed", "swing_ground_margin":
			_mode = Mode.GROUND
			caption = "Side view: a rope longer than the hook is high"
		"anchor_push_out_enabled", "anchor_push_out":
			_mode = Mode.PUSH_OUT
			origin = Vector2(110.0, 228.0)
			caption = "Side view: hooked on a wall face"
		_:
			caption = "Side view: a swing let go from level with the hook"


func paint() -> void:
	grid(10.0)
	ground()
	var path: PackedVector2Array = _simulate()
	if _mode == Mode.PUSH_OUT:
		draw_rect(Rect2(Vector2(0.0, 0.0), Vector2(w(0.0, 0.0).x, w(0.0, 0.0).y)), Color(INK, 0.18))
		draw_line(w(0.0, 40.0), w(0.0, 0.0), INK, 1.5)
		draw_circle(wv(ANCHOR), 3.0, INK)
		if _anchor != ANCHOR:
			dashed(wv(ANCHOR), wv(_anchor), ACCENT)
			draw_circle(wv(_anchor), 3.0, ACCENT)
			text(wv(_anchor) + Vector2(6.0, -6.0), "anchor %s m out" % num(fo("GrappleStats", "anchor_push_out")), ACCENT)
	else:
		draw_circle(wv(_anchor), 3.0, INK)
	if _mode == Mode.GROUND:
		var margin: float = fo("GrappleStats", "swing_ground_margin")
		dashed(w(-30.0, margin), w(30.0, margin), hl("swing_ground_margin", DIM))
		text(w(30.0, margin) + Vector2(0.0, -4.0), "margin %s m" % num(margin), hl("swing_ground_margin", DIM), HORIZONTAL_ALIGNMENT_RIGHT, 10)
	# The trail, coloured by what was happening.
	for i: int in range(1, path.size()):
		var color := Color(PATH, 0.55)
		if _reeling[i]:
			color = ACCENT
		elif not _attached[i]:
			color = Color(INK, 0.4)
		elif _mode == Mode.PLAIN and focus_any(["swing_gravity_scale_falling", "swing_gravity_scale_rising"]):
			var rising: bool = path[i].y > path[i - 1].y
			if rising == is_focus("swing_gravity_scale_rising"):
				color = ACCENT
		draw_line(wv(path[i - 1]), wv(path[i]), color, 1.5, true)
	var i_now: int = clampi(int(phase(SECONDS + 0.5) / DT), 0, path.size() - 1)
	var body: Vector2 = path[i_now]
	if _attached[i_now]:
		var hook: Vector2 = ANCHOR if _mode == Mode.PUSH_OUT else _anchor
		draw_line(wv(hook), wv(body), Color(INK, 0.8), 1.0, true)
	player_side(wv(body - Vector2(0.0, MID_BODY)))
	if _reeling[i_now]:
		text(Vector2(size.x - 10.0, 34.0), "Shift held: reeling at %s m/s" % num(fo("GrappleStats", "reel_speed")), ACCENT, HORIZONTAL_ALIGNMENT_RIGHT)
	elif _mode == Mode.REEL:
		text(Vector2(size.x - 10.0, 34.0), "detaches at %s m of rope" % num(fo("GrappleStats", "min_rope_length")), hl("min_rope_length", DIM), HORIZONTAL_ALIGNMENT_RIGHT)


## The body's mid-point over SECONDS, filling `_reeling` and `_attached` per sample.
func _simulate() -> PackedVector2Array:
	var g: float = fo("PlayerStats", "gravity")
	_anchor = ANCHOR
	var start := Vector2(-14.0, ANCHOR.y)
	match _mode:
		Mode.GROUND:
			start = Vector2(-ANCHOR.y + 0.5, ANCHOR.y)
		Mode.PUSH_OUT:
			if on("anchor_push_out_enabled"):
				_anchor = ANCHOR + Vector2(f("anchor_push_out"), 0.0)
			start = Vector2(_anchor.x + 16.0, ANCHOR.y - 2.0)
	var pos: Vector2 = start
	var vel := Vector2.ZERO
	var length: float = pos.distance_to(_anchor)
	var attached: bool = true
	var clear_length: float = _anchor.y - fo("GrappleStats", "swing_ground_margin") - MID_BODY
	var points := PackedVector2Array([pos])
	_reeling = [false]
	_attached = [true]
	var time: float = 0.0
	while time < SECONDS:
		var reeling: bool = attached and _mode == Mode.REEL and time >= REEL_AT and time < REEL_AT + REEL_FOR
		if attached:
			vel.y -= g * (fo("PlayerStats", "swing_gravity_scale_rising") if vel.y > 0.0 else fo("PlayerStats", "swing_gravity_scale_falling")) * DT
			if _mode == Mode.STEER and vel.length() > 0.01:
				var outward: Vector2 = (pos - _anchor).normalized()
				var tangent: Vector2 = (vel - outward * vel.dot(outward)).normalized()
				var along: float = vel.dot(tangent)
				if along < fo("PlayerStats", "swing_steer_speed"):
					vel += tangent * minf(fo("PlayerStats", "swing_steer_acceleration") * DT, fo("PlayerStats", "swing_steer_speed") - along)
		else:
			vel.y -= g * (fo("PlayerStats", "fall_gravity_scale") if vel.y < 0.0 else 1.0) * DT
		var length_before: float = length
		if reeling:
			length -= fo("GrappleStats", "reel_speed") * DT
		if _mode == Mode.GROUND and attached and pos.y < _anchor.y and vel.y < 0.0 and length > clear_length:
			length = maxf(length - fo("GrappleStats", "descent_speed") * DT, clear_length)
		pos += vel * DT
		if attached:
			var offset: Vector2 = pos - _anchor
			var outward: Vector2 = offset.normalized()
			if reeling:
				vel = _reel_momentum(vel, outward, length_before, length)
			if offset.length() > length:
				pos = _anchor + outward * length
				var out_speed: float = vel.dot(outward)
				if out_speed > 0.0:
					vel -= outward * out_speed
			if length <= fo("GrappleStats", "min_rope_length"):
				attached = false
		if pos.y < MID_BODY:
			pos.y = MID_BODY
			vel = Vector2(vel.x * 0.9, 0.0)
			attached = false
		time += DT
		points.append(pos)
		_reeling.append(reeling)
		_attached.append(attached)
	return points


## SwingRope._reel_momentum in 2D.
func _reel_momentum(vel: Vector2, outward: Vector2, length_before: float, length_after: float) -> Vector2:
	var radial: float = vel.dot(outward)
	var sideways: Vector2 = vel - outward * radial
	var before: float = sideways.length()
	var gain: float = 1.0 + (length_before / maxf(length_after, 0.001) - 1.0) * fo("GrappleStats", "reel_momentum_gain")
	var after: float = minf(before * gain, maxf(before, fo("GrappleStats", "reel_momentum_speed_cap")))
	if before > 0.001:
		sideways *= after / before
	radial = minf(radial, -fo("GrappleStats", "reel_speed"))
	return sideways + outward * radial
