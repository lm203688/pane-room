extends Control
## Procedural story stage: a storm-lit chapel interior with paper-cut portraits.

const Data = preload("res://scripts/data.gd")

var left_id := "cecily"
var right_id := "thomas"
var active_speaker := ""
var chapter_index := 0
var anim_time := 0.0
var reduce_motion := false
var high_contrast := false


func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	clip_contents = true


func _process(delta: float) -> void:
	if reduce_motion:
		return
	anim_time += delta
	queue_redraw()


func set_cast(left: String, right: String, speaker: String = "") -> void:
	left_id = left
	right_id = right
	active_speaker = speaker
	queue_redraw()


func _draw() -> void:
	var w := size.x
	var h := size.y
	if w < 2.0 or h < 2.0:
		return
	var ch: Dictionary = Data.chapter(chapter_index)
	var tint: Color = ch["tint"]
	var accent: Color = ch["accent"]
	draw_rect(Rect2(0, 0, w, h), Color(0.026, 0.038, 0.055, 0.99))
	_room(w, h, tint, accent)
	# Vignette bands.
	draw_rect(Rect2(0, 0, w, h * 0.12), Color(0.010, 0.016, 0.028, 0.42))
	draw_rect(Rect2(0, h * 0.68, w, h * 0.32), Color(0.014, 0.022, 0.036, 0.38))
	# Portraits.
	var s := clampf(h / 138.0, 0.82, 1.12)
	if left_id == right_id:
		_draw_portrait(Vector2(w * 0.24, h * 0.39), s, left_id, active_speaker == left_id, accent)
	else:
		var lc := Vector2(w * 0.21, h * 0.39)
		var rc := Vector2(w * 0.79, h * 0.39)
		if active_speaker == left_id:
			_spot(lc, s, Color(accent.r, accent.g, accent.b, 0.12))
		elif active_speaker == right_id:
			_spot(rc, s, Color(accent.r, accent.g, accent.b, 0.12))
		_draw_portrait(lc, s, left_id, active_speaker == left_id, accent)
		_draw_portrait(rc, s, right_id, active_speaker == right_id, accent)
		if active_speaker == left_id:
			draw_rect(Rect2(w * 0.58, 0, w * 0.42, h * 0.80), Color(0.014, 0.022, 0.038, 0.34))
		elif active_speaker == right_id:
			draw_rect(Rect2(0, 0, w * 0.42, h * 0.80), Color(0.014, 0.022, 0.038, 0.34))
	# Frame lines.
	draw_line(Vector2(0, h - 1.0), Vector2(w, h - 1.0), Color(accent.r, accent.g, accent.b, 0.55), 1.0)
	draw_line(Vector2(0, 0), Vector2(w, 0), Color(accent.r, accent.g, accent.b, 0.40), 1.0)
	if high_contrast:
		draw_rect(Rect2(0, 0, w, h), Color(0.92, 0.85, 0.65, 0.75), false, 1.5)


