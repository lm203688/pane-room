extends SceneTree
## Pure rules, content, solvability, optimal hints, save/load and ending checks for The Pane Room.

const Data = preload("res://scripts/data.gd")
const PaneState = preload("res://scripts/pane_state.gd")
const MetaState = preload("res://scripts/meta_state.gd")

var checks := 0
var failures := 0


func check(cond: bool, label: String) -> void:
	checks += 1
	if not cond:
		failures += 1
		print("FAIL ", label)


func _initialize() -> void:
	_test_data()
	_test_permutation_and_parity()
	_test_scene_start_states()
	_test_tap_and_hint_rules()
	_test_all_scenes_solvable()
	_test_choices_and_endings()
	_test_save_load_and_corruption()
	_test_meta_state()
	print("RULES ", "PASS" if failures == 0 else "FAIL", " ", checks, " checks, ", failures, " failures")
	quit(0 if failures == 0 else 1)


func _test_data() -> void:
	check(Data.CHAPTERS.size() == 6, "six chapters")
	check(Data.SCENES.size() == 24, "24 scenes")
	check(Data.START_STATES.size() == 24, "24 start states")
	check(Data.PAR_MOVES.size() == 24, "24 par values")
	check(Data.LEVELS_PER_CHAPTER == 4 and Data.TOTAL_LEVELS == 24, "four lights per chapter")
	check(Data.GRID == 3 and Data.CELLS == 9 and Data.BLANK == 0, "three-by-three board with blank zero")
	check(Data.OPEN_NEEDED == 4, "four of six reveals needed")
	check(Data.CHARACTERS.size() == 4, "four named characters")
	for cid in ["cecily", "thomas", "maud", "tobias"]:
		check(Data.CHARACTERS.has(cid), "cast has " + cid)
		check(str(Data.CHARACTERS[cid]["name"]).length() >= 6, "cast name " + cid)
		check(str(Data.CHARACTERS[cid]["role"]).length() >= 8, "cast role " + cid)
	check(Data.ENDINGS.has("open") and Data.ENDINGS.has("seal"), "two endings")
	check(str(Data.ENDINGS["open"]["title"]) == "REVEAL THE WINDOW", "reveal ending title")
	check(str(Data.ENDINGS["seal"]["title"]) == "SEAL THE WINDOW", "seal ending title")
	for eid in ["open", "seal"]:
		check(str(Data.ENDINGS[eid]["sub"]).length() >= 8, "ending subtitle " + eid)
		check(str(Data.ENDINGS[eid]["body"]).length() >= 200, "ending body substantial " + eid)
	check(str(Data.STORE_COPY["tagline"]) == "Nine panes. One window. One storm.", "store tagline")
	check(str(Data.STORE_COPY["line"]) == "A story-rich sliding-glass mystery", "store line")
	for ci in range(6):
		var ch: Dictionary = Data.CHAPTERS[ci]
		check(ch.has("num") and ch.has("title") and ch.has("room") and ch.has("tint") and ch.has("accent"), "chapter fields %d" % ci)
		check(ch["intro"].size() >= 4, "intro lines %d" % ci)
		check(ch["choice"].has("prompt") and ch["choice"].has("left") and ch["choice"].has("right"), "choice fields %d" % ci)
		check(ch["choice"]["left"].has("label") and ch["choice"]["left"].has("desc"), "choice left %d" % ci)
		check(ch["choice"]["right"].has("label") and ch["choice"]["right"].has("desc"), "choice right %d" % ci)
		check(str(ch["choice"]["left"]["label"]) != str(ch["choice"]["right"]["label"]), "choice labels differ %d" % ci)
		check(ch["outro"].has("open") and ch["outro"].has("seal"), "outro branches %d" % ci)
		for line in ch["intro"]:
			check(Data.CHARACTERS.has(str(line[0])) or str(line[0]) == "narrator", "intro speaker valid %d" % ci)
			check(str(line[1]).length() > 30, "intro line substantial %d" % ci)
		for branch in ["open", "seal"]:
			check(ch["outro"][branch].size() >= 2, "outro branch lines %d" % ci)
			for line in ch["outro"][branch]:
				check(Data.CHARACTERS.has(str(line[0])) or str(line[0]) == "narrator", "outro speaker valid %d" % ci)
				check(str(line[1]).length() > 30, "outro line substantial %d" % ci)
	for i in range(24):
		var sc: Dictionary = Data.scene(i / 4, i % 4)
		check(int(sc["seed"]) == i + 1, "scene seed sequential %d" % i)
		check(str(sc["name"]).length() >= 4, "scene name %d" % i)
		check(int(sc["index"]) == i, "scene global index %d" % i)
		var start: String = str(sc["start"])
		check(start.length() == 9, "start state length %d" % i)
		var digits := {}
		for si in range(start.length()):
			var ch2 := start.substr(si, 1)
			check(ch2 == "0" or (ch2 >= "1" and ch2 <= "8"), "start digit valid %d" % i)
			digits[ch2] = true
		check(digits.size() == 9, "start is a permutation of 0..8 %d" % i)
		check(start != PaneState.GOAL_STR, "start state not already solved %d" % i)
		check(int(sc["par"]) == int(Data.PAR_MOVES[i]), "par matches table %d" % i)
		check(int(sc["par"]) >= 6 and int(sc["par"]) <= 24, "par range %d" % i)
		var ln: Array = sc["line"]
		check(ln.size() == 2 and (Data.CHARACTERS.has(str(ln[0])) or str(ln[0]) == "narrator") and str(ln[1]).length() > 30, "scene line %d" % i)
	check(str(Data.CHAPTERS[0]["title"]) == "The West Porch", "chapter 1 title")
	check(str(Data.CHAPTERS[5]["title"]) == "The Pane Room", "chapter 6 title")
	check(str(Data.scene(0, 0)["name"]) == "The Broken Boarding", "scene 1 name")
	check(str(Data.scene(5, 3)["name"]) == "The Pane Room", "scene 24 name")
	check(Data.speaker_name("narrator") == "THE PANE ROOM", "narrator label")
	check(Data.speaker_name("cecily") == "CECILY WARD", "cecily label")
	check(Data.speaker_name("tobias") == "TOBIAS WARD", "tobias label")
	check(Data.speaker_name("unknown") == "UNKNOWN", "unknown speaker uppercased")
	# Difficulty is non-decreasing and strictly rises across every chapter.
	for i in range(1, 24):
		check(int(Data.PAR_MOVES[i]) >= int(Data.PAR_MOVES[i - 1]), "par non-decreasing %d" % i)
	for ci in range(1, 6):
		check(int(Data.PAR_MOVES[ci * 4]) >= int(Data.PAR_MOVES[ci * 4 - 1]), "chapter %d starts at least as hard" % ci)
		check(int(Data.PAR_MOVES[ci * 4 + 3]) > int(Data.PAR_MOVES[ci * 4 - 1]), "chapter %d ends harder than it begins" % ci)
	# Every start state appears exactly once.
	var uniq := {}
	for s in Data.START_STATES:
		uniq[str(s)] = true
	check(uniq.size() == 24, "all 24 start states distinct")


