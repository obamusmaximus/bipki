extends TuningVisual
## Debug: side view of the edge probes. The body (radius `edge_body_radius`) walks at a ledge; the probes reach
## `edge_reach` past its surface, and a ledge whose top is between `ledge_min_height` and `ledge_max_height` counts as
## climbable. The ledge rises and falls so both cases show.


static func covers() -> Dictionary:
	return {"PlayerStats": ["edge_reach", "ledge_min_height", "ledge_max_height", "edge_body_radius"]}


func setup() -> void:
	ppm = CLOSE
	origin = Vector2(90.0, 205.0)
	caption = "Side view: probing a ledge ahead"


func paint() -> void:
	grid(0.5)
	ground()
	var r: float = f("edge_body_radius")
	var reach: float = f("edge_reach")
	var low: float = f("ledge_min_height")
	var high: float = f("ledge_max_height")
	var ledge_h: float = lerpf(0.1, high + 0.6, 0.5 - 0.5 * cos(t * 0.8))
	var ledge_x: float = r + reach * 0.7
	var climbable: bool = ledge_h >= low and ledge_h <= high
	# The climbable band.
	var band_top: Vector2 = w(r, high)
	draw_rect(Rect2(band_top, Vector2(reach * ppm, (high - low) * ppm)), Color(hl("ledge_min_height", ACCENT) if focus_any(["ledge_min_height", "ledge_max_height"]) else PATH, 0.14))
	measure(w(r + reach + 0.15, 0.0), w(r + reach + 0.15, low), "min %s" % num(low), hl("ledge_min_height", DIM))
	measure(w(r + reach + 0.55, 0.0), w(r + reach + 0.55, high), "max %s" % num(high), hl("ledge_max_height", DIM))
	# The ledge.
	var top: Vector2 = w(ledge_x, ledge_h)
	draw_rect(Rect2(top, Vector2(size.x - top.x, ledge_h * ppm)), GOOD if climbable else Color(INK, 0.35))
	# The body: a capsule seen side on, with its radius marked.
	player_side(origin, Color(INK, 0.85))
	var mid: Vector2 = w(0.0, PLAYER_HEIGHT * 0.5)
	measure(mid, mid + Vector2(r * ppm, 0.0), "r %s" % num(r), hl("edge_body_radius", BG), Vector2(-4.0, -6.0))
	# The probes.
	for h: float in [low, (low + high) * 0.5, high]:
		var from: Vector2 = w(r, h)
		arrow(from, from + Vector2(reach * ppm, 0.0), hl("edge_reach", PATH), 1.5, 5.0)
	text(w(r, high) + Vector2(0.0, -8.0), "reach %s m" % num(reach), hl("edge_reach", PATH))
	text(Vector2(size.x - 10.0, 34.0), "ledge %s m: %s" % [num(ledge_h), "climbable" if climbable else "not climbable"], GOOD if climbable else DIM, HORIZONTAL_ALIGNMENT_RIGHT)
