class_name WorldRenderer
extends RefCounted
## Calder district rendering: roads, buildings, kiosk, transit shelter, rain, props.

static func obstacles(chapter: int) -> Array:
	var base := [
		Rect2(90, 120, 210, 92), Rect2(980, 120, 210, 92),
		Rect2(90, 470, 180, 84), Rect2(1010, 470, 180, 84),
		Rect2(520, 110, 240, 70),
	]
	if chapter >= 2:
		base.append(Rect2(430, 330, 150, 64))
		base.append(Rect2(720, 330, 150, 64))
	return base

static func draw_world(ci: CanvasItem, chapter: int, tint: Color, time: float, bg: Texture2D, quality: int = 1) -> void:
	if bg:
		ci.draw_texture_rect(bg, Rect2(0, 0, 1280, 720), false, Color(0.45, 0.5, 0.62, 1))
	ci.draw_rect(Rect2(0, 0, 1280, 720), Color(tint, 0.55))
	# ground and roads
	ci.draw_rect(Rect2(40, 92, 1200, 590), Color(0.08, 0.11, 0.16, 0.88))
	ci.draw_rect(Rect2(40, 352, 1200, 92), Color(0.13, 0.16, 0.22, 0.95))
	ci.draw_rect(Rect2(590, 92, 100, 590), Color(0.13, 0.16, 0.22, 0.9))
	for x in range(70, 1220, 74):
		ci.draw_rect(Rect2(x, 392, 38, 6), Color(1, 0.78, 0.25, 0.75))
	for y in range(120, 660, 74):
		ci.draw_rect(Rect2(636, y, 6, 38), Color(0.2, 0.9, 1, 0.55))
	# buildings with lit windows and balconies
	for rect in obstacles(chapter):
		var r: Rect2 = rect
		ci.draw_rect(r, Color(0.16, 0.13, 0.12, 0.97))
		ci.draw_rect(Rect2(r.position, Vector2(r.size.x, 12)), Color(0.05, 0.75, 0.85, 0.9))
		for wx in range(int(r.position.x) + 16, int(r.position.x + r.size.x) - 18, 34):
			for wy in range(int(r.position.y) + 24, int(r.position.y + r.size.y) - 14, 28):
				var lit := sin(float(wx * 3 + wy * 7 + chapter * 31)) > -0.2
				ci.draw_rect(Rect2(wx, wy, 18, 14), Color(1, 0.72, 0.3, 0.95) if lit else Color(0.1, 0.2, 0.3, 0.9))
	# kiosk, transit shelter, trees, benches, planters
	ci.draw_rect(Rect2(330, 500, 130, 62), Color(0.25, 0.16, 0.08))
	ci.draw_rect(Rect2(330, 500, 130, 14), Color(1, 0.72, 0.2))
	ci.draw_rect(Rect2(830, 500, 170, 58), Color(0.08, 0.25, 0.34, 0.9))
	ci.draw_rect(Rect2(830, 500, 170, 10), Color(0.2, 0.95, 1))
	for p in [Vector2(360, 280), Vector2(920, 280), Vector2(360, 620), Vector2(920, 620), Vector2(640, 260)]:
		ci.draw_circle(p, 34, Color(0.08, 0.35, 0.2, 0.95))
		ci.draw_circle(p + Vector2(-12, -10), 24, Color(0.12, 0.48, 0.26, 0.95))
		ci.draw_rect(Rect2(p.x - 5, p.y + 18, 10, 30), Color(0.3, 0.2, 0.12))
	for p in [Vector2(500, 620), Vector2(760, 620)]:
		ci.draw_rect(Rect2(p.x, p.y, 72, 14), Color(0.45, 0.3, 0.18))
	# chapter identity props
	match chapter:
		0:
			for i in range(5):
				var lx := 180.0 + i * 220.0
				ci.draw_line(Vector2(lx, 238), Vector2(lx + 130, 250), Color(0.9, 0.9, 0.95, 0.6), 2.0)
				ci.draw_rect(Rect2(lx + 22, 242, 34, 44), Color(0.95, 0.55, 0.3, 0.9))
				ci.draw_rect(Rect2(lx + 70, 246, 30, 38), Color(0.3, 0.8, 0.95, 0.9))
		1:
			for i in range(5):
				var mx := 150.0 + i * 225.0
				ci.draw_colored_polygon(PackedVector2Array([Vector2(mx, 300), Vector2(mx + 150, 300), Vector2(mx + 128, 262), Vector2(mx + 22, 262)]), Color(0.95, 0.45, 0.2, 0.95) if i % 2 == 0 else Color(0.15, 0.75, 0.8, 0.95))
				ci.draw_rect(Rect2(mx + 14, 300, 122, 42), Color(0.3, 0.2, 0.12, 0.95))
		2:
			ci.draw_rect(Rect2(60, 236, 1160, 66), Color(0.1, 0.28, 0.42, 0.96))
			ci.draw_rect(Rect2(60, 236, 1160, 14), Color(0.25, 0.9, 1, 0.95))
			for wx in range(100, 1180, 92):
				ci.draw_rect(Rect2(wx, 260, 62, 30), Color(1, 0.78, 0.35, 0.95))
			ci.draw_rect(Rect2(60, 312, 1160, 6), Color(0.75, 0.8, 0.9, 0.9))
		3:
			ci.draw_arc(Vector2(640, 330), 118, 0, TAU, 64, Color(0.8, 0.45, 1, 0.9), 7.0)
			ci.draw_arc(Vector2(640, 330), 92, 0, TAU, 64, Color(0.25, 0.9, 1, 0.8), 4.0)
			for i in range(6):
				var rx := 140.0 + i * 180.0
				ci.draw_rect(Rect2(rx, 560, 84, 96), Color(0.05, 0.1, 0.2, 0.96))
				for ly in range(574, 644, 18):
					ci.draw_circle(Vector2(rx + 18, ly), 4, Color(0.4, 1, 0.6, 0.95))
					ci.draw_circle(Vector2(rx + 44, ly), 4, Color(1, 0.75, 0.3, 0.95))
		4:
			ci.draw_rect(Rect2(604, 120, 72, 300), Color(0.12, 0.16, 0.26, 0.97))
			ci.draw_line(Vector2(640, 120), Vector2(640, 52), Color(0.8, 0.85, 1), 5.0)
			ci.draw_circle(Vector2(640, 210), 54 + sin(time * 2.6) * 7.0, Color(0.75, 0.4, 1, 0.3))
			ci.draw_arc(Vector2(640, 210), 70 + sin(time * 2.6) * 9.0, 0, TAU, 56, Color(0.85, 0.5, 1, 0.9), 5.0)
			for i in range(7):
				var bx := 90.0 + i * 175.0
				ci.draw_rect(Rect2(bx, 650, 120, 10), Color(1, 0.72, 0.2, 0.85))
	# neon signs, puddles, lightning (quality scaled)
	if quality >= 1:
		for i in range(6):
			var sx := 150.0 + i * 185.0
			var neon := Color(0.8, 0.4, 1, 0.9) if i % 2 == 0 else Color(0.2, 0.95, 1, 0.9)
			ci.draw_rect(Rect2(sx, 96, 86, 10), neon)
			ci.draw_rect(Rect2(sx, 620, 86, 5), Color(neon, 0.28))
		for pp in [Vector2(470, 470), Vector2(790, 300), Vector2(300, 640), Vector2(1010, 640)]:
			ci.draw_circle(pp, 42, Color(0.35, 0.7, 1, 0.13))
			ci.draw_arc(pp, 42, 0, TAU, 36, Color(0.6, 0.9, 1, 0.22), 2.0)
	if quality >= 2 and fmod(time, 7.0) < 0.09:
		ci.draw_rect(Rect2(0, 0, 1280, 720), Color(0.75, 0.85, 1, 0.16))
	# rain
	for i in range(35 + quality * 45):
		var rx := fmod(float(i * 137) + time * 260.0, 1280.0)
		var ry := fmod(float(i * 89) + time * 520.0, 720.0)
		ci.draw_line(Vector2(rx, ry), Vector2(rx - 5, ry + 16), Color(0.65, 0.9, 1, 0.28), 2.0)