func _test_permutation_and_parity() -> void:
	check(PaneState.parse_state("123456780") == [1, 2, 3, 4, 5, 6, 7, 8, 0], "parse goal string")
	check(PaneState.parse_state("bad") == PaneState.GOAL, "parse invalid falls back to goal")
	var dup := [1, 2, 3, 4, 5, 6, 7, 8, 8]
	check(not PaneState.is_valid_tiles(dup), "duplicate tile rejected")
	check(not PaneState.is_valid_tiles([1, 2, 3]), "short tile list rejected")
	check(not PaneState.is_valid_tiles("123456780"), "string rejected as tile array")
	check(PaneState.is_valid_tiles([0, 1, 2, 3, 4, 5, 6, 7, 8]), "full permutation accepted")
	check(PaneState.is_solvable([1, 2, 3, 4, 5, 6, 7, 8, 0]), "goal permutation solvable")
	check(not PaneState.is_solvable([2, 1, 3, 4, 5, 6, 7, 8, 0]), "single inversion unsolvable")
	check(not PaneState.is_solvable([1, 2, 3, 4, 5, 6, 8, 7, 0]), "odd parity unsolvable")
	check(PaneState.is_solvable([2, 1, 4, 3, 5, 6, 7, 8, 0]), "even parity solvable")
	check(PaneState.state_string([2, 1, 4, 3, 5, 6, 7, 8, 0]) == "214356780", "state_string round-trip")
	var fresh = PaneState.new()
	check(not fresh.is_solved(), "fresh state begins on scene 1 unsolved")
	# The fresh state is scene 1, not the solved goal — verify solved helper directly.
	var g = PaneState.new()
	g.tiles = [1, 2, 3, 4, 5, 6, 7, 8, 0]
	check(g.is_solved() and g.tiles_in_place() == 8 and g.blank_index() == 8, "goal state helpers")
	check(g.find_hint()["index"] == -1, "goal has no hint")
	check(g.shortest_moves() == 0, "goal shortest moves zero")
	check(not g.can_move(4) and not g.can_move(8), "goal has no movable pane")
	# Verify the A* distance on a known farthest-style state equals 24.
	var far = PaneState.new()
	far.tiles = PaneState.parse_state("587236041")
	check(far.shortest_moves() == 24, "last scene start has true distance 24")


