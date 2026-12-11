extends TuningVisual
## Debug: the dynamic FOV. Left, the camera's view cone from above, widening with speed and kicked wider by a launch, a
## surge or bullet time. Right, the extra FOV against speed (0 before `fov_start_speed`, `fov_max_extra` from
## `fov_full_speed`), with the current speed as a dot. The view follows its target at `fov_smoothing`; a kick fades at
## `fov_kick_decay`.

const BASE_FOV := 90.0
const GRAPH := Rect2(200.0, 60.0, 145.0, 110.0)
const TOP_SPEED := 70.0
const PERIOD := 6.0

const KICKS: Dictionary = {
	"launch_fov_kick": ["CameraFeel", "launch_fov_kick", "launch"],
	"bullet_time_fov_kick": ["GrappleStats", "bullet_time_fov_kick", "bullet time"],
	"surge_fov_kick": ["JetStats", "surge_fov_kick", "surge"],
}


static func covers() -> Dictionary:
	return {
		"CameraFeel": ["fov_max_extra", "fov_start_speed", "fov_full_speed", "fov_smoothing", "fov_kick_decay", "launch_fov_kick"],
		"GrappleStats": ["bullet_time_fov_kick"],
		"JetStats": ["surge_fov_kick"],
	}


func setup() -> void:
	units = Units.NONE
	caption = "View cone from above; extra FOV against speed"


func paint() -> void:
	var feel: Resource = other("CameraFeel")
	var kick_mode: bool = KICKS.has(prop) or prop == "fov_kick_decay"
	# Speed over the loop, the smoothed FOV and the kick, simulated up to now.
	var smoothing: float = float(feel.get("fov_smoothing"))
	var decay: float = float(feel.get("fov_kick_decay"))
	var kick_size: float = _kick_size()
	var now: float = phase(PERIOD)
	var fov_extra: float = 0.0
	var kick: float = 0.0
	var speed: float = 0.0
	var time: float = 0.0
	var dt: float = 1.0 / 60.0
	while time <= now:
		speed = 25.0 if kick_mode else TOP_SPEED * (0.5 - 0.5 * cos(TAU * time / PERIOD))
		fov_extra += (_target(feel, speed) - fov_extra) * (1.0 - exp(-smoothing * dt))
		if kick_mode and absf(fmod(time, 2.0)) < dt:
			kick = kick_size
		kick *= exp(-decay * dt)
		time += dt
	# The cone.
	var eye := Vector2(90.0, 205.0)
	var half: float = deg_to_rad((BASE_FOV + fov_extra + kick) * 0.5)
	wedge(eye, 110.0, -PI * 0.5 - half, -PI * 0.5 + half, Color(PATH, 0.18))
	var base_half: float = deg_to_rad(BASE_FOV * 0.5)
	for side: float in [-1.0, 1.0]:
		dashed(eye, eye + Vector2.from_angle(-PI * 0.5 + side * base_half) * 110.0, FAINT)
		draw_line(eye, eye + Vector2.from_angle(-PI * 0.5 + side * half) * 110.0, ACCENT if kick > 0.2 else PATH, 1.5, true)
	draw_circle(eye, 4.0, INK)
	text(eye + Vector2(0.0, 18.0), "+%s°  at %s m/s" % [num(fov_extra + kick), num(speed)], INK, HORIZONTAL_ALIGNMENT_CENTER)
	if kick_mode:
		text(Vector2(size.x - 10.0, 34.0), "%s kick %s°, fading at %s/s" % [KICKS.get(prop, ["", "", "a"])[2], num(kick_size), num(decay)], ACCENT, HORIZONTAL_ALIGNMENT_RIGHT)
		return
	# The curve.
	var max_extra: float = maxf(float(feel.get("fov_max_extra")), 0.01)
	graph_frame(GRAPH, TOP_SPEED, max_extra, "m/s", "°")
	var points := PackedVector2Array()
	for i: int in 61:
		var s: float = TOP_SPEED * i / 60.0
		points.append(graph_pt(GRAPH, TOP_SPEED, max_extra, s, _target(feel, s)))
	draw_polyline(points, ACCENT if focus_any(["fov_max_extra", "fov_start_speed", "fov_full_speed"]) else PATH, 2.0, true)
	draw_circle(graph_pt(GRAPH, TOP_SPEED, max_extra, speed, fov_extra), 3.0, INK)


func _target(feel: Resource, speed: float) -> float:
	var start: float = float(feel.get("fov_start_speed"))
	var full: float = maxf(float(feel.get("fov_full_speed")), start + 0.01)
	return float(feel.get("fov_max_extra")) * clampf((speed - start) / (full - start), 0.0, 1.0)


func _kick_size() -> float:
	if KICKS.has(prop):
		var entry: Array = KICKS[prop]
		return float(other(entry[0]).get(entry[1]))
	return float(other("CameraFeel").get("launch_fov_kick"))
