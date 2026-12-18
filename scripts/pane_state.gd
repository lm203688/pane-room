extends RefCounted
## Pure, deterministic sliding-pane rules for Hidden Ones: The Pane Room.
## A 3x3 board holds eight numbered glass panes (1..8) and one empty socket (0).
## Tapping a pane orthogonally adjacent to the socket slides it into the gap.
## The goal is 1 2 3 / 4 5 6 / 7 8 gap. A* over Manhattan distance supplies
## optimal hints and proves each board's par is its true shortest solution.

const Data = preload("res://scripts/data.gd")
const SAVE_VERSION := 1
const GRID := 3
const CELLS := 9
const GOAL_STR := "123456780"
const GOAL := [1, 2, 3, 4, 5, 6, 7, 8, 0]

var chapter_index := 0
var level_index := 0
var chapter_complete := false
var level_complete := false
var tiles: Array = []          # 9 ints, 0..8, row-major
var start_tiles: Array = []    # 9 ints as the light began
var par := 0
var turns := 0
var total_turns := 0
var hints_used := 0
var choices: Array = []
var ending := ""
var last_result := ""
var last_tapped := -1
var scene_seed := 1

var _next_cache: Dictionary = {}


func _init() -> void:
	start_new_game()


static func parse_state(text: String) -> Array:
	var out: Array = []
	for i in range(mini(text.length(), CELLS)):
		var ch := text.substr(i, 1)
		if ch.is_valid_int():
			out.append(ch.to_int())
		else:
			out.append(0)
	if not is_valid_tiles(out):
		return GOAL.duplicate()
	return out


static func is_valid_tiles(raw: Variant) -> bool:
	if not (raw is Array) or raw.size() != CELLS:
		return false
	var seen := {}
	for v in raw:
		if not (v is int or v is float):
			return false
		var iv := int(v)
		if iv < 0 or iv > 8 or seen.has(iv):
			return false
		seen[iv] = true
	return seen.size() == CELLS


static func is_solvable(raw: Variant) -> bool:
	if not is_valid_tiles(raw):
		return false
	var vals: Array = []
	for v in raw:
		var iv := int(v)
		if iv != 0:
			vals.append(iv)
	var inv := 0
	for i in range(vals.size()):
		for j in range(i + 1, vals.size()):
			if int(vals[i]) > int(vals[j]):
				inv += 1
	return inv % 2 == 0


static func state_string(arr: Array) -> String:
	var parts: Array = []
	for i in range(mini(arr.size(), CELLS)):
		parts.append(str(int(arr[i])))
	return "".join(parts)


static func _to_int(raw: Variant, fallback: int) -> int:
	if raw is int or raw is float:
		return int(raw)
	if raw is String:
		var s: String = raw
		if s.is_valid_int():
			return s.to_int()
	return fallback


static func _swapped(s: String, a: int, b: int) -> String:
	var arr := s.split("")
	var tmp = arr[a]
	arr[a] = arr[b]
	arr[b] = tmp
	return "".join(arr)


static func _manhattan(s: String) -> int:
	var h := 0
	for i in range(CELLS):
		var v := s.substr(i, 1).to_int()
		if v == 0:
			continue
		var gi := v - 1
		h += absi(i / GRID - gi / GRID) + absi(i % GRID - gi % GRID)
	return h


static func _heap_less(a: Array, b: Array) -> bool:
	if int(a[0]) != int(b[0]):
		return int(a[0]) < int(b[0])
	return int(a[1]) < int(b[1])


static func _heap_push(heap: Array, item: Array) -> void:
	heap.append(item)
	var i := heap.size() - 1
	while i > 0:
		var p := (i - 1) / 2
		if _heap_less(heap[i], heap[p]):
			var tmp = heap[i]
			heap[i] = heap[p]
			heap[p] = tmp
			i = p
		else:
			break


static func _heap_pop(heap: Array) -> Array:
	var root: Array = heap[0]
	var last: Array = heap.pop_back()
	if heap.size() > 0:
		heap[0] = last
		var i := 0
		var n := heap.size()
		while true:
			var l := i * 2 + 1
			var r := l + 1
			var best := i
			if l < n and _heap_less(heap[l], heap[best]):
				best = l
			if r < n and _heap_less(heap[r], heap[best]):
				best = r
			if best == i:
				break
			var tmp = heap[i]
			heap[i] = heap[best]
			heap[best] = tmp
			i = best
	return root


