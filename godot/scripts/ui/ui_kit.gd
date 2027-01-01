class_name UiKit
extends RefCounted
## Shared premium UI drawing helpers.

static func font() -> Font:
	return ThemeDB.fallback_font

static func text(ci: CanvasItem, pos: Vector2, value: String, size: int, color: Color) -> void:
	ci.draw_string(font(), pos + Vector2(2, 2), value, HORIZONTAL_ALIGNMENT_LEFT, -1, size, Color(0, 0, 0, 0.65))
	ci.draw_string(font(), pos, value, HORIZONTAL_ALIGNMENT_LEFT, -1, size, color)

static func panel(ci: CanvasItem, rect: Rect2, fill: Color) -> void:
	ci.draw_rect(rect, fill)
	ci.draw_rect(rect, Color(0.2, 0.9, 1, 0.55), false, 2.0)

static func button(ci: CanvasItem, rect: Rect2, label: String, primary: bool, enabled: bool = true) -> void:
	var fill := Color(1, 0.72, 0.12) if primary else Color(0.05, 0.18, 0.32, 0.94)
	if not enabled:
		fill = Color(0.25, 0.28, 0.32, 0.8)
	ci.draw_rect(Rect2(rect.position + Vector2(0, 5), rect.size), Color(0, 0, 0, 0.45))
	ci.draw_rect(rect, fill)
	ci.draw_rect(rect, Color(1, 1, 1, 0.75), false, 2.0)
	var col := Color(0.08, 0.08, 0.1) if primary and enabled else Color.WHITE
	var w := font().get_string_size(label, HORIZONTAL_ALIGNMENT_LEFT, -1, 26).x
	text(ci, rect.position + Vector2((rect.size.x - w) * 0.5, rect.size.y * 0.5 + 9), label, 26, col)

static func bar(ci: CanvasItem, rect: Rect2, frac: float, color: Color) -> void:
	ci.draw_rect(rect, Color(0, 0, 0, 0.62))
	ci.draw_rect(Rect2(rect.position, Vector2(rect.size.x * clamp(frac, 0.0, 1.0), rect.size.y)), color)
	ci.draw_rect(rect, Color(1, 1, 1, 0.65), false, 1.5)

static func wrap(value: String, max_chars: int) -> Array:
	var words := value.split(" ")
	var lines: Array = []
	var line := ""
	for word in words:
		if line.length() + word.length() + 1 > max_chars and line != "":
			lines.append(line)
			line = word
		else:
			line = word if line == "" else line + " " + word
	if line != "":
		lines.append(line)
	return lines
