extends SceneTree
## Drives the real Main scene through title, menus, all 24 sliding-glass lights,
## both ending thresholds and all major overlays using the same handlers as touch input.

const Data = preload("res://scripts/data.gd")

var checks := 0
var failures := 0
var main: Node


func check(cond: bool, label: String) -> void:
	checks += 1
	if not cond:
		failures += 1
		print("FAIL ", label)


func _initialize() -> void:
	OS.set_environment("DECK_TEST", "1")
	_run.call_deferred()


func _run() -> void:
	var path := "user://pane_room_test_save.json"
	if FileAccess.file_exists(path):
		DirAccess.remove_absolute(ProjectSettings.globalize_path(path))
	main = load("res://scenes/Main.tscn").instantiate()
	root.add_child(main)
	await process_frame
	await process_frame
	_test_title_and_overlays()
	_test_new_game_and_board_controls()
	_test_full_campaign_open_ending()
	_test_continue_and_menu_settings()
	_test_restart_chapter_and_sealed_ending()
	print("PLAYTHROUGH ", "PASS" if failures == 0 else "FAIL", " ", checks, " checks, ", failures, " failures")
	main.queue_free()
	await process_frame
	if FileAccess.file_exists(path):
		DirAccess.remove_absolute(ProjectSettings.globalize_path(path))
	quit(0 if failures == 0 else 1)


func _test_title_and_overlays() -> void:
	check(main.screen == "title", "starts on title")
	check(main.overlay_kind == "title", "title overlay open")
	check(main.scene_view.visible == false and main.board_view.visible == false, "gameplay hidden on title")
	check(main._title_cta_text() == "BEGIN THE RESTORATION", "fresh CTA")
	main._on_open_howto()
	check(main.overlay_kind == "howto", "howto opens")
	check(main.overlay_vbox.get_child_count() >= 5, "howto has content")
	main._on_sub_back()
	check(main.overlay_kind == "title", "howto returns to title")
	main._on_open_characters()
	check(main.overlay_kind == "characters", "characters opens")
	check(main.overlay_vbox.get_child_count() >= 6, "characters lists the cast")
	main._on_sub_back()
	check(main.overlay_kind == "title", "characters returns to title")
	main._on_open_settings()
	check(main.overlay_kind == "settings", "settings opens")
	check(main.meta.get_setting("reduce_motion") == false, "motion default off")
	main._on_toggle_setting("reduce_motion")
	check(main.meta.get_setting("reduce_motion") == true, "reduce motion toggled")
	check(main.backdrop.reduce_motion == true and main.board_view.reduce_motion == true and main.scene_view.reduce_motion == true, "motion applied to all views")
	main._on_toggle_setting("high_contrast")
	check(main.meta.get_setting("high_contrast") == true and main.backdrop.high_contrast == true and main.board_view.high_contrast == true, "high contrast applied")
	main._on_toggle_setting("large_text")
	check(main.meta.get_setting("large_text") == true, "large text toggled")
	main._on_toggle_setting("sound_on")
	check(main.meta.get_setting("sound_on") == false, "sound toggled off")
	main._on_toggle_setting("reduce_motion")
	main._on_toggle_setting("high_contrast")
	main._on_toggle_setting("large_text")
	main._on_toggle_setting("sound_on")
	check(main.meta.get_setting("sound_on") == true, "sound restored")
	main._on_sub_back()
	check(main.overlay_kind == "title", "settings returns to title")


