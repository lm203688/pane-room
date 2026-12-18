extends Control
## Procedural 3x3 leaded-glass sliding board.
## Each numbered pane carries its own fragment of a chapter's rose-window design,
## so the solved board restores a single glowing window across all nine cells.

signal tile_tapped(index: int)

const FONT_BOLD = preload("res://assets/fonts/DejaVuSerif-Bold.ttf")

const PALETTES := [
	{"bg1": Color(0.05, 0.10, 0.24), "bg2": Color(0.09, 0.24, 0.46), "jewel": Color(0.20, 0.50, 0.80), "rose": Color(0.78, 0.30, 0.24), "light": Color(0.98, 0.84, 0.48), "lead": Color(0.035, 0.045, 0.060)},
	{"bg1": Color(0.03, 0.14, 0.17), "bg2": Color(0.07, 0.34, 0.34), "jewel": Color(0.14, 0.62, 0.52), "rose": Color(0.84, 0.48, 0.22), "light": Color(0.96, 0.86, 0.54), "lead": Color(0.025, 0.050, 0.055)},
	{"bg1": Color(0.12, 0.07, 0.26), "bg2": Color(0.32, 0.14, 0.42), "jewel": Color(0.48, 0.28, 0.72), "rose": Color(0.86, 0.38, 0.56), "light": Color(0.98, 0.82, 0.52), "lead": Color(0.050, 0.035, 0.070)},
	{"bg1": Color(0.06, 0.10, 0.19), "bg2": Color(0.16, 0.24, 0.40), "jewel": Color(0.38, 0.52, 0.76), "rose": Color(0.72, 0.46, 0.24), "light": Color(0.90, 0.90, 0.84), "lead": Color(0.035, 0.045, 0.065)},
	{"bg1": Color(0.15, 0.04, 0.08), "bg2": Color(0.38, 0.09, 0.14), "jewel": Color(0.62, 0.18, 0.24), "rose": Color(0.82, 0.52, 0.18), "light": Color(0.98, 0.82, 0.46), "lead": Color(0.055, 0.030, 0.035)},
	{"bg1": Color(0.04, 0.07, 0.20), "bg2": Color(0.10, 0.18, 0.46), "jewel": Color(0.24, 0.40, 0.82), "rose": Color(0.86, 0.24, 0.26), "light": Color(1.0, 0.88, 0.54), "lead": Color(0.030, 0.038, 0.065)},
]