static func _search(start_state: String) -> Dictionary:
	## A* shortest path. Returns {"distance": int, "path": [board indices...]},
	## or distance -1 if the state is not solvable.
	if start_state == GOAL_STR:
		return {"distance": 0, "path": []}
	if not _string_solvable(start_state):
		return {"distance": -1, "path": []}
	var heap: Array = []
	var seq := 0
	var g_best := {start_state: 0}
	var parent := {}
	var blank := start_state.find("0")
	var starts := _neighbor_moves(start_state, blank)
	for pair in starts:
		var idx := int(pair[0])
		var child := str(pair[1])
		var g := 1
		if not g_best.has(child) or g < int(g_best[child]):
			g_best[child] = g
			parent[child] = [start_state, idx]
		if child == GOAL_STR:
			return {"distance": 1, "path": [idx]}
		seq += 1
		_heap_push(heap, [g + _manhattan(child), seq, g, child])
	while heap.size() > 0:
		var item: Array = _heap_pop(heap)
		var g2 := int(item[2])
		var cur := str(item[3])
		if g2 > int(g_best.get(cur, 999)):
			continue
		var b2 := cur.find("0")
		for pair in _neighbor_moves(cur, b2):
			var idx2 := int(pair[0])
			var nxt := str(pair[1])
			var ng := g2 + 1
			if g_best.has(nxt) and ng >= int(g_best[nxt]):
				continue
			g_best[nxt] = ng
			parent[nxt] = [cur, idx2]
			if nxt == GOAL_STR:
				var path: Array = []
				var walk := GOAL_STR
				while parent.has(walk):
					var pr: Array = parent[walk]
					path.append(int(pr[1]))
					walk = str(pr[0])
				path.reverse()
				return {"distance": ng, "path": path}
			seq += 1
			_heap_push(heap, [ng + _manhattan(nxt), seq, ng, nxt])
	return {"distance": -1, "path": []}


static func _string_solvable(s: String) -> bool:
	if s.length() != CELLS:
		return false
	var seen := {}
	var vals: Array = []
	for i in range(CELLS):
		var v := s.substr(i, 1).to_int()
		if seen.has(v):
			return false
		seen[v] = true
		if v != 0:
			vals.append(v)
	if seen.size() != CELLS:
		return false
	var inv := 0
	for i in range(vals.size()):
		for j in range(i + 1, vals.size()):
			if int(vals[i]) > int(vals[j]):
				inv += 1
	return inv % 2 == 0


static func _neighbor_moves(s: String, blank: int) -> Array:
	var out: Array = []
	var r := blank / GRID
	var c := blank % GRID
	var offsets := [[-1, 0], [1, 0], [0, -1], [0, 1]]
	for o in offsets:
		var rr := r + int(o[0])
		var cc := c + int(o[1])
		if rr >= 0 and rr < GRID and cc >= 0 and cc < GRID:
			var idx := rr * GRID + cc
			out.append([idx, _swapped(s, blank, idx)])
	return out


func _cache_plan(path: Array) -> void:
	_next_cache.clear()
	var cur := state_string(tiles)
	for step in path:
		var idx := int(step)
		_next_cache[cur] = idx
		cur = _swapped(cur, cur.find("0"), idx)


func start_new_game() -> void:
	chapter_index = 0
	level_index = 0
	chapter_complete = false
	level_complete = false
	choices = []
	ending = ""
	total_turns = 0
	hints_used = 0
	last_result = ""
	start_level(0, 0)


func start_chapter(index: int) -> void:
	chapter_index = clampi(index, 0, Data.CHAPTERS.size() - 1)
	level_index = 0
	chapter_complete = false
	level_complete = false
	start_level(chapter_index, 0)


func start_level(ci: int, li: int, _unused: int = 0) -> void:
	chapter_index = clampi(ci, 0, Data.CHAPTERS.size() - 1)
	level_index = clampi(li, 0, Data.LEVELS_PER_CHAPTER - 1)
	level_complete = false
	last_result = ""
	last_tapped = -1
	var sc: Dictionary = Data.scene(chapter_index, level_index)
	scene_seed = int(sc["seed"])
	par = int(sc["par"])
	start_tiles = parse_state(str(sc["start"]))
	tiles = start_tiles.duplicate()
	turns = 0
	_next_cache.clear()


func current_chapter() -> Dictionary:
	return Data.chapter(chapter_index)


func current_level() -> Dictionary:
	return Data.scene(chapter_index, level_index)


func current_level_number() -> int:
	return chapter_index * Data.LEVELS_PER_CHAPTER + level_index + 1


func total_levels() -> int:
	return Data.CHAPTERS.size() * Data.LEVELS_PER_CHAPTER


func is_last_chapter() -> bool:
	return chapter_index >= Data.CHAPTERS.size() - 1


func is_finished() -> bool:
	return ending != ""


func is_solved() -> bool:
	if tiles.size() != CELLS:
		return false
	for i in range(CELLS):
		if int(tiles[i]) != int(GOAL[i]):
			return false
	return true


func tiles_in_place() -> int:
	var n := 0
	for i in range(CELLS):
		if int(tiles[i]) != 0 and int(tiles[i]) == i + 1:
			n += 1
	return n


func blank_index() -> int:
	return tiles.find(0)


func tile_at(index: int) -> int:
	if index < 0 or index >= tiles.size():
		return -1
	return int(tiles[index])


func can_move(index: int) -> bool:
	if index < 0 or index >= CELLS:
		return false
	if int(tiles[index]) == 0:
		return false
	var b := blank_index()
	var br := b / GRID
	var bc := b % GRID
	var r := index / GRID
	var c := index % GRID
	return (br == r and absi(bc - c) == 1) or (bc == c and absi(br - r) == 1)