func _test_new_game_and_board_controls() -> void:
	main._on_title_primary()
	check(main.screen == "game", "game screen after begin")
	check(main.state.chapter_index == 0 and main.state.level_index == 0, "state fresh")
	check(main.overlay_kind == "chapter_intro", "chapter intro opens")
	check(main.board_view.mouse_filter == Control.MOUSE_FILTER_IGNORE, "board locked during chapter intro")
	check(main.scene_view.visible == true and main.board_view.visible == true, "scene and board visible under intro")
	var locked_idx := int(main.state.find_hint()["index"])
	main._on_tile_tapped(locked_idx)
	check(main.state.turns == 0, "tap ignored while intro open")
	main._on_chapter_begin()
	check(main.overlay_kind == "", "intro closes")
	check(main.board_view.mouse_filter == Control.MOUSE_FILTER_STOP, "board unlocked")
	check(main.chapter_label.text.contains("CHAPTER I"), "header chapter label")
	check(main.chapter_title_label.text == "The West Porch", "chapter title shown")
	check(main.goal_title_label.text == "The Broken Boarding", "first light name shown")
	check(main.scene_counter_label.text == "LIGHT 1 / 24", "light counter shown")
	check(main.goal_step_label.text == "LIGHT 1 OF 24", "light step shown")
	check(main.scene_view.left_id == "cecily" and main.scene_view.right_id == "thomas", "scene cast starts cecily and thomas")
	check(main.speaker_label.text == "THE PANE ROOM", "narrator speaker label")
	check(main.board_view.state == main.state, "board view bound to state")
	check(main.info_label.text.contains("HINT is free"), "info line mentions free hint")
	check(main.goal_progress_label.text == main.state.goal_progress_text(), "progress label matches state")
	# Board geometry maps every cell centre back to its index.
	for i in range(9):
		check(main.board_view.index_at(main.board_view.cell_center(i)) == i, "cell centre hit-test %d" % i)
	check(main.board_view.index_at(Vector2(-5, -5)) == -1, "outside board misses")
	# Free hint highlights an adjacent solution pane.
	var first_hint: int = int(main.state.find_hint()["index"])
	main._on_hint_pressed()
	check(main.board_view.hint_index == first_hint, "hint highlights a solution pane")
	check(main.state.can_move(first_hint), "hint is adjacent to gap")
	check(main.info_label.text.contains("golden ring"), "hint info shown")
	check(main.state.hints_used == 1, "hint counter increments")
	# Tapping the hinted pane slides it through the real handler.
	var before_place: int = main.state.tiles_in_place()
	main._on_tile_tapped(first_hint)
	check(main.last_result == "moved", "hinted pane slides")
	check(main.state.turns == 1, "move counted")
	check(main.board_view.flash_time > 0.0, "move flash triggered")
	check(main.board_view.hint_index == -1, "hint clears after a move")
	check(main.info_label.text.contains("slid home"), "move info shown")
	check(main.goal_progress_label.text == main.state.goal_progress_text(), "progress label updates after move")
	check(main.state.tiles_in_place() >= 0 and main.state.tiles_in_place() <= 8, "in-place count valid")
	# A non-adjacent tap is rejected without cost.
	var non_adj := -1
	for i in range(9):
		if not main.state.can_move(i) and i != main.state.blank_index():
			non_adj = i
			break
	check(non_adj >= 0, "found non-adjacent cell")
	var turns_before: int = main.state.turns
	main._on_tile_tapped(non_adj)
	check(main.state.turns == turns_before, "non-adjacent tap costs nothing")
	# Repeated hints remain free.
	main._on_hint_pressed()
	var second_hint: int = main.board_view.hint_index
	check(second_hint >= 0 and main.state.can_move(second_hint), "second hint available and movable")
	check(main.state.hints_used == 2, "second hint counted")
	main._on_menu_pressed()
	check(main.overlay_kind == "menu" and main.board_view.mouse_filter == Control.MOUSE_FILTER_IGNORE, "menu locks board")
	main._on_resume()
	check(main.overlay_kind == "" and main.board_view.mouse_filter == Control.MOUSE_FILTER_STOP, "resume unlocks board")
	# Restart this light restores the initial board for free.
	var legal_extra := int(main.state.find_hint()["index"])
	main._on_tile_tapped(legal_extra)
	check(main.state.turns >= 2, "extra move made")
	main._on_menu_pressed()
	main._on_restart_seal()
	check(main.overlay_kind == "" and main.board_view.mouse_filter == Control.MOUSE_FILTER_STOP, "restart light returns to board")
	check(main.state.tiles == main.state.start_tiles and main.state.turns == 0, "restart light restores tiles and moves")
	check(main.info_label.text.contains("first places"), "restart light info shown")
	check(before_place >= 0, "sanity in-place count")


func _finish_light_easy() -> void:
	if main.overlay_kind == "chapter_intro":
		main._on_chapter_begin()
	check(main.overlay_kind == "", "light starts with board open")
	var safety := 0
	while not main.state.level_complete and safety < 45:
		var idx: int = int(main.state.find_hint()["index"])
		if idx < 0:
			break
		main._on_tile_tapped(idx)
		safety += 1
	if main.overlay_kind != "level_complete":
		check(false, "expected level_complete overlay, got " + str(main.overlay_kind))
		return
	check(main.last_result == "level_complete", "light completes via real handler")
	check(main.state.turns == main.state.par, "light solved in par moves")
	var par_text_found := false
	for child in main.overlay_vbox.get_children():
		if child is Label and child.text.contains("par %d" % main.state.par):
			par_text_found = true
	check(par_text_found, "completion overlay shows par")
	main._on_complete_next()


