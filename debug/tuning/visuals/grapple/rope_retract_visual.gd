extends TuningVisual
## Debug: side view of the rope retract, run by the game's own RopeSim from the live values. The hook lets go of a
## point up and ahead; the loose end springs back to the hand, the slack whipping about, until `rope_retract_max_time`.

const DT := 1.0 / 60.0
const HAND := Vector3(0.0, 0.9, 0.0)
const END := Vector3(13.0, 8.0, 0.0)

var _sim: RopeSim = null
var _steps: int = 0


static func covers() -> Dictionary:
	return {"GrappleStats": ["rope_retract_stiffness", "rope_retract_damping", "rope_retract_speed", "rope_retract_whip",
		"rope_retract_gravity", "rope_retract_max_time"]}


func setup() -> void:
	ppm = BODY
	origin = Vector2(70.0, 215.0)
	caption = "Side view: the rope springing back after a release"


func paint() -> void:
	grid(5.0)
	ground()
	var max_time: float = f("rope_retract_max_time")
	var period: float = max_time + 0.8
	var wanted: int = int(phase(period) / DT)
	if _sim == null or wanted < _steps:
		_sim = RopeSim.new()
		_sim.begin(HAND, END, maxi(int(f("rope_segments")), 2), f("rope_retract_whip"))
		_steps = 0
	while _steps < wanted and _steps * DT < max_time:
		_sim.step(DT, HAND, f("rope_retract_stiffness"), f("rope_retract_damping"), f("rope_retract_speed"), f("rope_retract_gravity"))
		_steps += 1
	draw_circle(_px(END), 3.0, Color(INK, 0.4))
	text(_px(END) + Vector2(6.0, -4.0), "let go here", DIM, HORIZONTAL_ALIGNMENT_LEFT, 10)
	player_side(origin)
	var cut: bool = _steps * DT >= max_time
	if not cut:
		var line := PackedVector2Array()
		for p: Vector3 in _sim.points:
			line.append(_px(p))
		draw_polyline(line, ACCENT, 1.5, true)
		draw_circle(line[line.size() - 1], 2.5, col("tip_color"))
	text(Vector2(size.x - 10.0, 34.0), "%s s%s" % [num(minf(_steps * DT, max_time)), "  (cut off)" if cut else ""], hl("rope_retract_max_time", DIM), HORIZONTAL_ALIGNMENT_RIGHT)


func _px(p: Vector3) -> Vector2:
	return w(p.x, p.y)