func _test_scene_start_states() -> void:
	var a = PaneState.new()
	a.start_level(0, 0)
	var b = PaneState.new()
	b.start_level(0, 0)
	check(a.tiles == b.tiles and a.start_tiles == b.start_tiles, "scene deterministic")
	check(a.tiles == a.start_tiles, "starting tiles match start")
	check(a.par == 6 and a.turns == 0 and a.total_turns == 0, "first scene par six fresh")
	check(a.level_complete == false and a.last_result == "", "first scene fresh flags")
	check(a.goal_progress_text().begins_with("IN PLACE "), "progress text format")
	var c = PaneState.new()
	c.start_level(0, 1)
	check(c.scene_seed == 2 and c.tiles != a.tiles, "second scene uses seed 2")
	var d = PaneState.new()
	d.start_level(5, 3)
	check(d.current_level_number() == 24 and d.is_last_chapter(), "last scene numbering")
	check(d.par == 24, "last scene par twenty-four")
	check(d.total_levels() == 24 and Data.CHAPTERS.size() * Data.LEVELS_PER_CHAPTER == 24, "total levels")
	# Every start state is reproduced from parse_state.
	for gidx in range(24):
		var st = PaneState.new()
		st.start_level(gidx / 4, gidx % 4)
		check(st.tiles == PaneState.parse_state(str(Data.START_STATES[gidx])), "start parsed %d" % gidx)
		check(PaneState.is_solvable(st.tiles), "start solvable %d" % gidx)


func _test_tap_and_hint_rules() -> void:
	var st = PaneState.new()
	st.start_level(0, 0)
	var before: Array = st.tiles.duplicate()
	var blank_before: int = st.blank_index()
	check(blank_before >= 0 and st.tile_at(blank_before) == 0, "blank index located")
	check(not st.can_move(blank_before), "blank itself cannot move")
	# Find a non-adjacent tile and verify it is rejected without cost.
	var far_idx := -1
	for i in range(9):
		if i != blank_before and not st.can_move(i):
			far_idx = i
			break
	check(far_idx >= 0, "found non-adjacent pane")
	var bad: Dictionary = st.tap(far_idx)
	check(str(bad["result"]) == "invalid" and st.turns == 0 and st.tiles == before, "non-adjacent tap rejected without cost")
	bad = st.tap(-1)
	check(str(bad["result"]) == "invalid" and st.turns == 0, "negative index rejected")
	bad = st.tap(9)
	check(str(bad["result"]) == "invalid" and st.turns == 0, "index nine rejected")
	var hi := int(st.find_hint()["index"])
	check(hi >= 0 and hi < 9, "opening hint targets a pane")
	check(st.can_move(hi), "hinted pane is adjacent to gap")
	check(hi != blank_before and int(before[hi]) != 0, "hint is not the gap")
	var res: Dictionary = st.tap(hi)
	check(str(res["result"]) == "moved" and int(res["index"]) == hi, "tap returns moved")
	check(int(res["tile"]) == int(before[hi]), "tap reports moved tile value")
	check(st.turns == 1 and st.total_turns == 1 and st.last_tapped == hi, "tap counters update")
	check(st.last_result == "moved", "last result moved")
	check(st.tiles[blank_before] == int(before[hi]) and st.tiles[hi] == 0, "swapped tile and gap only")
	check(st.blank_index() == hi, "blank moves to tapped cell")
	for i in range(9):
		if i != hi and i != blank_before:
			check(int(st.tiles[i]) == int(before[i]), "other panes unchanged %d" % i)
	# Reset restores the exact starting board and removes this scene's moves.
	st.reset_scene()
	check(st.tiles == st.start_tiles and st.turns == 0 and st.total_turns == 0, "reset restores start and counters")
	check(st.tiles == before, "reset equals original start tiles")
	# Solve via hints: exactly par moves.
	var steps := 0
	while not st.level_complete and steps < 40:
		var idx := int(st.find_hint()["index"])
		check(idx >= 0, "hint available while unsolved step %d" % steps)
		check(st.can_move(idx), "hint always movable step %d" % steps)
		var r: Dictionary = st.tap(idx)
		steps += 1
		if st.level_complete:
			check(str(r["result"]) == "level_complete", "final tap reports level_complete")
		else:
			check(str(r["result"]) == "moved", "non-final tap reports moved")
	check(st.level_complete and st.is_solved(), "scene solved via hints")
	check(steps == st.par, "hint path takes exactly par moves")
	check(st.tiles_in_place() == 8 and st.blank_index() == 8, "goal has eight in place and gap at end")
	check(st.goal_progress_text() == "IN PLACE 8 / 8  ·  MOVES %d  ·  PAR %d" % [st.par, st.par], "goal text after solve")
	check(int(st.find_hint()["index"]) == -1, "no hint after completion")
	check(str(st.tap(0)["result"]) == "complete", "completed light ignores taps")
	var frozen: Array = st.tiles.duplicate()
	st.reset_scene()
	check(st.tiles == frozen and st.level_complete, "reset ignored after completion")
	# A deliberate detour is always recoverable; hints remain optimal from the new state.
	var detour = PaneState.new()
	detour.start_level(0, 1)
	var first_best := int(detour.find_hint()["index"])
	detour.tap(first_best)
	var alt := -1
	for i in range(9):
		if detour.can_move(i) and int(detour.find_hint()["index"]) != i:
			alt = i
			break
	check(alt >= 0, "alternative legal move exists")
	detour.tap(alt)
	check(detour.turns == 2 and not detour.level_complete, "detour counted and not solved")
	var remaining := detour.shortest_moves()
	var followed := 0
	var guard := 0
	while not detour.level_complete and guard < 40:
		var idx2 := int(detour.find_hint()["index"])
		check(idx2 >= 0, "hint after detour")
		detour.tap(idx2)
		followed += 1
		guard += 1
	check(detour.level_complete, "detour state eventually solved via hints")
	check(followed == remaining, "post-detour hints are shortest from detour state")
	check(remaining <= detour.par, "shortest from detour no longer than original par")


