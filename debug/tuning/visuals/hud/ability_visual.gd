extends TuningVisual
## Debug: the ability indicators at 1:1 (before HUD scale), drawn with the live look: S, L and T flash in turn, fading
## over `ability_flash_seconds`, and T then shows the throw's time-left outline running down.

const LETTERS: Array[String] = ["S", "L", "T"]
const PERIOD := 3.0


static func covers() -> Dictionary:
	return {"HudStats": ["ability_size", "ability_corner_radius", "ability_gap", "ability_color", "ability_flash_color",
		"ability_flash_seconds", "ability_letter_color", "ability_letter_size", "throw_outline_width"]}


func setup() -> void:
	units = Units.PIXELS
	caption = "Ability indicators, each used in turn"


func paint() -> void:
	var box_size: Vector2 = stats.get("ability_size")
	var gap: float = f("ability_gap")
	var total: float = box_size.x * 3.0 + gap * 2.0
	var start := Vector2((size.x - total) * 0.5, (size.y - box_size.y) * 0.5)
	var cycle: float = phase(PERIOD)
	var style := StyleBoxFlat.new()
	style.set_corner_radius_all(int(f("ability_corner_radius")))
	style.anti_aliasing = true
	for i: int in 3:
		var rect := Rect2(start + Vector2((box_size.x + gap) * i, 0.0), box_size)
		var since: float = cycle - i * 0.8
		var flash: float = 0.0
		if since >= 0.0:
			flash = clampf(1.0 - since / maxf(f("ability_flash_seconds"), 0.01), 0.0, 1.0)
		style.bg_color = col("ability_color").lerp(col("ability_flash_color"), flash * flash)
		draw_style_box(style, rect)
		var font_size: int = int(f("ability_letter_size"))
		var baseline: float = rect.position.y + (rect.size.y + _font.get_ascent(font_size) - _font.get_descent(font_size)) * 0.5
		draw_string(_font, Vector2(rect.position.x, baseline), LETTERS[i], HORIZONTAL_ALIGNMENT_CENTER, rect.size.x, font_size, col("ability_letter_color"))
		if i == 2 and since >= 0.0 and since < 1.2:
			var width: float = f("throw_outline_width")
			var outer: Rect2 = rect.grow(width * 0.5)
			var path: PackedVector2Array = RoundedRectPath.tail(outer, f("ability_corner_radius") + width * 0.5, 1.0 - since / 1.2)
			if path.size() >= 2:
				draw_polyline(path, col("ability_flash_color"), width, true)
	if focus_any(["ability_gap"]):
		measure(start + Vector2(box_size.x, box_size.y + 10.0), start + Vector2(box_size.x + gap, box_size.y + 10.0), "%s px" % num(gap), ACCENT, Vector2(-8.0, 16.0))
