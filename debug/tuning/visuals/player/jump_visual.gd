extends TuningVisual
## Debug: side view of a running jump: held to the top with a double jump there, and a tapped jump (released early)
## as a ghost. Rising parts of the arc use `gravity`, falling parts `gravity * fall_gravity_scale`.

const DT := 1.0 / 120.0
const TAP_RELEASE := 0.08

var _double_index: int = -1


static func covers() -> Dictionary:
	return {"PlayerStats": ["move_speed", "jump_speed", "double_jump_factor", "jump_release_cut", "gravity", "fall_gravity_scale"]}


func setup() -> void:
	ppm = BODY
	origin = Vector2(24.0, 200.0)
	caption = "Side view: held jump, double jump at the top; tap = ghost"


func paint() -> void:
	grid(5.0)
	ground()
	var tap: PackedVector2Array = _simulate(TAP_RELEASE, false)
	var held: PackedVector2Array = _simulate(INF, true)
	var tap_px := PackedVector2Array()
	for p: Vector2 in tap:
		tap_px.append(wv(p))
	draw_polyline(tap_px, hl("jump_release_cut", FAINT), 2.0 if is_focus("jump_release_cut") else 1.0, true)
	for i: int in range(1, held.size()):
		var falling: bool = held[i].y < held[i - 1].y
		var color: Color = PATH
		if is_focus("gravity") or (falling and is_focus("fall_gravity_scale")):
			color = ACCENT
		if i >= _double_index and _double_index > 0 and focus_any(["double_jump_factor"]):
			color = ACCENT
		draw_line(wv(held[i - 1]), wv(held[i]), color, 2.0, true)
	# Apex of a single held jump.
	var g: float = maxf(f("gravity"), 0.01)
	var apex: float = f("jump_speed") * f("jump_speed") / (2.0 * g)
	var apex_x: float = f("move_speed") * f("jump_speed") / g
	measure(w(apex_x, 0.0), w(apex_x, apex), "%s m" % num(apex), hl("jump_speed", DIM))
	if is_focus("jump_release_cut"):
		var tap_top: float = 0.0
		for p: Vector2 in tap:
			tap_top = maxf(tap_top, p.y)
		text(w(2.0, tap_top) + Vector2(0.0, -6.0), "tap: %s m" % num(tap_top), ACCENT)
	if _double_index > 0:
		draw_circle(wv(held[_double_index]), 3.0, hl("double_jump_factor", INK))
	# The runner.
	var total: float = held.size() * DT + 0.7
	var i: int = clampi(int(phase(total) / DT), 0, held.size() - 1)
	var at: Vector2 = wv(held[i])
	player_side(at)
	if is_focus("move_speed"):
		arrow(at + Vector2(0.0, -PLAYER_HEIGHT * ppm * 0.5), at + Vector2(f("move_speed") * 0.25 * ppm, -PLAYER_HEIGHT * ppm * 0.5), ACCENT)
		text(at + Vector2(6.0, -PLAYER_HEIGHT * ppm - 4.0), "%s m/s" % num(f("move_speed")), ACCENT)


## Positions (metres) of a jump from the origin, released at `release_time` and double jumping at the top if asked.
func _simulate(release_time: float, with_double: bool) -> PackedVector2Array:
	var g: float = f("gravity")
	var pos := Vector2.ZERO
	var vel := Vector2(f("move_speed"), f("jump_speed"))
	var released: bool = false
	var doubled: bool = false
	var time: float = 0.0
	var points := PackedVector2Array([pos])
	if with_double:
		_double_index = -1
	while time < 4.0:
		if not released and time >= release_time and vel.y > 0.0:
			vel.y *= f("jump_release_cut")
			released = true
		if with_double and not doubled and vel.y <= 0.0:
			vel.y = f("jump_speed") * f("double_jump_factor")
			doubled = true
			_double_index = points.size() - 1
		var g_share: float = f("fall_gravity_scale") if vel.y < 0.0 else 1.0
		vel.y -= g * g_share * DT
		pos += vel * DT
		time += DT
		if pos.y <= 0.0:
			points.append(Vector2(pos.x, 0.0))
			break
		points.append(pos)
	return points
