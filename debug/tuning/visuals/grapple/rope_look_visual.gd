extends TuningVisual
## Debug: side view of the rope as GrappleRope shapes it: sagging while the tip flies, then wobbling after the bite and
## settling. The inset in the corner shows the rope's width and the tip at 3x the CLOSE scale, since both are a
## few centimetres.

const HAND := Vector2(0.0, 0.9)
const HIT := Vector2(15.0, 9.0)
const FLY_TIME := 0.35
const INSET := Rect2(250.0, 26.0, 100.0, 70.0)
const INSET_PPM := 144.0


static func covers() -> Dictionary:
	return {"GrappleStats": ["rope_width", "rope_color", "rope_segments", "rope_flight_sag", "rope_wobble_amount", "rope_wobble_decay",
		"rope_wobble_frequency", "rope_wobble_waves", "tip_radius", "tip_color"]}


func setup() -> void:
	ppm = BODY
	origin = Vector2(40.0, 215.0)
	caption = "Side view: fire, bite, wobble"


func paint() -> void:
	grid(5.0)
	ground()
	player_side(origin)
	var period: float = FLY_TIME + 2.2
	var time: float = phase(period)
	var flying: bool = time < FLY_TIME
	var to: Vector2 = HAND.lerp(HIT, time / FLY_TIME) if flying else HIT
	var since_bite: float = maxf(time - FLY_TIME, 0.0)
	var wobble: float = 0.0 if flying else exp(-f("rope_wobble_decay") * since_bite)
	var offset: Vector2 = to - HAND
	var length: float = offset.length()
	var curve_length: float = minf(length, GrappleRope.MAX_CURVE_LENGTH)
	var side: Vector2 = offset.normalized().orthogonal()
	var amplitude: float = f("rope_wobble_amount") * curve_length * wobble
	var segments: int = maxi(int(f("rope_segments")), 1)
	var points := PackedVector2Array()
	for i: int in segments + 1:
		var s: float = float(i) / segments
		var envelope: float = sin(PI * s)
		var p: Vector2 = HAND + offset * s
		if flying:
			p.y -= f("rope_flight_sag") * curve_length * envelope
		var wave: float = s * f("rope_wobble_waves") * TAU - t * f("rope_wobble_frequency")
		p += side * cos(wave) * amplitude * envelope
		points.append(wv(p))
	var rope_color: Color = col("rope_color")
	var width: float = maxf(f("rope_width") * ppm, 1.0)
	draw_polyline(points, rope_color, width, true)
	if is_focus("rope_segments"):
		for p: Vector2 in points:
			draw_circle(p, 2.0, ACCENT)
	draw_circle(wv(to), maxf(f("tip_radius") * ppm, 1.5), col("tip_color"))
	if not flying:
		draw_circle(wv(HIT), 2.0, INK)
	# The inset: rope and tip at a large scale.
	draw_rect(INSET, Color(BG.lightened(0.04), 1.0))
	draw_rect(INSET, FAINT, false, 1.0)
	var mid: Vector2 = INSET.get_center() + Vector2(14.0, 0.0)
	draw_line(Vector2(INSET.position.x + 4.0, mid.y), mid, rope_color, maxf(f("rope_width") * INSET_PPM, 1.0))
	draw_circle(mid, f("tip_radius") * INSET_PPM, col("tip_color"))
	text(INSET.position + Vector2(4.0, INSET.size.y - 6.0), "10 cm = %d px" % int(0.1 * INSET_PPM), DIM, HORIZONTAL_ALIGNMENT_LEFT, 10)
	text(Vector2(size.x - 10.0, size.y - 10.0), "flying" if flying else "bit %s s ago" % num(since_bite), DIM, HORIZONTAL_ALIGNMENT_RIGHT, 10)