class PaneTile extends Control:
	var value := 0
	var home := 8
	var palette := 0
	var high_contrast := false
	var is_hint := false
	var flash := 0.0
	var palettes: Array = []
	var font: Font = null

	func _ready() -> void:
		clip_contents = true
		mouse_filter = Control.MOUSE_FILTER_IGNORE

	func _draw() -> void:
		var w := size.x
		var h := size.y
		if w < 4.0 or h < 4.0:
			return
		var pal: Dictionary = palettes[clampi(palette, 0, palettes.size() - 1)]
		var lead: Color = pal["lead"]
		var accent: Color = pal["light"]
		if value == 0:
			_draw_empty(w, h, pal)
		else:
			_draw_glass(w, h, pal)
		if is_hint:
			var pulse := 0.72 + 0.28 * sin(Time.get_ticks_msec() * 0.006)
			var c := Vector2(w * 0.5, h * 0.5)
			draw_arc(c, w * 0.43, 0, TAU, 44, Color(1.0, 0.88, 0.50, 0.20 * pulse), w * 0.13, true)
			draw_arc(c, w * 0.42, 0, TAU, 44, Color(1.0, 0.90, 0.56, 0.98), w * 0.045, true)
			draw_arc(c, w * 0.47, 0, TAU, 44, Color(1.0, 0.96, 0.80, 0.55), w * 0.016, true)
		if flash > 0.01:
			draw_rect(Rect2(2, 2, w - 4, h - 4), Color(1.0, 0.95, 0.78, 0.55 * flash), false, 3.5)
			draw_arc(Vector2(w * 0.5, h * 0.5), w * 0.40, 0, TAU, 36, Color(1.0, 0.96, 0.82, 0.45 * flash), 2.5, true)
		if high_contrast:
			draw_rect(Rect2(1, 1, w - 2, h - 2), Color(1.0, 0.94, 0.74, 0.85), false, 2.0)
		draw_rect(Rect2(0.5, 0.5, w - 1, h - 1), Color(lead.r, lead.g, lead.b, 0.95), false, 2.0)

	func _draw_empty(w: float, h: float, pal: Dictionary) -> void:
		var lead: Color = pal["lead"]
		var accent: Color = pal["light"]
		draw_rect(Rect2(0, 0, w, h), Color(0.020, 0.028, 0.040, 1.0))
		draw_rect(Rect2(w * 0.08, h * 0.08, w * 0.84, h * 0.84), Color(0.045, 0.060, 0.078, 1.0))
		draw_rect(Rect2(w * 0.10, h * 0.10, w * 0.80, h * 0.80), Color(accent.r, accent.g, accent.b, 0.22), false, 1.4)
		# Recessed socket cross and four tiny brass lugs.
		draw_line(Vector2(w * 0.26, h * 0.26), Vector2(w * 0.74, h * 0.74), Color(0.28, 0.34, 0.38, 0.45), 1.2, true)
		draw_line(Vector2(w * 0.74, h * 0.26), Vector2(w * 0.26, h * 0.74), Color(0.28, 0.34, 0.38, 0.45), 1.2, true)
		draw_circle(Vector2(w * 0.5, h * 0.5), w * 0.05, Color(accent.r, accent.g, accent.b, 0.30))
		for p in [Vector2(0.14, 0.14), Vector2(0.86, 0.14), Vector2(0.14, 0.86), Vector2(0.86, 0.86)]:
			draw_circle(Vector2(w * float(p.x), h * float(p.y)), w * 0.018, Color(accent.r, accent.g, accent.b, 0.55))
		draw_arc(Vector2(w * 0.5, h * 0.5), w * 0.29, 0, TAU, 28, Color(lead.r + 0.12, lead.g + 0.14, lead.b + 0.16, 0.8), 1.4, true)

	func _draw_glass(w: float, h: float, pal: Dictionary) -> void:
		# Global 3x3 design space. This tile shows the fragment for its home cell.
		var cell := w
		var S := cell * 3.0
		var ox := -float(home % 3) * cell
		var oy := -float(home / 3) * cell
		var c := Vector2(ox + S * 0.5, oy + S * 0.48)
		var bg1: Color = pal["bg1"]
		var bg2: Color = pal["bg2"]
		var jewel: Color = pal["jewel"]
		var rose: Color = pal["rose"]
		var light: Color = pal["light"]
		var lead: Color = pal["lead"]
		# Gradient background panes.
		for i in range(14):
			var t := float(i) / 13.0
			draw_rect(Rect2(ox, oy + S * t, S, S / 14.0 + 1.0), bg1.lerp(bg2, t))
		# Warm nimbus behind the rose.
		for k in range(5):
			draw_circle(c, cell * (0.58 + 0.20 * k), Color(light.r, light.g, light.b, 0.038))
		# Twelve long petals/rays.
		for k in range(12):
			var a := float(k) * TAU / 12.0 + 0.26
			var d := Vector2(cos(a), sin(a))
			var n := Vector2(-d.y, d.x)
			var petal := PackedVector2Array([
				c + d * cell * 0.36,
				c + d * cell * 1.32 + n * cell * 0.17,
				c + d * cell * 1.50,
				c + d * cell * 1.32 - n * cell * 0.17,
			])
			var col := rose if k % 2 == 0 else jewel
			draw_colored_polygon(petal, Color(col.r, col.g, col.b, 0.62))
			draw_polyline(PackedVector2Array([petal[0], petal[1], petal[2], petal[3], petal[0]]), Color(lead.r, lead.g, lead.b, 0.92), maxf(1.5, cell * 0.032), true)
			draw_circle(c + d * cell * 1.17, cell * 0.075, Color(light.r, light.g, light.b, 0.52))
			draw_arc(c + d * cell * 1.17, cell * 0.075, 0, TAU, 14, Color(lead.r, lead.g, lead.b, 0.85), 1.4, true)
		# Corner roundels.
		var corners := [Vector2(0.54, 0.54), Vector2(2.46, 0.54), Vector2(0.54, 2.46), Vector2(2.46, 2.46)]
		for i in range(corners.size()):
			var p := Vector2(ox + float(corners[i].x) * cell, oy + float(corners[i].y) * cell)
			var rc := rose if i % 2 == 0 else jewel.lightened(0.12)
			draw_circle(p, cell * 0.42, Color(rc.r, rc.g, rc.b, 0.50))
			draw_circle(p, cell * 0.28, Color(bg1.r, bg1.g, bg1.b, 0.68))
			draw_arc(p, cell * 0.42, 0, TAU, 26, Color(lead.r, lead.g, lead.b, 0.94), maxf(2.0, cell * 0.04), true)
			draw_arc(p, cell * 0.26, 0, TAU, 22, Color(light.r, light.g, light.b, 0.72), 1.8, true)
			draw_circle(p, cell * 0.09, Color(light.r, light.g, light.b, 0.64))
		# Central rings.
		draw_circle(c, cell * 0.78, Color(bg1.r * 0.70, bg1.g * 0.70, bg1.b * 0.70, 0.92))
		draw_arc(c, cell * 0.78, 0, TAU, 48, Color(lead.r, lead.g, lead.b, 0.98), cell * 0.085, true)
		draw_arc(c, cell * 0.69, 0, TAU, 44, Color(light.r, light.g, light.b, 0.80), 2.4, true)
		draw_circle(c, cell * 0.50, Color(jewel.r, jewel.g, jewel.b, 0.78))
		draw_arc(c, cell * 0.50, 0, TAU, 36, Color(lead.r, lead.g, lead.b, 0.96), cell * 0.07, true)
		# Eight-point star at the heart.
		for k in range(8):
			var a2 := float(k) * TAU / 8.0 + PI * 0.125
			var d2 := Vector2(cos(a2), sin(a2))
			var n2 := Vector2(-d2.y, d2.x)
			var spike := PackedVector2Array([
				c + d2 * cell * 0.12,
				c + d2 * cell * 0.53 + n2 * cell * 0.11,
				c + d2 * cell * 0.40,
				c + d2 * cell * 0.53 - n2 * cell * 0.11,
			])
			draw_colored_polygon(spike, Color(light.r, light.g, light.b, 0.72 if k % 2 == 0 else 0.44))
			draw_polyline(PackedVector2Array([spike[0], spike[1], spike[2], spike[3], spike[0]]), Color(lead.r, lead.g, lead.b, 0.85), 1.6, true)
		draw_circle(c, cell * 0.14, Color(rose.r, rose.g, rose.b, 0.92))
		draw_arc(c, cell * 0.14, 0, TAU, 20, Color(lead.r, lead.g, lead.b, 0.95), 2.0, true)
		# Outer gold border inside the design.
		var inset := cell * 0.10
		draw_rect(Rect2(ox + inset, oy + inset, S - inset * 2.0, S - inset * 2.0), Color(light.r, light.g, light.b, 0.46), false, maxf(2.0, cell * 0.035))
		# Horizontal and vertical saddle bars across the whole panel.
		for gx in [1.0, 2.0]:
			draw_line(Vector2(ox + cell * gx, oy), Vector2(ox + cell * gx, oy + S), Color(lead.r, lead.g, lead.b, 0.90), maxf(3.0, cell * 0.070), true)
			draw_line(Vector2(ox + cell * gx - 1.0, oy), Vector2(ox + cell * gx - 1.0, oy + S), Color(light.r, light.g, light.b, 0.28), 1.2, true)
		for gy in [1.0, 2.0]:
			draw_line(Vector2(ox, oy + cell * gy), Vector2(ox + S, oy + cell * gy), Color(lead.r, lead.g, lead.b, 0.90), maxf(3.0, cell * 0.070), true)
			draw_line(Vector2(ox, oy + cell * gy - 1.0), Vector2(ox + S, oy + cell * gy - 1.0), Color(light.r, light.g, light.b, 0.28), 1.2, true)
		# Diagonal lead cames toward the corners.
		for sx in [0.0, 1.0]:
			for sy in [0.0, 1.0]:
				var a3 := Vector2(ox + sx * S, oy + sy * S)
				var b3 := Vector2(ox + S * 0.5, oy + S * 0.48)
				draw_line(a3.lerp(b3, 0.16), a3.lerp(b3, 0.62), Color(lead.r, lead.g, lead.b, 0.58), 2.2, true)
		# Glass glint streaks clipped by this tile.
		draw_line(Vector2(ox + S * 0.16, oy + S * 0.05), Vector2(ox + S * 0.34, oy + S * 0.28), Color(1, 1, 1, 0.10), maxf(3.0, cell * 0.07), true)
		draw_line(Vector2(ox + S * 0.68, oy + S * 0.03), Vector2(ox + S * 0.88, oy + S * 0.30), Color(1, 1, 1, 0.075), maxf(2.0, cell * 0.05), true)
		# Enamel number medallion so order is unambiguous while sliding.
		var center := Vector2(w * 0.5, h * 0.5)
		var r := w * 0.235
		draw_circle(center + Vector2(0, 1.5), r + 2.5, Color(0, 0, 0, 0.45))
		draw_circle(center, r, Color(0.035, 0.045, 0.060, 0.92))
		draw_arc(center, r, 0, TAU, 36, Color(light.r, light.g, light.b, 0.96), maxf(2.2, w * 0.035), true)
		draw_arc(center, r * 0.80, 0, TAU, 28, Color(light.r, light.g, light.b, 0.30), 1.2, true)
		if font != null:
			var txt := str(value)
			var fs := int(round(w * 0.30))
			var ts := font.get_string_size(txt, HORIZONTAL_ALIGNMENT_LEFT, -1, fs)
			draw_string(font, Vector2(center.x - ts.x * 0.5, center.y + fs * 0.34), txt, HORIZONTAL_ALIGNMENT_LEFT, -1, fs, Color(1.0, 0.94, 0.78, 0.98))