func _room(w: float, h: float, tint: Color, accent: Color) -> void:
	var wall_top := h * 0.04
	var wall_bot := h * 0.80
	for i in range(10):
		var t := float(i) / 9.0
		var c := Color(tint.r * 0.13 + 0.022, tint.g * 0.12 + 0.026, tint.b * 0.12 + 0.034).lerp(
			Color(tint.r * 0.30 + 0.032, tint.g * 0.25 + 0.034, tint.b * 0.24 + 0.044), t)
		draw_rect(Rect2(0, lerpf(wall_top, wall_bot, t), w, (wall_bot - wall_top) / 9.0 + 1.0), c)
	# Stone joints.
	for r in range(6):
		var y := wall_top + (wall_bot - wall_top) * (float(r) + 0.5) / 6.0
		draw_line(Vector2(0, y), Vector2(w, y), Color(0.02, 0.03, 0.045, 0.17), 1.0)
	for c in range(7):
		var x := w * float(c) / 6.0
		draw_line(Vector2(x, wall_top), Vector2(x, wall_bot), Color(0.02, 0.03, 0.045, 0.10), 1.0)
	# Central pointed gothic lancet window open to the storm.
	var ww := w * 0.32
	var wh := h * 0.50
	var wx := w * 0.34
	var wy := h * 0.14
	var arch := PackedVector2Array([
		Vector2(wx, wy + wh), Vector2(wx, wy + wh * 0.36),
		Vector2(wx + ww * 0.16, wy + wh * 0.14), Vector2(wx + ww * 0.5, wy),
		Vector2(wx + ww * 0.84, wy + wh * 0.14), Vector2(wx + ww, wy + wh * 0.36),
		Vector2(wx + ww, wy + wh),
	])
	draw_colored_polygon(arch, Color(0.030, 0.064, 0.104, 0.98))
	# Distant sea and headland inside the opening.
	draw_colored_polygon(PackedVector2Array([
		Vector2(wx, wy + wh * 0.80), Vector2(wx + ww * 0.30, wy + wh * 0.68),
		Vector2(wx + ww * 0.58, wy + wh * 0.75), Vector2(wx + ww, wy + wh * 0.62),
		Vector2(wx + ww, wy + wh), Vector2(wx, wy + wh),
	]), Color(0.015, 0.030, 0.050, 0.96))
	# Faint glow of Hallow Reach on the shore.
	for i in range(4):
		draw_circle(Vector2(wx + ww * (0.24 + i * 0.17), wy + wh * 0.86), 2.0, Color(accent.r, accent.g, accent.b, 0.46))
	# A few surviving stained-glass panes around the opening.
	var pane_cols := [Color(0.22, 0.52, 0.84, 0.55), Color(0.88, 0.62, 0.26, 0.55), Color(0.74, 0.26, 0.28, 0.48)]
	for i in range(5):
		var px := wx + ww * (0.06 + (i % 3) * 0.32)
		var py := wy + wh * (0.18 + (i / 3) * 0.66)
		draw_rect(Rect2(px, py, ww * 0.20, wh * 0.16), pane_cols[i % 3])
		draw_rect(Rect2(px, py, ww * 0.20, wh * 0.16), Color(0.42, 0.34, 0.20, 0.76), false, 1.2)
	# Rain drifting across the opening.
	for i in range(18):
		var rx := wx + fmod(float(i) * 31.0 + (anim_time * 36.0 if not reduce_motion else 0.0), ww)
		var ry := wy + h * 0.16 + fmod(float(i) * 43.0 + (anim_time * (68.0 + i * 3.0) if not reduce_motion else 0.0), wh * 0.92)
		if ry < wy + wh:
			draw_line(Vector2(rx, ry), Vector2(rx - 2.0, ry + 7.0), Color(0.72, 0.84, 0.94, 0.22), 0.9, true)
	# Stone tracery frame.
	draw_polyline(PackedVector2Array([
		Vector2(wx, wy + wh), Vector2(wx, wy + wh * 0.36),
		Vector2(wx + ww * 0.16, wy + wh * 0.14), Vector2(wx + ww * 0.5, wy),
		Vector2(wx + ww * 0.84, wy + wh * 0.14), Vector2(wx + ww, wy + wh * 0.36),
		Vector2(wx + ww, wy + wh), Vector2(wx, wy + wh),
	]), Color(0.58, 0.46, 0.27, 0.86), 2.2, true)
	# Mullions and a small leaded rosette near the crown.
	draw_line(Vector2(wx + ww * 0.5, wy + wh * 0.16), Vector2(wx + ww * 0.5, wy + wh), Color(0.48, 0.40, 0.25, 0.55), 1.3)
	draw_line(Vector2(wx, wy + wh * 0.58), Vector2(wx + ww, wy + wh * 0.58), Color(0.48, 0.40, 0.25, 0.50), 1.3)
	var em := Vector2(wx + ww * 0.5, wy + wh * 0.24)
	draw_arc(em, 13.0, 0, TAU, 28, Color(0.72, 0.58, 0.34, 0.85), 1.4, true)
	for k in range(8):
		var a := float(k) * TAU / 8.0
		draw_line(em, em + Vector2(cos(a), sin(a)) * 10.0, Color(accent.r, accent.g, accent.b, 0.62), 1.1, true)
	draw_circle(em, 2.8, Color(1.0, 0.88, 0.60, 0.88))
	# Side candle brackets.
	for side in [0, 1]:
		var lx := w * (0.065 if side == 0 else 0.935)
		var ly := h * 0.26
		draw_line(Vector2(lx, 0), Vector2(lx, ly - 9), Color(0.32, 0.26, 0.16, 0.9), 1.6)
		draw_circle(Vector2(lx, ly), 24.0, Color(accent.r, accent.g, accent.b, 0.06))
		draw_rect(Rect2(lx - 3.0, ly - 2.0, 6.0, 11.0), Color(0.86, 0.78, 0.60, 0.95))
		var fl := 1.0 + (sin(anim_time * 9.0 + side) * 0.18 if not reduce_motion else 0.0)
		draw_colored_polygon(PackedVector2Array([
			Vector2(lx, ly - 11.0 * fl), Vector2(lx + 3.2, ly - 3.0), Vector2(lx, ly - 1.0), Vector2(lx - 3.2, ly - 3.0),
		]), Color(1.0, 0.84, 0.48, 0.96))
		draw_circle(Vector2(lx, ly - 4.0), 1.5, Color(1.0, 0.98, 0.84, 0.95))
	# Wainscot rail along the lower wall.
	draw_rect(Rect2(0, wall_bot - h * 0.035, w, 2.0), Color(0.46, 0.36, 0.22, 0.62))
	draw_rect(Rect2(0, wall_bot - h * 0.035 + 2.0, w, h * 0.035), Color(0.030, 0.040, 0.054, 0.86))
	# A worktable edge with a few loose glass panes.
	draw_rect(Rect2(w * 0.34, h * 0.755, w * 0.32, h * 0.045), Color(0.10, 0.075, 0.050, 0.94))
	draw_rect(Rect2(w * 0.34, h * 0.755, w * 0.32, 2.0), Color(0.62, 0.48, 0.27, 0.72))
	for i in range(3):
		var gx := w * (0.38 + i * 0.075)
		draw_rect(Rect2(gx, h * 0.742, w * 0.052, h * 0.030), Color(pane_cols[i % 3].r, pane_cols[i % 3].g, pane_cols[i % 3].b, 0.75))
		draw_rect(Rect2(gx, h * 0.742, w * 0.052, h * 0.030), Color(0.80, 0.64, 0.36, 0.78), false, 1.0)
	# Floor shadow and a thin brass rail.
	draw_rect(Rect2(0, wall_bot, w, h * 0.20), Color(0.020, 0.028, 0.042, 0.72))
	draw_line(Vector2(w * 0.28, h * 0.90), Vector2(w * 0.72, h * 0.90), Color(0.60, 0.47, 0.26, 0.68), 4.0)


