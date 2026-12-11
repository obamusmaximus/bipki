extends TuningVisual
## Debug: a 90 by 60 degree patch of the night sky above the horizon, looking toward the moon: the gradient from
## `horizon_color` to `zenith_color` over `horizon_band`, the moon disc (`moon_disc_size` degrees across) at
## `moon_elevation` with its halo, and the stars (density, grid, size, brightness, fading toward the horizon).
## 4 px per degree; the stars are approximated per cell like the sky shader.

const PX_PER_DEGREE := 4.0

var _stars: PackedVector3Array = PackedVector3Array() # x, y in px, z: size share
var _stars_key: String = ""


static func covers() -> Dictionary:
	return {"NightStats": ["zenith_color", "horizon_color", "horizon_band", "moon_disc_size", "moon_disc_color", "moon_halo", "moon_halo_tightness",
		"star_density", "star_grid", "star_size", "star_brightness", "star_fade", "fog_sky_affect"]}


func setup() -> void:
	units = Units.NONE
	caption = "The sky above the horizon, toward the moon"


func paint() -> void:
	var horizon_y: float = size.y - 8.0
	var zenith: Color = col("zenith_color")
	var horizon: Color = col("horizon_color")
	var band: float = maxf(f("horizon_band"), 0.01)
	var strips: int = 60
	for i: int in strips:
		var y0: float = horizon_y - (horizon_y / strips) * (i + 1)
		var elevation: float = (horizon_y - y0) / PX_PER_DEGREE
		var k: float = clampf(sin(deg_to_rad(elevation)) / band, 0.0, 1.0)
		var color: Color = horizon.lerp(zenith, k)
		color = color.lerp(horizon, f("fog_sky_affect") * (1.0 - k))
		draw_rect(Rect2(0.0, y0, size.x, horizon_y / strips + 1.0), color)
	draw_rect(Rect2(0.0, horizon_y, size.x, size.y - horizon_y), horizon.darkened(0.4))
	_draw_stars(horizon_y)
	# Moon and halo.
	var moon := Vector2(size.x * 0.5, horizon_y - fo("NightStats", "moon_elevation") * PX_PER_DEGREE)
	var disc_r: float = f("moon_disc_size") * 0.5 * PX_PER_DEGREE
	var halo: float = f("moon_halo")
	var tight: float = maxf(f("moon_halo_tightness"), 1.0)
	for k: int in 10:
		var r: float = disc_r + (k + 1) * 600.0 / tight
		draw_circle(moon, r, Color(col("moon_disc_color"), halo * 0.06 * (1.0 - k / 10.0)))
	draw_circle(moon, maxf(disc_r, 1.0), col("moon_disc_color"))
	text(Vector2(size.x - 10.0, 34.0), "moon %s° across" % num(f("moon_disc_size")), hl("moon_disc_size", DIM), HORIZONTAL_ALIGNMENT_RIGHT)


func _draw_stars(horizon_y: float) -> void:
	var cell_px: float = maxf(rad_to_deg(1.0 / maxf(f("star_grid"), 1.0)) * PX_PER_DEGREE, 1.0)
	var key: String = "%s|%s|%s" % [f("star_density"), cell_px, f("star_size")]
	if key != _stars_key:
		_stars_key = key
		_stars.clear()
		var cols: int = int(size.x / cell_px) + 1
		var rows: int = int(horizon_y / cell_px) + 1
		var density: float = f("star_density")
		for cx: int in cols:
			for cy: int in rows:
				var h: float = fposmod(sin(cx * 12.9898 + cy * 78.233) * 43758.5453, 1.0)
				if h < density:
					var jitter := Vector2(fposmod(h * 91.7, 1.0), fposmod(h * 57.3, 1.0))
					_stars.append(Vector3((cx + jitter.x) * cell_px, (cy + jitter.y) * cell_px, 1.0))
	var size_px: float = maxf(f("star_size") * cell_px * 2.0, 0.5)
	var fade: float = maxf(f("star_fade"), 0.001)
	for s: Vector3 in _stars:
		if s.y >= horizon_y:
			continue
		var elevation: float = (horizon_y - s.y) / PX_PER_DEGREE
		var k: float = clampf(sin(deg_to_rad(elevation)) / fade, 0.0, 1.0)
		var twinkle: float = 0.8 + 0.2 * sin(t * 3.0 + s.x * 0.37)
		draw_circle(Vector2(s.x, s.y), size_px, Color(1.0, 1.0, 1.0, clampf(f("star_brightness") * k * twinkle, 0.0, 1.0)))
