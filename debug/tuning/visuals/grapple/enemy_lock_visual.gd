extends TuningVisual
## Debug: the view through the crosshair, as angles. Two drones (radius 1 m) drift across, one near and one far. A
## drone locks when its centre is within `enemy_snap_degrees` plus the angle its own size covers: the ring around each
## drone is that zone, so the far drone's zone is mostly the snap angle and the near one's mostly its size.

const PX_PER_DEGREE := 6.0
const DISTANCES: Array[float] = [12.0, 60.0]
const BODY_RADIUS := 1.0


static func covers() -> Dictionary:
	return {"GrappleStats": ["enemy_snap_degrees"]}


func setup() -> void:
	units = Units.NONE
	caption = "The view: crosshair in the middle, 10° grid"


func paint() -> void:
	var center: Vector2 = size * 0.5
	var step: float = 10.0 * PX_PER_DEGREE
	var x: float = fposmod(center.x, step)
	while x < size.x:
		draw_line(Vector2(x, 0.0), Vector2(x, size.y), GRID)
		x += step
	var y: float = fposmod(center.y, step)
	while y < size.y:
		draw_line(Vector2(0.0, y), Vector2(size.x, y), GRID)
		y += step
	var snap: float = f("enemy_snap_degrees")
	for i: int in DISTANCES.size():
		var distance: float = DISTANCES[i]
		var size_deg: float = rad_to_deg(asin(minf(BODY_RADIUS / distance, 1.0)))
		var drift: float = sin(t * 0.7 + i * 1.7) * 22.0
		var at: Vector2 = center + Vector2(drift, (i * 2 - 1) * 4.0) * PX_PER_DEGREE
		var off_deg: float = (at - center).length() / PX_PER_DEGREE
		var locked: bool = off_deg <= snap + size_deg
		ring(at, (snap + size_deg) * PX_PER_DEGREE, Color(ACCENT if locked else PATH, 0.6), 1.0)
		draw_circle(at, size_deg * PX_PER_DEGREE, ENEMY)
		text(at + Vector2(0.0, (snap + size_deg) * PX_PER_DEGREE + 12.0), "%s m%s" % [num(distance), ": locked" if locked else ""], ACCENT if locked else DIM, HORIZONTAL_ALIGNMENT_CENTER, 10)
	# The crosshair.
	draw_circle(center, 2.0, INK)
	ring(center, 6.0, INK, 1.0)
	text(Vector2(size.x - 10.0, 34.0), "snap %s° + the drone's own size" % num(snap), ACCENT, HORIZONTAL_ALIGNMENT_RIGHT)