func _test_all_scenes_solvable() -> void:
	var previous_par := 0
	for gidx in range(24):
		var st = PaneState.new()
		st.start_level(gidx / 4, gidx % 4)
		var ok := true
		var initial_par: int = st.par
		check(initial_par >= previous_par, "par table monotone at %d" % gidx)
		previous_par = initial_par
		for _k in range(initial_par + 2):
			if st.level_complete:
				break
			var idx := int(st.find_hint()["index"])
			if idx < 0:
				ok = false
				break
			var r: Dictionary = st.tap(idx)
			if str(r.get("result", "")) == "invalid" or str(r.get("result", "")) == "complete":
				ok = false
				break
		check(ok and st.level_complete and st.is_solved(), "scene %d solvable in par %d" % [gidx + 1, initial_par])
		check(st.turns == initial_par, "scene %d solved in exactly par moves" % (gidx + 1))
		check(st.shortest_moves() == 0, "scene %d zero moves remaining" % (gidx + 1))
		check(st.tiles_in_place() == 8 and st.blank_index() == 8, "scene %d ends at goal" % (gidx + 1))


func _test_choices_and_endings() -> void:
	var s = PaneState.new()
	s.start_new_game()
	check(s.choose("open") == "invalid", "cannot choose before chapter ends")
	check(s.choose("bogus") == "invalid", "bogus choice rejected")
	var picks := ["open", "open", "seal", "open", "open", "seal"]
	for ci in range(6):
		check(s.chapter_index == ci, "at chapter %d" % ci)
		check(not s.chapter_complete, "chapter not complete before fourth light %d" % ci)
		s.chapter_complete = true
		var got: String = s.choose(picks[ci])
		if ci < 5:
			check(got == "chosen", "chapter %d choice accepted" % ci)
		else:
			check(got == "open", "four reveal choices trigger reveal ending")
		check(s.choose("seal") == "invalid", "second choice in same chapter rejected")
		check(s.choose("bogus") == "invalid", "bogus second choice rejected")
		var nxt: String = s.advance_after_choice()
		if ci < 5:
			check(nxt == "next_chapter" and s.chapter_index == ci + 1 and s.level_index == 0 and not s.chapter_complete, "advance to chapter %d" % (ci + 1))
		else:
			check(nxt == "ending" and s.is_finished() and s.ending == "open", "final advance leads to reveal ending")
	check(s.open_count() == 4, "reveal count four")
	var t = PaneState.new()
	t.start_new_game()
	for ci in range(6):
		t.chapter_complete = true
		var cid := "open" if ci < 3 else "seal"
		t.choose(cid)
		t.advance_after_choice()
	check(t.ending == "seal" and t.open_count() == 3, "three reveal choices trigger seal ending")
	check(t.is_finished(), "seal ending counts as finished")
	var u = PaneState.new()
	u.start_new_game()
	for ci in range(6):
		u.chapter_complete = true
		u.choose("open")
		u.advance_after_choice()
	check(u.ending == "open" and u.open_count() == 6, "six reveal choices trigger reveal ending")
	check(u.choose("seal") == "invalid", "cannot choose after ending")
	check(u.advance_after_choice() == "ending", "advance after ending stays ending")
	# advance_level progression across chapter boundary.
	var v = PaneState.new()
	v.start_level(0, 3)
	check(not v.advance_level(), "cannot advance unsolved light")
	v.level_complete = true
	check(v.advance_level(), "fourth light closes chapter")
	check(v.chapter_complete and not v.level_complete and v.chapter_index == 0, "chapter complete pending choice")
	var w = PaneState.new()
	w.start_level(0, 0)
	w.level_complete = true
	check(not w.advance_level(), "first light advances within chapter")
	check(w.level_index == 1 and w.turns == 0 and w.level_complete == false, "next light fresh")
	check(w.tiles == w.start_tiles, "next light restores its start")


