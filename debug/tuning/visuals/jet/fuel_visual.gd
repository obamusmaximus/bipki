extends TuningVisual
## Debug: the fuel tank over a minute of play. Thrust (surge or afterburner, the blue bars) drains it at one second
## per second from `fuel_seconds`; after thrust ends it waits `fuel_refill_delay`, then refills a whole tank in
## `fuel_refill_time`. An empty tank cuts the thrust.

const GRAPH := Rect2(40.0, 44.0, 300.0, 140.0)
const SECONDS := 60.0
const DT := 1.0 / 20.0
## Thrust held from, to (s).
const BURNS: Array[Vector2] = [Vector2(2.0, 14.0), Vector2(16.0, 22.0), Vector2(30.0, 52.0)]


static func covers() -> Dictionary:
	return {"JetStats": ["fuel_seconds", "fuel_refill_delay", "fuel_refill_time"]}


func setup() -> void:
	units = Units.NONE
	caption = "Fuel over a minute of surging"


func paint() -> void:
	var tank: float = maxf(f("fuel_seconds"), 0.1)
	graph_frame(GRAPH, SECONDS, tank, "s", "s of thrust")
	var fuel: float = tank
	var wait: float = 0.0
	var points := PackedVector2Array()
	var time: float = 0.0
	var lane_y: float = GRAPH.end.y + 24.0
	while time <= SECONDS:
		points.append(graph_pt(GRAPH, SECONDS, tank, time, fuel))
		var held: bool = false
		for burn: Vector2 in BURNS:
			held = held or (time >= burn.x and time < burn.y)
		if held and fuel > 0.0:
			fuel = maxf(fuel - DT, 0.0)
			wait = f("fuel_refill_delay")
			var x: float = graph_pt(GRAPH, SECONDS, tank, time, 0.0).x
			draw_line(Vector2(x, lane_y - 4.0), Vector2(x, lane_y + 4.0), PATH, 2.0)
		elif wait > 0.0:
			wait -= DT
		else:
			fuel = minf(fuel + tank / maxf(f("fuel_refill_time"), 0.01) * DT, tank)
		time += DT
	draw_polyline(points, ACCENT, 2.0, true)
	text(Vector2(GRAPH.position.x, lane_y + 18.0), "thrust held", PATH, HORIZONTAL_ALIGNMENT_LEFT, 10)
	var cursor: float = graph_pt(GRAPH, SECONDS, tank, fmod(t * 6.0, SECONDS), 0.0).x
	draw_line(Vector2(cursor, GRAPH.position.y), Vector2(cursor, GRAPH.end.y), Color(INK, 0.25))
