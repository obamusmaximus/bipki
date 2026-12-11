extends TuningVisual
## Debug: damage numbers at 1:1 (before HUD scale): hits of 15, 35 and 60 rise and fade over `damage_number_lifetime`
## at `damage_number_rise`, sized between `damage_number_size` and `damage_number_big_size` by how close they are to
## `damage_number_big_at`; the last one kills.

const HITS: Array[float] = [15.0, 35.0, 60.0]


static func covers() -> Dictionary:
	return {"HudStats": ["damage_numbers_enabled", "damage_number_size", "damage_number_big_at", "damage_number_big_size",
		"damage_number_lifetime", "damage_number_rise", "damage_number_color", "damage_number_kill_color"]}


func setup() -> void:
	units = Units.PIXELS
	caption = "Three hits on a drone; the last one kills"


func paint() -> void:
	if not on("damage_numbers_enabled"):
		text(size * 0.5, "damage numbers off", ACCENT, HORIZONTAL_ALIGNMENT_CENTER, 14)
		return
	var lifetime: float = maxf(f("damage_number_lifetime"), 0.05)
	var cycle: float = phase(HITS.size() * 0.5 + lifetime + 0.3)
	for i: int in HITS.size():
		var x: float = 80.0 + i * 100.0
		var base := Vector2(x, 200.0)
		drone(base + Vector2(0.0, 12.0), Color(ENEMY, 0.4))
		var since: float = cycle - i * 0.5
		if since < 0.0 or since > lifetime:
			continue
		var damage: float = HITS[i]
		var k: float = clampf(damage / maxf(f("damage_number_big_at"), 0.01), 0.0, 1.0)
		var font_size: int = int(lerpf(f("damage_number_size"), f("damage_number_big_size"), k))
		var color: Color = col("damage_number_kill_color") if i == HITS.size() - 1 else col("damage_number_color")
		color.a *= 1.0 - since / lifetime
		var at: Vector2 = base + Vector2(0.0, -f("damage_number_rise") * since)
		draw_string_outline(_font, at - Vector2(60.0, 0.0), num(damage), HORIZONTAL_ALIGNMENT_CENTER, 120.0, font_size, 4, Color(0.0, 0.0, 0.0, color.a * 0.8))
		draw_string(_font, at - Vector2(60.0, 0.0), num(damage), HORIZONTAL_ALIGNMENT_CENTER, 120.0, font_size, color)