func _test_full_campaign_open_ending() -> void:
	_finish_light_easy()
	check(main.state.level_index == 1, "advances to light 2")
	check(main.state.turns == 0 and not main.state.level_complete, "new light builds fresh")
	check(main.goal_title_label.text == "The Red Glove", "light 2 name shown")
	check(main.overlay_kind == "", "next light unlocks board")
	check(main.board_view.mouse_filter == Control.MOUSE_FILTER_STOP, "board unlocked for light 2")
	for _i in range(3):
		_finish_light_easy()
	check(main.overlay_kind == "choice", "chapter I choice opens after fourth light")
	check(main.state.chapter_complete, "state chapter complete")
	check(main.board_view.mouse_filter == Control.MOUSE_FILTER_IGNORE, "board locked under choice")
	main._on_choice("open")
	check(main.state.choice_made() and main.state.choices == ["open"], "reveal choice recorded")
	check(main.overlay_kind == "chapter_outro", "chapter outro opens")
	main._on_outro_continue()
	check(main.overlay_kind == "chapter_intro", "chapter II intro opens")
	check(main.state.chapter_index == 1 and main.state.level_index == 0, "chapter II loaded")
	main._on_chapter_begin()
	check(main.overlay_kind == "", "chapter II begins")
	check(main.scene_view.chapter_index == 1, "scene chapter updated")
	check(main.chapter_title_label.text == "The Glass Loft", "chapter II title")
	check(main.goal_title_label.text == "The Cutting Bench", "chapter II first light")
	check(main.speaker_label.text == "CECILY WARD", "chapter II first speaker label")
	# Choices: open, seal, open, open, seal, open -> 4 reveals total.
	var choices := ["seal", "open", "open", "seal", "open"]
	var first_light_names := ["The Cutting Bench", "The Subscription Book", "The Bell Rope", "The Lead Vault", "The Twenty-Four Lights"]
	var chapter_titles := ["The Glass Loft", "The Chapter House", "The Bell Stair", "The Lead Vault", "The Pane Room"]
	for ci in range(1, 6):
		check(main.chapter_title_label.text == chapter_titles[ci - 1], "chapter %d title shown" % (ci + 1))
		check(main.goal_title_label.text == first_light_names[ci - 1], "chapter %d first light name" % (ci + 1))
		if ci == 1:
			for _i in range(3):
				_finish_light_easy()
			check(main.state.level_index == 3, "chapter II reaches Maud's ledger light")
			check(main.goal_title_label.text == "Maud's Ledger", "chapter II light 4 name")
			check(main.scene_view.right_id == "maud", "chapter II later scene shows maud")
			_finish_light_easy()
		elif ci == 2:
			check(main.scene_view.right_id == "maud", "chapter III cast shows maud")
			for _i in range(4):
				_finish_light_easy()
		elif ci == 4:
			for _i in range(3):
				_finish_light_easy()
			check(main.state.level_index == 3, "chapter V reaches last letter light")
			check(main.scene_view.right_id == "tobias", "chapter V cast shows tobias on his letter")
			_finish_light_easy()
		else:
			for _i in range(4):
				_finish_light_easy()
		check(main.overlay_kind == "choice", "chapter %d choice opens" % (ci + 1))
		var cid: String = choices[ci - 1]
		main._on_choice(cid)
		check(main.overlay_kind == "chapter_outro", "chapter %d outro opens" % (ci + 1))
		if ci < 5:
			main._on_outro_continue()
			check(main.overlay_kind == "chapter_intro", "next chapter intro")
			main._on_chapter_begin()
	check(main.state.ending == "open", "reveal ending computed")
	check(main.state.open_count() == 4, "four reveal choices")
	main._on_outro_continue()
	check(main.overlay_kind == "ending", "ending overlay opens")
	check(main.state.is_finished() == true, "state finished")
	var text_found := false
	for child in main.overlay_vbox.get_children():
		if child is Label and child.text.contains("REVEAL THE WINDOW"):
			text_found = true
	check(text_found, "reveal ending title shown")
	check(main.meta.has_ending("open"), "ending recorded in meta")
	check(main.meta.seen_characters.has("tobias"), "tobias recorded in meta")
	main._on_ending_title()
	check(main.screen == "title" and main.overlay_kind == "title", "ending returns to title")
	check(main._title_cta_text() == "BEGIN AGAIN", "finished CTA changes")