func _solve_to_completion(st) -> void:
	var guard := 0
	while not st.level_complete and guard < 60:
		var nxt := int(st.find_hint()["index"])
		if nxt < 0:
			break
		st.tap(nxt)
		guard += 1


func _test_save_load_and_corruption() -> void:
	var st = PaneState.new()
	st.start_level(1, 2)
	var hi := int(st.find_hint()["index"])
	st.tap(hi)
	# Add one more legal move if possible to exercise mid-solution state.
	for i in range(9):
		if st.can_move(i) and int(st.find_hint()["index"]) != i:
			st.tap(i)
			break
	st.hints_used = 2
	var snap: Dictionary = st.serialize()
	check(int(snap["version"]) == 1, "save version one")
	check(snap.has("tiles") and snap.has("turns") and snap.has("choices") and snap.has("ending"), "save fields")
	var re = PaneState.new()
	check(re.load_dict(snap), "load accepts serialized state")
	check(re.chapter_index == 1 and re.level_index == 2, "load restores chapter and light")
	check(re.tiles == st.tiles and re.start_tiles == st.start_tiles, "load restores current and start tiles")
	check(re.turns == st.turns and re.total_turns == st.total_turns and re.hints_used == 2, "load restores counters")
	check(re.par == st.par and re.goal_progress_text() == st.goal_progress_text(), "load restores par and progress")
	check(re.is_solved() == st.is_solved(), "load restores solved flag")
	# A partially solved light can be resumed and finished through hints.
	_solve_to_completion(re)
	check(re.level_complete and re.is_solved(), "loaded light finishes through remaining hints")
	# Solved state survives save/load.
	var solved = PaneState.new()
	solved.start_level(0, 0)
	_solve_to_completion(solved)
	var sr = PaneState.new()
	sr.load_dict(solved.serialize())
	check(sr.level_complete and sr.is_solved(), "solved state preserved")
	# Pending chapter choice survives save/load.
	var c = PaneState.new()
	c.start_new_game()
	c.chapter_complete = true
	c.choose("open")
	var cr = PaneState.new()
	cr.load_dict(c.serialize())
	check(cr.chapter_complete and cr.choice_made() and cr.choices == ["open"], "pending choice preserved")
	check(cr.level_index == 3 and cr.level_complete, "pending choice rebuilds last light of chapter")
	# Ending survives save/load.
	var e = PaneState.new()
	e.start_new_game()
	for ci in range(6):
		e.chapter_complete = true
		e.choose("open")
		e.advance_after_choice()
	var er = PaneState.new()
	er.load_dict(e.serialize())
	check(er.ending == "open" and er.is_finished(), "ending preserved")
	check(er.chapter_index == 5 and er.choices == ["open", "open", "open", "open", "open", "open"], "ending restores choices")
	# Invalid ending and choices sanitised.
	var bad_end = PaneState.new()
	bad_end.load_dict({"chapter_index": 2, "level_index": 1, "ending": "explode", "choices": ["open", "hack", "seal"]})
	check(bad_end.ending == "" and bad_end.choices == ["open", "seal"], "bad ending and choices sanitised")
	# Unsolvable saved tile order is discarded and rebuilt to the scene's start.
	var unsolv = PaneState.new()
	unsolv.load_dict({"chapter_index": 0, "level_index": 1, "tiles": [2, 1, 3, 4, 5, 6, 7, 8, 0], "turns": 9})
	check(unsolv.tiles == unsolv.start_tiles and unsolv.turns == 0, "unsolvable saved tiles rebuilt")
	check(PaneState.is_solvable(unsolv.tiles), "rebuilt tiles solvable")
	# Corrupt payloads never crash and rebuild a valid scene.
	var bad_payloads := [
		{},
		{"tiles": [1, 2], "chapter_index": 99, "level_index": -5},
		{"tiles": ["x", "y", "z", "x", "y", "z", "x", "y", "z"], "chapter_index": 2, "level_index": 3},
		{"tiles": [0, 0, 0, 0, 0, 0, 0, 0, 9]},
		{"tiles": [1, 2, 3, 4, 5, 6, 7, 8, 8]},
		{"chapter_index": "x", "level_index": 999, "turns": "many", "total_turns": -50},
		{"tiles": [], "turns": -12, "hints_used": "none"},
	]
	for bad in bad_payloads:
		var b = PaneState.new()
		check(b.load_dict(bad), "corrupt dict still returns true")
		check(b.tiles.size() == 9 and b.start_tiles.size() == 9, "corrupt dict rebuilt nine tiles")
		check(b.chapter_index >= 0 and b.chapter_index < 6 and b.level_index >= 0 and b.level_index < 4, "corrupt dict indices valid")
		check(b.turns >= 0 and b.total_turns >= 0 and b.hints_used >= 0, "corrupt dict counters valid")
		check(b.tiles == b.start_tiles and b.turns == 0, "corrupt tiles rebuilt to start")
		check(PaneState.is_valid_tiles(b.tiles) and PaneState.is_solvable(b.tiles), "corrupt dict rebuilt valid and solvable")
	check(PaneState.new().load_dict("not a dict") == false, "non-dict rejected")
	check(PaneState.new().load_dict(123) == false, "int rejected")