var state: RefCounted = null
var reduce_motion := false
var high_contrast := false
var anim_time := 0.0
var hint_index := -1
var flash_index := -1
var flash_time := 0.0

var _tiles: Array = []
var _sync_key := ""


func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_STOP
	custom_minimum_size = Vector2(240, 240)
	for i in range(9):
		var t := PaneTile.new()
		t.name = "Pane%d" % i
		t.palettes = PALETTES
		t.font = FONT_BOLD
		t.visible = false
		add_child(t)
		_tiles.append(t)
	set_process(true)


func _process(delta: float) -> void:
	if not reduce_motion:
		anim_time += delta
	if flash_time > 0.0:
		flash_time = maxf(0.0, flash_time - delta)
	elif flash_index != -1:
		flash_index = -1
	_sync_tiles()


func _inner_rect() -> Rect2:
	var side := minf(size.x - 18.0, size.y - 14.0)
	side = maxf(side, 60.0)
	var origin := Vector2((size.x - side) * 0.5, (size.y - side) * 0.5)
	return Rect2(origin + Vector2(7.0, 7.0), Vector2(side - 14.0, side - 14.0))


func _sync_tiles() -> void:
	if state == null:
		return
	if _tiles.size() != 9:
		return
	var inner := _inner_rect()
	var cell := inner.size.x / 3.0
	var arr: Array = state.tiles
	var key := "%d|%d|%s|%s|%s|%s" % [int(inner.position.x), int(inner.position.y), int(cell * 10.0), str(int(state.chapter_index)), str(arr), str(high_contrast)]
	var rebuild := key != _sync_key
	if rebuild:
		_sync_key = key
		queue_redraw()
	for i in range(9):
		var t = _tiles[i]
		var r := i / 3
		var c := i % 3
		var dirty := rebuild
		if rebuild:
			t.position = inner.position + Vector2(c * cell, r * cell)
			t.size = Vector2(cell, cell)
			var v := int(state.tiles[i])
			t.value = v
			t.home = (v - 1) if v > 0 else 8
			t.palette = int(state.chapter_index)
			t.high_contrast = high_contrast
			t.visible = true
		var want_hint := (i == hint_index)
		var want_flash := flash_time if i == flash_index and flash_time > 0.0 else 0.0
		if t.is_hint != want_hint:
			t.is_hint = want_hint
			dirty = true
		if not is_equal_approx(t.flash, want_flash):
			var had_flash: bool = t.flash > 0.01
			t.flash = want_flash
			if want_flash > 0.01 or had_flash:
				dirty = true
		if dirty or (t.is_hint and not reduce_motion) or t.flash > 0.01:
			t.queue_redraw()