func _test_continue_and_menu_settings() -> void:
	main._on_title_primary()
	check(main.screen == "game" and main.state.chapter_index == 0 and main.state.ending == "", "begin again resets state")
	check(main.overlay_kind == "chapter_intro", "new game shows chapter intro")
	main._on_chapter_begin()
	_finish_light_easy()
	check(main.state.level_index == 1, "progressed to light 2")
	main._on_menu_pressed()
	check(main.overlay_kind == "menu", "menu opens")
	check(main.board_view.mouse_filter == Control.MOUSE_FILTER_IGNORE, "board locked under menu")
	main._on_menu_settings()
	check(main.overlay_kind == "settings", "settings opens from menu")
	main._on_toggle_setting("reduce_motion")
	check(main.meta.get_setting("reduce_motion") == true, "motion toggled in game settings")
	main._on_toggle_setting("reduce_motion")
	main._on_sub_back()
	check(main.overlay_kind == "menu", "settings back to menu")
	main._on_resume()
	check(main.overlay_kind == "", "resume closes overlay")
	check(main.board_view.mouse_filter == Control.MOUSE_FILTER_STOP, "resume unlocks board")
	check(main.state.level_index == 1, "resume keeps light progress")
	main._on_menu_pressed()
	main._on_menu_howto()
	check(main.overlay_kind == "howto", "howto opens from menu")
	main._on_sub_back()
	check(main.overlay_kind == "menu", "howto back to menu")
	main._on_resume()
	main._on_menu_pressed()
	main._on_menu_title()
	check(main.screen == "title" and main.overlay_kind == "title", "menu title returns")
	check(main._title_cta_text() == "CONTINUE CHAPTER I", "continue CTA shown")
	main._on_title_primary()
	check(main.screen == "game" and main.state.level_index == 1, "continue resumes progress")
	check(main.overlay_kind == "", "continue re-enters board without replaying intro")
	check(main.board_view.mouse_filter == Control.MOUSE_FILTER_STOP, "continue unlocks board")


func _test_restart_chapter_and_sealed_ending() -> void:
	var legal := int(main.state.find_hint()["index"])
	main._on_tile_tapped(legal)
	check(main.state.turns == 1, "move before restart chapter")
	main._on_menu_pressed()
	main._on_restart_chapter()
	check(main.state.level_index == 0 and main.state.turns == 0 and main.state.tiles == main.state.start_tiles, "restart chapter resets light")
	check(main.overlay_kind == "chapter_intro", "restart shows intro")
	main._on_chapter_begin()
	check(main.overlay_kind == "", "restart begins")
	main._on_menu_pressed()
	main._on_menu_title()
	check(main.screen == "title", "final title")
	main._on_new_game()
	check(main.state.chapter_index == 0 and main.state.level_index == 0, "new game from title resets")
	main._on_chapter_begin()
	var choices := ["open", "open", "seal", "seal", "seal", "seal"]
	for ci in range(6):
		for _i in range(4):
			_finish_light_easy()
		check(main.overlay_kind == "choice", "sealed run chapter %d choice" % (ci + 1))
		main._on_choice(choices[ci])
		if ci < 5:
			main._on_outro_continue()
			check(main.overlay_kind == "chapter_intro", "sealed run next intro %d" % (ci + 1))
			main._on_chapter_begin()
	check(main.state.ending == "seal", "two reveal choices trigger seal ending")
	check(main.state.open_count() == 2, "sealed run reveal count two")
	main._on_outro_continue()
	check(main.overlay_kind == "ending", "sealed ending overlay opens")
	var seal_title := false
	for child in main.overlay_vbox.get_children():
		if child is Label and child.text.contains("SEAL THE WINDOW"):
			seal_title = true
	check(seal_title, "sealed ending title shown")
	check(main.meta.has_ending("seal"), "seal ending recorded in meta")
	main._on_ending_title()
	check(main._title_cta_text() == "BEGIN AGAIN", "sealed ending returns to finished title")