func _test_meta_state() -> void:
	var path := "user://pane_room_rules_test.json"
	if FileAccess.file_exists(path):
		DirAccess.remove_absolute(ProjectSettings.globalize_path(path))
	var m = MetaState.new(path)
	check(m.get_setting("sound_on") == true and m.get_setting("reduce_motion") == false, "default settings")
	check(m.get_setting("high_contrast") == false and m.get_setting("large_text") == false, "default accessibility off")
	m.set_setting("reduce_motion", true)
	m.save_progress(PaneState.new())
	check(m.seen_characters.has("cecily") and m.seen_characters.has("thomas"), "chapter 0 cast marked seen")
	check(not m.seen_characters.has("maud") and not m.seen_characters.has("tobias"), "later cast hidden at chapter 0")
	check(m.has_progress(), "progress stored")
	var s1 = PaneState.new()
	s1.start_level(1, 0)
	m.save_progress(s1)
	check(m.seen_characters.has("maud"), "maud appears in chapter 2")
	check(not m.seen_characters.has("tobias"), "tobias still hidden in chapter 2")
	s1.start_level(4, 0)
	m.save_progress(s1)
	check(m.seen_characters.has("tobias"), "tobias appears in chapter 5")
	var m2 = MetaState.new(path)
	m2.load_save()
	check(m2.get_setting("reduce_motion") == true, "setting persists")
	check(m2.seen_characters == m.seen_characters, "cast persists")
	check(m2.has_progress() and int(m2.load_progress()["chapter_index"]) == 4, "progress persists")
	m2.mark_ending("open")
	check(m2.has_ending("open"), "ending marked")
	check(not m2.has_ending("bogus"), "unknown ending not marked")
	m2.mark_ending("open")
	check(m2.endings_seen.size() == 1, "ending marked once")
	m2.reset_all()
	var m3 = MetaState.new(path)
	m3.load_save()
	check(not m3.has_progress() and m3.get_setting("reduce_motion") == false, "reset clears save")
	if FileAccess.file_exists(path):
		DirAccess.remove_absolute(ProjectSettings.globalize_path(path))
