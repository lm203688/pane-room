# Game Design Document — Hidden Ones: The Pane Room

## Concept

A single-player, offline, premium story puzzle for iPhone and iPad. The player is glass restorer Cecily Ward, restoring the shattered Mercy Light of St. Orison's Chapel across one storm night in 1897. Each of the 24 "lights" is a 3×3 sliding-pane puzzle (8-puzzle) holding eight numbered glass panes and one gap. Completing a light restores a chapter-specific rose-window design and advances a six-chapter mystery about the parish's missing £360, her father's false receipt and the account hidden in the twenty-fourth light.

**Tagline:** Nine panes. One window. One storm.

## Core rules

- Board: 3×3, values 1–8 plus one gap (0), row-major.
- Legal move: tap a pane orthogonally adjacent to the gap; swap pane and gap. Other taps are ignored at no cost.
- Goal: `1 2 3 / 4 5 6 / 7 8 gap`.
- Every board is one of the 9!/2 = 181,440 solvable 8-puzzle states. Solvability is checked by inversion parity (even number of inversions ignoring the gap). The state space diameter is 31 moves.
- 24 fixed start states, six chapters of four, par monotone 6→24: `[6,7,8,9, 9,10,11,12, 12,13,14,15, 15,16,17,18, 18,19,20,21, 21,22,23,24]`.
- HINT is free and unlimited: A* with Manhattan distance returns a shortest path from the current state; the next move is cached for the rest of that path, and the board's gold ring highlights the pane to slide. Par equals the true optimal distance from each start, verified by exhaustive BFS offline and A* at runtime.
- No timer, energy, move limit, or penalty for exceeding par. Progress saves locally after every move.
- Every fourth light triggers a binary story choice; choices count "reveal" (open) vs "seal". Four or more reveals out of six gives **REVEAL THE WINDOW**; otherwise **SEAL THE WINDOW**.

## Story and cast

- **Cecily Ward** — glass restorer, Tobias's daughter; returns after nine years to restore the west window.
- **Thomas Pell** — sexton of St. Orison's; kept the fallen panes and Tobias's coat.
- **Maud Alder** — chapter-house archivist; Canon Rooke's niece, keeper of the subscription book.
- **Tobias Ward** — stained-glass master; signed a false receipt to cover the canon's diversion of the Mercy Fund, rang the bell to save the fleet, and vanished after the window fell.

Chapters:
1. **The West Porch** — storm, loose panes, Thomas's key; choice: open the pane room or leave it bolted.
2. **The Glass Loft** — cutting bench, cartoons, first ledger discrepancy; choice: read the receipt or trust the work.
3. **The Chapter House** — subscription book versus sea-wall bills; choice: copy the account or close the book.
4. **The Bell Stair** — the warning bell, the accusing plaque, Tobias's coat; choice: ring the bell or still it.
5. **The Lead Vault** — rising water, tin box, Tobias's letter; choice: carry the letter up or leave it.
6. **The Pane Room** — the last light and the hidden account; choice: reveal the window or seal it.

Endings:
- **REVEAL THE WINDOW** — "The glass tells what the ledger could not." The account is read publicly; Tobias's name is cleared.
- **SEAL THE WINDOW** — "The light is whole. The silence stays." The window is restored and closed; the truth stays in the lead.

## Visual and audio design

- 360×640 logical canvas, stretch `canvas_items`/`expand`, portrait only; tested at 720×1280, 1320×2868 and 2064×2752.
- Each chapter defines a six-colour glass palette; a single global rose-window motif is drawn across the 3×3 design space and clipped by each pane according to its *home* cell. Sliding panes therefore scrambles and restores a real glowing window.
- Enamel number medallions keep tile order unambiguous; empty socket has recessed cross and brass lugs.
- Storm-night backdrop with drifting clouds, rain, village roofs, chapel silhouette and a lit 3×3 west window, tinted per chapter.
- Paper-cut procedural portraits for four characters; procedural chapel interior stage with pointed window, candles and worktable.
- Local WAV ambience and UI sounds from the series toolkit; all offline.
- Comfort settings: Reduce Motion, High Contrast, Large Text, Sound.

## UX flow

Title → How to Play / Characters / Settings → chapter intro → light board ↔ hint/reset → light restored → (every 4th) choice → chapter outro → ending → title. MENU offers resume, restart light, settings, how to play, restart chapter and save/return to title. Automatic local JSON save preserves current board, counters, choices, ending and settings; malformed or unsolvable saved tiles are discarded safely.

## Technical architecture

- Godot 4.8, GL Compatibility renderer, iOS export preset, bundle `com.lixing.hiddenones.paneroom`, min iOS 16.0, team `98KA35Y747`.
- `scripts/pane_state.gd` is pure RefCounted logic; `scripts/main.gd` is the only UI flow; board/backdrop/crest/scene views are self-contained Controls.
- `tests/test_rules.gd`: 1,036 checks, 0 failures. `tests/test_playthrough.gd`: 362 checks, 0 failures.
- CI installs Godot 4.8, runs import, both tests, captures all three resolutions, composes 6 iPhone + 6 iPad store screenshots and uploads artifact `pane-room-shots`.

## App Store release shape

- Name: Hidden Ones: The Pane Room; subtitle: A sliding-glass mystery; category Games; price $3.99 (USA base, 174 territories, mainland China excluded); no ads/IAP/subscriptions; English only; offline; privacy "Data Not Collected"; build via Xcode 27 / iOS 27 SDK cloud workflow.
