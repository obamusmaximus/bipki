extends TuningVisual
## Debug: a key held for different lengths of time against a hold threshold. Presses shorter than the threshold are a
## tap, longer ones a hold: RMB on an enemy launches at it or throws it (`throw_hold_time`), the jet key toggles hover
## or surges (`surge_hold_time`).

const PRESSES: Array[float] = [0.12, 0.35, 0.8]
const SECONDS := 1.2
const LANES := Rect2(70.0, 50.0, 270.0, 150.0)


static func covers() -> Dictionary:
	return {"GrappleStats": ["throw_hold_time"], "JetStats": ["surge_hold_time"]}


func setup() -> void:
	units = Units.NONE
	caption = "Key presses of three lengths"


func paint() -> void:
	var threshold: float = f(prop)
	var tap: String = "launch at it" if stats is GrappleStats else "hover on / off"
	var hold: String = "throw" if stats is GrappleStats else "surge (with WASD)"
	var lane_h: float = LANES.size.y / PRESSES.size()
	var now: float = phase(SECONDS + 0.4)
	for i: int in PRESSES.size():
		var y: float = LANES.position.y + lane_h * i + lane_h * 0.5
		var length: float = PRESSES[i]
		var held: float = minf(now, length)
		draw_line(Vector2(LANES.position.x, y), Vector2(LANES.end.x, y), FAINT)
		draw_rect(Rect2(LANES.position.x, y - 7.0, _x(length) - LANES.position.x, 14.0), Color(INK, 0.15))
		var is_hold: bool = length >= threshold
		var color: Color = ACCENT if is_hold else PATH
		draw_rect(Rect2(LANES.position.x, y - 7.0, _x(held) - LANES.position.x, 14.0), color)
		text(Vector2(LANES.position.x - 6.0, y + 4.0), "%s s" % num(length), INK, HORIZONTAL_ALIGNMENT_RIGHT, 10)
		if now >= minf(length, threshold):
			text(Vector2(_x(length) + 6.0, y + 4.0), hold if is_hold else tap, color, HORIZONTAL_ALIGNMENT_LEFT, 10)
	var tx: float = _x(threshold)
	draw_line(Vector2(tx, LANES.position.y - 6.0), Vector2(tx, LANES.end.y), ACCENT, 1.5)
	text(Vector2(tx, LANES.position.y - 10.0), "%s s" % num(threshold), ACCENT, HORIZONTAL_ALIGNMENT_CENTER)
	var cursor: float = _x(minf(now, SECONDS))
	draw_line(Vector2(cursor, LANES.position.y), Vector2(cursor, LANES.end.y), Color(INK, 0.3), 1.0)
	text(Vector2(LANES.end.x, LANES.end.y + 16.0), "%s s" % num(SECONDS), DIM, HORIZONTAL_ALIGNMENT_RIGHT, 10)


func _x(seconds: float) -> float:
	return LANES.position.x + clampf(seconds / SECONDS, 0.0, 1.0) * LANES.size.x
