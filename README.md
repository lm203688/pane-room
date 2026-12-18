# Hidden Ones: The Pane Room

Godot 4.8 game **Hidden Ones G17 — The Pane Room**, a story-rich sliding-glass puzzle mystery for iOS (iPhone/iPad): six chapters, 24 leaded lights, four named characters and two endings.

October, 1897. A gale has torn the boarding from the west window of St. Orison's Chapel on Hallow Reach, and glass restorer Cecily Ward returns to find the Mercy Light scattered into twenty-four smaller lights. Each light is a three-by-three leaded frame holding eight numbered glass panes and one empty socket. Slide the panes true, one light at a time, read the parish ledger with the sexton and the chapter-house archivist, and decide at dawn whether the restored window — and the account hidden in its twenty-fourth light — should be revealed or sealed.

## Run locally

Requires Godot 4.8 (standard build). Open the folder in Godot or run headless:

```bash
godot --headless --path . --import
godot --headless --path . -s res://tests/test_rules.gd
godot --headless --fixed-fps 60 --path . -s res://tests/test_playthrough.gd
```

Screenshots (needs Xvfb on Linux):

```bash
xvfb-run -a -s "-screen 0 720x1280x24" godot --path . --resolution 720x1280 --rendering-driver opengl3 --audio-driver Dummy -s res://scripts/capture_shots.gd -- --capture
DECK_SHOT_DIR=$PWD/shots-tall xvfb-run -a -s "-screen 0 1320x2868x24" godot --path . --resolution 1320x2868 --rendering-driver opengl3 --audio-driver Dummy -s res://scripts/capture_shots.gd -- --capture
DECK_SHOT_DIR=$PWD/shots-ipad xvfb-run -a -s "-screen 0 2100x2800x24" godot --path . --resolution 2064x2752 --rendering-driver opengl3 --audio-driver Dummy -s res://scripts/capture_shots.gd -- --capture
python3 tools/make_store_shots.py shots-tall shots-ipad store
```

## How to play

- Each light is a 3×3 leaded frame of eight numbered glass panes (1–8) and one empty socket. The solved order is 1 2 3 / 4 5 6 / 7 8 gap.
- Tap any pane directly above, below, left or right of the gap to slide it in. MENU → RESTART THIS LIGHT restores the starting order at no cost.
- **HINT** is free and unlimited and rings the next pane in a shortest solution from the current state. There is no timer and no penalty.
- Twenty-four fixed starting states are arranged in six chapters of four. Every state is reachable from the solved 8-puzzle; par rises monotonically from 6 to 24 moves and is the true shortest solution length.
- Every fourth light closes a chapter with a two-way story choice. Six chapters lead to one of two endings: **REVEAL THE WINDOW** (4+ reveal choices) or **SEAL THE WINDOW** (otherwise).
- **CHARACTERS** introduces Cecily Ward, Thomas Pell, Maud Alder and Tobias Ward; **SETTINGS** offers Reduce Motion, High Contrast, Large Text and Sound.

## Project layout

- `scripts/data.gd` — content: six chapters, 24 fixed light boards and par moves, four characters, two endings and all dialogue.
- `scripts/pane_state.gd` — pure 8-puzzle rules: 3×3 sliding-pane state, adjacency, move/reset, inversion-parity validation, A* shortest-path hints (Manhattan heuristic), chapter choices, endings, serialization and sanitising.
- `scripts/meta_state.gd` — JSON local save: comfort settings, progress, seen characters and endings.
- `scripts/board_view.gd` — procedural leaded-glass board: each numbered pane carries its own fragment of a chapter rose window, with empty socket, gold hint ring, move flash and hit testing.
- `scripts/backdrop_view.gd` / `scripts/crest_view.gd` — storm-night Hallow Reach backdrop with the chapel and its glowing west window, and a nine-pane crest.
- `scripts/scene_view.gd` — procedural chapel scenes with paper-cut portraits of the four characters.
- `scripts/main.gd` — title, game, story overlays, chapter intros/outros, choices, ending, settings, audio and pointer UI.
- `tests/test_rules.gd` — 1,036 checks covering content, permutation/parity rules, optimal A* distances for all 24 boards, tap/reset, detours, endings, save/load and corruption.
- `tests/test_playthrough.gd` — 362 checks driving the real Main scene through menus, all 24 lights, both endings, restart, continue and settings.
- `tools/gen_assets.py` / `tools/make_store_shots.py` — icon generation and App Store screenshot composition.

## Business shape

English only, iPhone/iPad, iOS 16+. One-time purchase at $3.99; no ads, in-app purchases, subscriptions, accounts or network. App Store availability excludes mainland China while keeping Hong Kong, Macao, Taiwan and the rest of the world. Progress stays on-device.

## Pages

- Landing page: https://lm203688.github.io/pane-room/
- Privacy: https://lm203688.github.io/pane-room/privacy.html
- Support: https://lm203688.github.io/pane-room/support.html
