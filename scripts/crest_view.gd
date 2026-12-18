extends Control
## Title emblem: a nine-pane leaded rose window with one empty socket glowing.

var anim_time := 0.0
var reduce_motion := false


func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	custom_minimum_size = Vector2(116, 116)


func _process(delta: float) -> void:
	if reduce_motion:
		return
	anim_time += delta
	queue_redraw()


func _draw() -> void:
	var c := size * 0.5
	var pulse := 1.0 + (sin(anim_time * 1.5) * 0.035 if not reduce_motion else 0.0)
	for r in [55.0, 45.0, 34.0]:
		draw_circle(c, r * pulse, Color(0.94, 0.78, 0.48, 0.022 + (55.0 - r) * 0.0015))
	# Pointed gothic surround.
	var arch := PackedVector2Array()
	for i in range(13):
		var t := float(i) / 12.0
		var ang := PI + t * PI
		arch.append(Vector2(c.x + cos(ang) * 45.0, c.y - 34.0 + sin(ang) * 36.0))
	arch.append(Vector2(c.x + 45.0, c.y + 44.0))
	arch.append(Vector2(c.x - 45.0, c.y + 44.0))
	draw_colored_polygon(arch, Color(0.045, 0.062, 0.085, 0.98))
	draw_polyline(PackedVector2Array(arch + PackedVector2Array([arch[0]])), Color(0.86, 0.70, 0.42, 0.95), 2.4, true)
	# 3x3 leaded window.
	var cell := 24.0
	var gap := 2.2
	var origin := c + Vector2(-1.5 * cell, -1.5 * cell) + Vector2(0, 1.0)
	var cols := [Color(0.24, 0.58, 0.88), Color(0.90, 0.64, 0.26), Color(0.78, 0.28, 0.30), Color(0.26, 0.70, 0.62)]
	for r in range(3):
		for cc in range(3):
			var p := origin + Vector2(cc * cell + gap, r * cell + gap)
			var sz := Vector2(cell - gap * 2.0, cell - gap * 2.0)
			if r == 2 and cc == 2:
				draw_rect(Rect2(p, sz), Color(0.02, 0.03, 0.04, 0.98))
				draw_rect(Rect2(p, sz), Color(0.96, 0.80, 0.46, 0.95), false, 1.6)
				var gp := 0.5 + 0.5 * (sin(anim_time * 2.2) if not reduce_motion else 0.5)
				draw_rect(Rect2(p + Vector2(2, 2), sz - Vector2(4, 4)), Color(1.0, 0.90, 0.58, 0.72 + 0.22 * gp), false, 1.0)
			else:
				var col: Color = cols[(r * 3 + cc) % cols.size()]
				draw_rect(Rect2(p, sz), col.darkened(0.12))
				draw_rect(Rect2(p + Vector2(3, 3), sz - Vector2(6, 6)), col.lightened(0.20).lerp(Color(1, 0.92, 0.72), 0.22))
				draw_line(p, p + sz, Color(0.06, 0.08, 0.10, 0.65), 1.2, true)
				draw_rect(Rect2(p, sz), Color(0.82, 0.66, 0.38, 0.86), false, 1.4)
	# Surrounding brass pearls.
	for k in range(10):
		var a := float(k) * TAU / 10.0 - PI * 0.5 + (anim_time * 0.05 if not reduce_motion else 0.0)
		var p2 := c + Vector2(cos(a) * 48.0, sin(a) * 48.0)
		if p2.y < c.y + 42.0:
			draw_circle(p2, 2.1, Color(0.96, 0.84, 0.56, 0.82))
	# A tiny pane falling loose below.
	var drop := Vector2(c.x + 31.0, c.y + 38.0 + (sin(anim_time * 1.8) * 1.4 if not reduce_motion else 0.0))
	draw_rect(Rect2(drop - Vector2(4, 4), Vector2(8, 8)), Color(0.72, 0.88, 0.96, 0.75))
	draw_rect(Rect2(drop - Vector2(4, 4), Vector2(8, 8)), Color(0.98, 0.88, 0.58, 0.95), false, 1.2)
