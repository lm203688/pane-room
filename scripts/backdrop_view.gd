extends Control
## Full-screen storm-night backdrop: Hallow Reach, St. Orison's Chapel,
## its great west window glowing through the rain and the sea beyond.

var anim_time := 0.0
var reduce_motion := false
var high_contrast := false
var tint := Color(0.20, 0.29, 0.40)
var glow := Color(0.95, 0.78, 0.48)
var accent := Color(0.38, 0.62, 0.82)


func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE


func _process(delta: float) -> void:
	if reduce_motion:
		return
	anim_time += delta
	queue_redraw()


func _draw() -> void:
	var w := size.x
	var h := size.y
	if w < 2.0 or h < 2.0:
		return
	# Storm-night gradient.
	for i in range(28):
		var t := float(i) / 27.0
		var c := Color(0.010, 0.016, 0.030).lerp(Color(tint.r * 0.24 + 0.018, tint.g * 0.22 + 0.022, tint.b * 0.25 + 0.038), t * 0.86)
		draw_rect(Rect2(0, h * t, w, h / 28.0 + 1.0), c)
	# Moon behind cloud.
	var moon := Vector2(w * 0.22, h * 0.16)
	for k in range(4):
		draw_circle(moon, 18.0 + k * 14.0, Color(0.66, 0.76, 0.88, 0.020))
	draw_circle(moon, 10.0, Color(0.86, 0.90, 0.94, 0.18))
	# Cloud bands drifting.
	for i in range(7):
		var cy := h * (0.07 + i * 0.052)
		var cx := fmod(float(i) * 113.0 + anim_time * (3.0 + i * 0.5), w + 180.0) - 90.0 if not reduce_motion else w * (0.10 + 0.12 * i)
		_ellipse(Vector2(cx, cy), w * 0.24, h * 0.020, Color(0.11, 0.14, 0.21, 0.22))
	# Far headland and sea.
	var far := PackedVector2Array([Vector2(0, h * 0.49), Vector2(w * 0.18, h * 0.45), Vector2(w * 0.34, h * 0.48), Vector2(w * 0.55, h * 0.43), Vector2(w * 0.76, h * 0.47), Vector2(w, h * 0.44), Vector2(w, h), Vector2(0, h)])
	draw_colored_polygon(far, Color(0.016, 0.028, 0.046, 0.96))
	# Sea shimmer.
	for i in range(9):
		var sy := h * (0.56 + i * 0.022)
		var sx := fmod(float(i) * 83.0 + anim_time * (5.0 + i * 0.8), w + 100.0) - 50.0 if not reduce_motion else w * (0.08 + 0.09 * i)
		draw_line(Vector2(sx, sy), Vector2(sx + w * (0.10 + 0.02 * (i % 3)), sy), Color(0.42, 0.68, 0.82, 0.12), 1.2, true)
	# Village roofs on the lower slope.
	for i in range(7):
		var bx := w * (0.05 + i * 0.135)
		var by := h * (0.64 + 0.015 * (i % 3))
		var bw := w * 0.085
		var bh := h * 0.030
		draw_rect(Rect2(bx, by, bw, bh), Color(0.022, 0.032, 0.050, 0.96))
		draw_colored_polygon(PackedVector2Array([Vector2(bx - 2, by), Vector2(bx + bw * 0.5, by - bh * 0.65), Vector2(bx + bw + 2, by)]), Color(0.028, 0.038, 0.055, 0.98))
		draw_rect(Rect2(bx + bw * 0.22, by + bh * 0.35, bw * 0.13, bh * 0.32), Color(glow.r, glow.g, glow.b, 0.45 if i % 2 == 0 else 0.22))
	# Chapel silhouette rising on the centre-right.
	var cx := w * 0.62
	var base := h * 0.69
	draw_rect(Rect2(cx - w * 0.16, base - h * 0.15, w * 0.32, h * 0.16), Color(0.020, 0.030, 0.048, 0.99))
	# Nave roof.
	draw_colored_polygon(PackedVector2Array([Vector2(cx - w * 0.19, base - h * 0.15), Vector2(cx, base - h * 0.225), Vector2(cx + w * 0.19, base - h * 0.15)]), Color(0.026, 0.037, 0.055, 0.99))
	# Bell tower and spire.
	var tx := cx - w * 0.10
	draw_rect(Rect2(tx - w * 0.045, base - h * 0.30, w * 0.09, h * 0.20), Color(0.022, 0.032, 0.050, 0.99))
	draw_colored_polygon(PackedVector2Array([Vector2(tx - w * 0.055, base - h * 0.30), Vector2(tx, base - h * 0.405), Vector2(tx + w * 0.055, base - h * 0.30)]), Color(0.028, 0.040, 0.060, 0.99))
	draw_rect(Rect2(tx - w * 0.020, base - h * 0.355, w * 0.040, h * 0.036), Color(0.012, 0.020, 0.032, 0.96))
	# Great west window: pointed arch with a glowing 3x3 rose.
	var ww := w * 0.115
	var wh := h * 0.125
	var wx := cx - ww * 0.5
	var wy := base - h * 0.155
	draw_rect(Rect2(wx, wy, ww, wh), Color(0.015, 0.025, 0.040, 0.98))
	draw_colored_polygon(PackedVector2Array([Vector2(wx, wy), Vector2(wx + ww * 0.5, wy - wh * 0.30), Vector2(wx + ww, wy)]), Color(0.015, 0.025, 0.040, 0.98))
	for k in range(4):
		draw_circle(Vector2(wx + ww * 0.5, wy + wh * 0.45), ww * (0.55 + 0.22 * k), Color(glow.r, glow.g, glow.b, 0.022))
	var cc := Vector2(wx + ww * 0.5, wy + wh * 0.48)
	for r in range(3):
		for c in range(3):
			var p := cc + Vector2((float(c) - 1.0) * ww * 0.27, (float(r) - 1.0) * wh * 0.25)
			var hue := Color(0.30, 0.62, 0.88, 0.62) if (r + c) % 3 == 0 else (Color(0.92, 0.66, 0.30, 0.62) if (r + c) % 3 == 1 else Color(0.78, 0.32, 0.30, 0.52))
			draw_rect(Rect2(p.x - ww * 0.095, p.y - wh * 0.085, ww * 0.19, wh * 0.17), hue)
			draw_rect(Rect2(p.x - ww * 0.095, p.y - wh * 0.085, ww * 0.19, wh * 0.17), Color(0.05, 0.06, 0.08, 0.85), false, 1.2)
	draw_arc(cc, ww * 0.46, 0, TAU, 30, Color(0.88, 0.72, 0.42, 0.90), 1.8, true)
	# Warm spill from the window.
	for k in range(5):
		draw_circle(cc, ww * (0.55 + 0.30 * k), Color(glow.r, glow.g, glow.b, 0.016))
	# Tiny lanterns along the path.
	for i in range(4):
		var lx := w * (0.16 + i * 0.075)
		var ly := h * (0.715 + i * 0.012)
		draw_circle(Vector2(lx, ly), 18.0, Color(glow.r, glow.g, glow.b, 0.035))
		draw_circle(Vector2(lx, ly), 2.0, Color(1.0, 0.88, 0.60, 0.72))
	# Mist near the bottom.
	for i in range(5):
		var mx := fmod(float(i) * 131.0 + anim_time * (5.0 + i), w + 140.0) - 70.0 if not reduce_motion else w * (0.1 + i * 0.2)
		_ellipse(Vector2(mx, h * (0.77 + 0.032 * i)), w * 0.34, h * 0.022, Color(0.56, 0.66, 0.76, 0.026))
	# Slanted rain.
	for i in range(78):
		var speed := 230.0 + (i % 9) * 21.0
		var ln := h * (0.017 + (i % 5) * 0.004)
		var rx := fmod(float(i) * 73.0 + (anim_time * speed * 0.22 if not reduce_motion else 0.0), w + 80.0) - 20.0
		var ry := fmod(float(i) * 127.0 + (anim_time * speed if not reduce_motion else float(i) * 31.0), h + ln) - ln
		draw_line(Vector2(rx, ry), Vector2(rx - ln * 0.22, ry + ln), Color(0.72, 0.82, 0.94, 0.070 + 0.032 * (i % 3)), 0.9, true)
	# Thin gold frame accents.
	draw_line(Vector2(0, h * 0.08), Vector2(0, h * 0.92), Color(glow.r, glow.g, glow.b, 0.10), 2.0)
	draw_line(Vector2(w - 1.0, h * 0.08), Vector2(w - 1.0, h * 0.92), Color(glow.r, glow.g, glow.b, 0.10), 2.0)
	if high_contrast:
		draw_rect(Rect2(0, 0, w, h), Color(0.01, 0.02, 0.03, 0.22))


func _ellipse(center: Vector2, rx: float, ry: float, col: Color, n: int = 24) -> void:
	var pts := PackedVector2Array()
	for i in range(n):
		var a := TAU * float(i) / float(n)
		pts.append(center + Vector2(cos(a) * rx, sin(a) * ry))
	draw_colored_polygon(pts, col)