func _spot(center: Vector2, s: float, col: Color) -> void:
	draw_circle(center + Vector2(0, 10 * s), 44.0 * s, col)


func _ellipse(center: Vector2, rx: float, ry: float, col: Color, n: int = 22) -> void:
	var pts := PackedVector2Array()
	for i in range(n):
		var a := TAU * float(i) / float(n)
		pts.append(center + Vector2(cos(a) * rx, sin(a) * ry))
	draw_colored_polygon(pts, col)


func _poly(center: Vector2, pts: Array, s: float, col: Color) -> void:
	var out := PackedVector2Array()
	for p in pts:
		out.append(center + Vector2(float(p[0]), float(p[1])) * s)
	draw_colored_polygon(out, col)


func _draw_portrait(center: Vector2, s: float, character_id: String, active: bool, accent: Color) -> void:
	if not Data.CHARACTERS.has(character_id):
		return
	var ch: Dictionary = Data.CHARACTERS[character_id]
	var coat: Color = ch["coat"]
	var skin: Color = ch["skin"]
	var hair: Color = ch["hair"]
	var hat: Color = ch["hat"]
	var rim := accent if active else Color(0.40, 0.46, 0.46, 0.45)
	# Shoulders / coat.
	_poly(center, [[-30, 48], [-24, 26], [-11, 17], [11, 17], [24, 26], [30, 48]], s, coat)
	_poly(center, [[-11, 18], [0, 30], [11, 18], [5, 16], [-5, 16]], s, coat.lightened(0.16))
	draw_rect(Rect2(center.x - 5.6 * s, center.y + 9.0 * s, 11.2 * s, 12.0 * s), skin.darkened(0.12))
	_ellipse(center + Vector2(0, -4.0 * s), 15.5 * s, 19.0 * s, skin)
	if character_id == "cecily":
		# Auburn hair, a leather work cap and a brass glass-loupe on the brim.
		_ellipse(center + Vector2(0, -14.5 * s), 17.0 * s, 11.5 * s, hair)
		draw_line(center + Vector2(-15, -5) * s, center + Vector2(-12, 14) * s, hair, 5.6 * s, true)
		draw_line(center + Vector2(15, -5) * s, center + Vector2(12, 14) * s, hair, 5.6 * s, true)
		_poly(center, [[-20, -21], [0, -33], [20, -21], [0, -18]], s, hat)
		draw_rect(Rect2(center.x - 22.0 * s, center.y - 22.0 * s, 44.0 * s, 3.4 * s), hat.darkened(0.24))
		# Single brass loupe pushed up over the right brow.
		var gc := center + Vector2(8.0, -24.0) * s
		draw_arc(gc, 4.6 * s, 0, TAU, 18, Color(0.95, 0.79, 0.46, 0.96), 1.5 * s, true)
		draw_circle(gc, 3.2 * s, Color(0.40, 0.70, 0.84, 0.50))
		draw_circle(gc + Vector2(-0.8, -0.8) * s, 1.0 * s, Color(0.92, 0.98, 1.0, 0.65))
		draw_line(center + Vector2(-8, 20) * s, center + Vector2(0, 26) * s, Color(0.96, 0.82, 0.54, 0.92), 1.6 * s, true)
		draw_circle(center + Vector2(0, 28) * s, 2.3 * s, Color(0.92, 0.80, 0.52, 0.95))
	elif character_id == "thomas":
		# White hair, grey beard, flat cap and a heavy collar.
		_ellipse(center + Vector2(0, -14.0 * s), 17.0 * s, 11.0 * s, hair)
		_poly(center, [[-19, -20], [0, -32], [19, -20], [0, -18]], s, hat)
		draw_rect(Rect2(center.x - 22.0 * s, center.y - 21.0 * s, 44.0 * s, 3.4 * s), hat.darkened(0.20))
		_ellipse(center + Vector2(0, 12.5) * s, 11.5 * s, 7.4 * s, hair)
		_poly(center, [[-9, 9.5], [0, 8.0], [9, 9.5], [7, 12.5], [0, 11.2], [-7, 12.5]], s, hair.darkened(0.12))
		draw_line(center + Vector2(-15, 19) * s, center + Vector2(15, 19) * s, Color(0.80, 0.70, 0.42, 0.90), 2.2 * s, true)
		draw_circle(center + Vector2(0, 23) * s, 2.4 * s, Color(0.92, 0.80, 0.52, 0.95))
		draw_circle(center + Vector2(-16, 22) * s, 1.8 * s, Color(0.78, 0.64, 0.36, 0.90))
		draw_circle(center + Vector2(16, 22) * s, 1.8 * s, Color(0.78, 0.64, 0.36, 0.90))
	elif character_id == "maud":
		# Dark hair in a high bun, round archive spectacles and a violet collar.
		_ellipse(center + Vector2(0, -14.0) * s, 17.5 * s, 11.5 * s, hair)
		draw_circle(center + Vector2(0, -26.0) * s, 7.6 * s, hair.darkened(0.08))
		draw_arc(center + Vector2(0, -26.0) * s, 7.6 * s, 0, TAU, 20, Color(0.62, 0.50, 0.62, 0.55), 1.3 * s, true)
		draw_line(center + Vector2(-16, -7) * s, center + Vector2(-13, 11) * s, hair, 5.6 * s, true)
		draw_line(center + Vector2(16, -7) * s, center + Vector2(13, 11) * s, hair, 5.6 * s, true)
		draw_line(center + Vector2(-4, 15) * s, center + Vector2(0, 9) * s, coat.lightened(0.24), 3.0 * s, true)
		draw_line(center + Vector2(4, 15) * s, center + Vector2(0, 9) * s, coat.lightened(0.24), 3.0 * s, true)
		draw_arc(center + Vector2(-5.6, -3.0) * s, 4.3 * s, 0, TAU, 18, Color(0.90, 0.78, 0.54, 0.96), 1.1 * s, true)
		draw_arc(center + Vector2(5.6, -3.0) * s, 4.3 * s, 0, TAU, 18, Color(0.90, 0.78, 0.54, 0.96), 1.1 * s, true)
		draw_line(center + Vector2(-1.4, -3.0) * s, center + Vector2(1.4, -3.0) * s, Color(0.90, 0.78, 0.54, 0.96), 1.1 * s, true)
		# A slender pen tucked behind the left ear.
		draw_line(center + Vector2(-18, -9) * s, center + Vector2(-22, -24) * s, Color(0.84, 0.72, 0.50, 0.92), 2.0 * s, true)
		draw_circle(center + Vector2(0, 22) * s, 2.2 * s, Color(0.90, 0.80, 0.72, 0.95))
	else:
		# Tobias: swept grey hair, moustache, dark coat and a brass watch chain.
		_ellipse(center + Vector2(-2, -15) * s, 16.5 * s, 11.0 * s, hair)
		draw_line(center + Vector2(-13, -8) * s, center + Vector2(-16, 3) * s, hair, 5.2 * s, true)
		draw_line(center + Vector2(12, -8) * s, center + Vector2(15, 3) * s, hair, 4.4 * s, true)
		_poly(center, [[-8, 8.5], [0, 7.0], [8, 8.5], [6, 11.0], [0, 9.6], [-6, 11.0]], s, hair.darkened(0.18))
		draw_line(center + Vector2(-14, 20) * s, center + Vector2(14, 20) * s, Color(0.78, 0.64, 0.36, 0.90), 2.0 * s, true)
		draw_circle(center + Vector2(0, 25) * s, 2.6 * s, Color(0.94, 0.80, 0.52, 0.95))
		draw_arc(center + Vector2(11, 29) * s, 5.0 * s, 0, PI, 10, Color(0.86, 0.72, 0.44, 0.85), 1.2 * s, true)
	# Face marks: eyes, brows, nose line, mouth.
	draw_circle(center + Vector2(-5.5, -3.0) * s, 1.5 * s, Color(0.14, 0.11, 0.10))
	draw_circle(center + Vector2(5.5, -3.0) * s, 1.5 * s, Color(0.14, 0.11, 0.10))
	draw_line(center + Vector2(-8.0, -7.4) * s, center + Vector2(-3.5, -8.0) * s, hair.darkened(0.18), 1.2 * s, true)
	draw_line(center + Vector2(8.0, -7.4) * s, center + Vector2(3.5, -8.0) * s, hair.darkened(0.18), 1.2 * s, true)
	draw_line(center + Vector2(0, -1.5) * s, center + Vector2(-1.2, 4.5) * s, skin.darkened(0.28), 1.1 * s, true)
	if character_id != "thomas" and character_id != "tobias":
		draw_line(center + Vector2(-4.2, 9.0) * s, center + Vector2(0, 10.2) * s, Color(0.58, 0.24, 0.24), 1.4 * s, true)
		draw_line(center + Vector2(0, 10.2) * s, center + Vector2(4.2, 9.0) * s, Color(0.58, 0.24, 0.24), 1.4 * s, true)
	# Active accent rim.
	draw_arc(center + Vector2(0, 2.0 * s), 38.0 * s, PI * 1.08, PI * 1.92, 18, Color(rim.r, rim.g, rim.b, 0.85 if active else 0.35), 2.0 if active else 1.2, true)
	if high_contrast:
		draw_arc(center + Vector2(0, 2.0 * s), 39.0 * s, 0, TAU, 28, Color(0.96, 0.90, 0.70, 0.8), 1.2, true)