func _draw() -> void:
	if size.x < 10.0 or size.y < 10.0:
		return
	var inner := _inner_rect()
	var frame := inner.grow(7.0)
	# Soft shadow and warm outer plate.
	draw_rect(Rect2(frame.position + Vector2(3, 5), frame.size), Color(0, 0, 0, 0.35))
	draw_rect(frame, Color(0.070, 0.058, 0.040, 1.0))
	draw_rect(frame, Color(0.82, 0.66, 0.38, 0.95), false, 2.0)
	draw_rect(inner.grow(3.0), Color(0.12, 0.10, 0.075, 1.0))
	draw_rect(inner, Color(0.015, 0.020, 0.028, 1.0))
	# Corner studs.
	for p in [frame.position + Vector2(6, 6), Vector2(frame.end.x - 6, frame.position.y + 6), Vector2(frame.position.x + 6, frame.end.y - 6), frame.end - Vector2(6, 6)]:
		draw_circle(p, 2.8, Color(0.92, 0.76, 0.46, 0.95))
		draw_circle(p, 1.2, Color(0.30, 0.22, 0.12, 0.95))


func _gui_input(event: InputEvent) -> void:
	if event is InputEventMouseButton:
		if event.button_index == MOUSE_BUTTON_LEFT and event.pressed:
			_handle_pointer(event.position)
	elif event is InputEventScreenTouch:
		if event.pressed:
			_handle_pointer(event.position)


func cell_center(index: int) -> Vector2:
	var inner := _inner_rect()
	var cell := inner.size.x / 3.0
	var r := clampi(index / 3, 0, 2)
	var c := clampi(index % 3, 0, 2)
	return inner.position + Vector2((float(c) + 0.5) * cell, (float(r) + 0.5) * cell)


func index_at(pos: Vector2) -> int:
	var inner := _inner_rect()
	if not inner.has_point(pos):
		return -1
	var cell := inner.size.x / 3.0
	var c := int((pos.x - inner.position.x) / cell)
	var r := int((pos.y - inner.position.y) / cell)
	if c < 0 or c > 2 or r < 0 or r > 2:
		return -1
	return r * 3 + c


func _handle_pointer(pos: Vector2) -> void:
	if state == null:
		return
	var idx := index_at(pos)
	if idx >= 0:
		tile_tapped.emit(idx)


func flash_turn(index: int) -> void:
	flash_index = index
	flash_time = 0.42
	_sync_tiles()
