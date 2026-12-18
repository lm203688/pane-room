extends RefCounted
## Pure, deterministic turning-lock rules for Hidden Ones: The Ninth Gate.
## Nine wheels on a 3x3 board, each with three states: 0 sealed, 1 ajar, 2 open.
## Tapping a wheel advances it and its orthogonal neighbors by one state (mod 3).
## The goal is all nine open. Every state is solvable; all arithmetic stays here.

const Data = preload("res://scripts/data.gd")
const SAVE_VERSION := 1
const GRID := 3
const CELLS := 9
const TARGET := 2

## Inverse of the 3x3 plus-neighborhood matrix over GF(3), row-major.
const INV := [
	[2, 1, 2, 1, 1, 0, 2, 0, 0],
	[1, 1, 1, 1, 1, 1, 0, 2, 0],
	[2, 1, 2, 0, 1, 1, 0, 0, 2],
	[1, 1, 0, 1, 1, 2, 1, 1, 0],
	[1, 1, 1, 1, 0, 1, 1, 1, 1],
	[0, 1, 1, 2, 1, 1, 0, 1, 1],
	[2, 0, 0, 1, 1, 0, 2, 1, 2],
	[0, 2, 0, 1, 1, 1, 1, 1, 1],
	[0, 0, 2, 0, 1, 1, 2, 1, 2],
]

var chapter_index := 0
var level_index := 0
var chapter_complete := false
var level_complete := false
var wheels: Array = []          # 9 ints, 0..2, row-major
var start_wheels: Array = []    # 9 ints as the scene began
var par := 0
var turns := 0
var total_turns := 0
var hints_used := 0
var choices: Array = []
var ending := ""
var last_result := ""
var last_tapped := -1
var scene_seed := 1


func _init() -> void:
	start_new_game()


static func affected_indices(index: int) -> Array:
	var out: Array = []
	if index < 0 or index >= CELLS:
		return out
	var r := index / GRID
	var c := index % GRID
	out.append(index)
	if r > 0:
		out.append(index - GRID)
	if r < GRID - 1:
		out.append(index + GRID)
	if c > 0:
		out.append(index - 1)
	if c < GRID - 1:
		out.append(index + 1)
	return out


static func parse_state(text: String) -> Array:
	var out: Array = []
	for i in range(mini(text.length(), CELLS)):
		var ch := text.substr(i, 1)
		var v := ch.to_int()
		out.append(clampi(v, 0, 2))
	while out.size() < CELLS:
		out.append(0)
	return out


static func _to_int(raw: Variant, fallback: int) -> int:
	if raw is int or raw is float:
		return int(raw)
	if raw is String:
		var s: String = raw
		if s.is_valid_int():
			return s.to_int()
	return fallback


func _is_valid_wheels(raw: Variant) -> bool:
	if not (raw is Array) or raw.size() != CELLS:
		return false
	for v in raw:
		if not (v is int or v is float):
			return false
		var iv := int(v)
		if iv < 0 or iv > 2:
			return false
	return true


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
	start_wheels = parse_state(str(sc["start"]))
	wheels = start_wheels.duplicate()
	turns = 0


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
	if wheels.size() != CELLS:
		return false
	for v in wheels:
		if int(v) != TARGET:
			return false
	return true


func open_wheels() -> int:
	var n := 0
	for v in wheels:
		if int(v) == TARGET:
			n += 1
	return n


func wheel_state(index: int) -> int:
	if index < 0 or index >= wheels.size():
		return 0
	return int(wheels[index])


func tap(index: int) -> Dictionary:
	if level_complete or chapter_complete or is_finished():
		return {"result": "complete"}
	if index < 0 or index >= CELLS:
		return {"result": "invalid"}
	for k in affected_indices(index):
		wheels[k] = (int(wheels[k]) + 1) % 3
	turns += 1
	total_turns += 1
	last_tapped = index
	if is_solved():
		level_complete = true
		last_result = "level_complete"
		return {"result": "level_complete", "index": index}
	last_result = "turned"
	return {"result": "turned", "index": index}


func reset_scene() -> void:
	if level_complete or chapter_complete or is_finished():
		return
	total_turns = maxi(0, total_turns - turns)
	wheels = start_wheels.duplicate()
	turns = 0
	last_result = ""
	last_tapped = -1


func solve_vector() -> Array:
	## Minimal non-negative turns per wheel (each 0..2) for the current state.
	var out: Array = []
	var rhs: Array = []
	for j in range(CELLS):
		rhs.append((TARGET - int(wheels[j]) + 3) % 3)
	for i in range(CELLS):
		var acc := 0
		for j in range(CELLS):
			acc += int(INV[i][j]) * int(rhs[j])
		out.append(acc % 3)
	return out


func min_turns_remaining() -> int:
	var n := 0
	for v in solve_vector():
		n += int(v)
	return n


func find_hint() -> Dictionary:
	if level_complete or chapter_complete or is_finished():
		return {"index": -1}
	var sol := solve_vector()
	for i in range(CELLS):
		if int(sol[i]) > 0:
			return {"index": i}
	return {"index": -1}


func goal_progress_text() -> String:
	return "OPEN %d / %d" % [open_wheels(), CELLS]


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
		"wheels": wheels.duplicate(),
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
	var raw_wheels: Variant = d.get("wheels", [])
	if _is_valid_wheels(raw_wheels):
		for i in range(CELLS):
			wheels[i] = int(raw_wheels[i])
		turns = maxi(0, _to_int(d.get("turns", 0), 0))
		level_complete = is_solved()
		last_result = "level_complete" if level_complete else ""
	else:
		# Corrupt or stale payload: keep the valid freshly built scene.
		wheels = start_wheels.duplicate()
		turns = 0
		level_complete = false
		last_result = ""
	if chapter_complete:
		# Pending chapter choice is transient UI state: rebuild the chapter's last scene.
		start_level(chapter_index, Data.LEVELS_PER_CHAPTER - 1)
		chapter_complete = true
	return true