func tap(index: int) -> Dictionary:
	if level_complete or chapter_complete or is_finished():
		return {"result": "complete"}
	if not can_move(index):
		return {"result": "invalid"}
	var b := blank_index()
	var moved_tile := int(tiles[index])
	tiles[b] = moved_tile
	tiles[index] = 0
	turns += 1
	total_turns += 1
	last_tapped = index
	_next_cache.clear()
	if is_solved():
		level_complete = true
		last_result = "level_complete"
		return {"result": "level_complete", "index": index, "tile": moved_tile}
	last_result = "moved"
	return {"result": "moved", "index": index, "tile": moved_tile}


func reset_scene() -> void:
	if level_complete or chapter_complete or is_finished():
		return
	total_turns = maxi(0, total_turns - turns)
	tiles = start_tiles.duplicate()
	turns = 0
	last_result = ""
	last_tapped = -1
	_next_cache.clear()


func shortest_moves() -> int:
	if is_solved():
		return 0
	var res := _search(state_string(tiles))
	return int(res["distance"])


func find_hint() -> Dictionary:
	if level_complete or chapter_complete or is_finished():
		return {"index": -1}
	var key := state_string(tiles)
	if _next_cache.has(key):
		return {"index": int(_next_cache[key])}
	var res := _search(key)
	if int(res["distance"]) < 0:
		return {"index": -1}
	var path: Array = res["path"]
	_cache_plan(path)
	if path.size() == 0:
		return {"index": -1}
	return {"index": int(path[0])}


func goal_progress_text() -> String:
	return "IN PLACE %d / 8  ·  MOVES %d  ·  PAR %d" % [tiles_in_place(), turns, par]


func advance_level() -> bool:
	if not level_complete:
		return false
	if level_index >= Data.LEVELS_PER_CHAPTER - 1:
		chapter_complete = true
		level_complete = false
		return true
	level_index += 1
	start_level(chapter_index, level_index)
	return false


func choice_made() -> bool:
	return choices.size() > chapter_index


func choose(choice_id: String) -> String:
	if not chapter_complete or choice_made():
		return "invalid"
	if choice_id != "open" and choice_id != "seal":
		return "invalid"
	choices.append(choice_id)
	if is_last_chapter():
		ending = "open" if open_count() >= Data.OPEN_NEEDED else "seal"
		return ending
	return "chosen"


func open_count() -> int:
	var n := 0
	for c in choices:
		if str(c) == "open":
			n += 1
	return n


func advance_after_choice() -> String:
	if ending != "":
		return "ending"
	if not chapter_complete or not choice_made():
		return "invalid"
	chapter_index += 1
	chapter_complete = false
	level_complete = false
	level_index = 0
	start_level(chapter_index, 0)
	return "next_chapter"


func serialize() -> Dictionary:
	return {
		"version": SAVE_VERSION,
		"chapter_index": chapter_index,
		"level_index": level_index,
		"chapter_complete": chapter_complete,
		"tiles": tiles.duplicate(),
		"turns": turns,
		"total_turns": total_turns,
		"hints_used": hints_used,
		"choices": choices.duplicate(),
		"ending": ending,
	}


func load_dict(raw: Variant) -> bool:
	if not (raw is Dictionary):
		return false
	var d: Dictionary = raw
	chapter_index = clampi(_to_int(d.get("chapter_index", 0), 0), 0, Data.CHAPTERS.size() - 1)
	level_index = clampi(_to_int(d.get("level_index", 0), 0), 0, Data.LEVELS_PER_CHAPTER - 1)
	chapter_complete = bool(d.get("chapter_complete", false))
	ending = str(d.get("ending", ""))
	if ending != "" and not Data.ENDINGS.has(ending):
		ending = ""
	choices = []
	var raw_choices: Variant = d.get("choices", [])
	if raw_choices is Array:
		for c in raw_choices:
			if str(c) == "open" or str(c) == "seal":
				choices.append(str(c))
	if choices.size() > chapter_index + 1:
		choices.resize(chapter_index + 1)
	total_turns = maxi(0, _to_int(d.get("total_turns", 0), 0))
	hints_used = maxi(0, _to_int(d.get("hints_used", 0), 0))
	start_level(chapter_index, level_index)
	var raw_tiles: Variant = d.get("tiles", [])
	if is_valid_tiles(raw_tiles) and is_solvable(raw_tiles):
		for i in range(CELLS):
			tiles[i] = int(raw_tiles[i])
		turns = maxi(0, _to_int(d.get("turns", 0), 0))
		level_complete = is_solved()
		last_result = "level_complete" if level_complete else ""
	else:
		tiles = start_tiles.duplicate()
		turns = 0
		level_complete = false
		last_result = ""
	if chapter_complete:
		start_level(chapter_index, Data.LEVELS_PER_CHAPTER - 1)
		chapter_complete = true
		level_complete = true
	_next_cache.clear()
	return true
