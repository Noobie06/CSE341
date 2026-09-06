# Battleship 8086

A complete, playable Battleship / naval-strategy game written entirely in 8086 assembly for **emu8086 / DOS**. Choose a difficulty, pick a battlefield size from 5×5 to 15×15, place your fleet with the mouse, and sink the computer's hidden ships before it sinks yours.

```
START
  |
  v
Difficulty Menu (Easy / Medium / Hard)
  |
  v
Grid Size 5-15
  |
  v
Dynamic Fleet Setup
  |
  v
Player Mouse Placement
  |
  v
Computer Automatic Placement
  |
  v
Combat Loop
  |
  +--> Player click -> ResolvePlayerShot -> win check
  |
  +--> ComputerChooseShot(difficulty)
  |        +-- Easy:   Random search
  |        +-- Medium: Direction-locked target, else random hunt
  |        `-- Hard:   Direction-locked target, else parity/checkerboard hunt
  |
  +--> ResolveComputerShot -> loss check
  |
  `--> Repeat until victory or defeat
```

## Features

- **Centered difficulty menu** — clickable EASY / MEDIUM / HARD boxes (keyboard fallback: press 1, 2 or 3).
- **Dynamic battlefield** — any size from 5×5 to 15×15; fleet size and ship lengths are loaded from a lookup table for that size.
- **Two-click mouse ship placement** — click a start cell, then click again to set direction; full boundary and overlap validation.
- **Automatic computer fleet placement** using the same validation rules as the player.
- **A–O row labels, 1–N column labels** on both battlefields.
- **Clickable enemy battlefield** with live hit/miss/sunk feedback.
- **Separate player/computer occupancy and attack maps**, with per-ship length, position, orientation, hit count and destroyed flag.
- **Three AI difficulties**, all with the same "remembers ship direction after two aligned hits" targeting:
  - **Easy** — random search, no memory of previous hits.
  - **Medium** — random hunt, locks orientation and finishes the line once a ship is hit twice.
  - **Hard** — checkerboard/parity hunt (statistically fewer wasted shots), same direction-lock targeting.
- **Persistent 80×25 display** — combat updates a single changed cell directly in video memory instead of clearing/redrawing the whole screen.
- Duplicate-shot prevention, win/loss detection, and a fixed statistics area (hits, misses, ships sunk, last move e.g. `HIT (C7)`).

## Requirements

- [emu8086](http://www.emu8086.com/) (or any DOS-based 8086 assembler/emulator that supports `INT 33h` mouse services and direct `B800h` text-mode video writes).

## Running it

1. Open the `.asm` file in emu8086.
2. Compile and run.
3. Pick a difficulty, choose a grid size (5–15), then place your fleet:
   - **First click** — the ship's anchor cell.
   - **Second click** — anywhere in the same row (for horizontal) or same column (for vertical); the direction is inferred from which side you clicked.
4. Once both fleets are placed, click the **ENEMY BATTLEFIELD** to fire. The computer fires back automatically after every shot.
5. First to sink the entire enemy fleet wins.

> If no mouse driver is detected, the game automatically falls back to keyboard-entered row/column coordinates.

## Architecture notes

- **Flat board arrays.** The 8086 has no native 2-D indexing, so each `(row, col)` cell is stored at `row * gridSize + col` in a 225-byte flat array (sized for the 15×15 worst case). Player and computer each get their own occupancy grid (`pShipGrid`/`cShipGrid`) and attack grid (`pAtkGrid`/`cAtkGrid`).
- **Shared placement/validation.** One `ValidatePlacement` and one `PlaceShip` routine serve *both* fleets — the caller points a set of shared array pointers at either the player's or computer's ship arrays before calling in, so there's no duplicated collision-detection logic.
- **Pointer-stepping.** Ship placement/validation computes the starting flat index once, then steps by `+1` (horizontal) or `+gridSize` (vertical) per cell, instead of recomputing `row*gridSize+col` for every cell.
- **Direct video-memory writes.** Combat redraws only the single cell that changed (`UpdateWideCell` → `PutVideoChar`, writing straight to segment `B800h`) instead of reprinting the whole board through DOS interrupts every turn.
- **Bounded AI search.** The hunt algorithms cap their random-guess attempts before falling back to a deterministic scan, so the AI can never spin indefinitely on an already-attacked cell.
- **16-bit Galois LFSR** for pseudo-random numbers (ship orientation, computer placement, hunt-mode target selection) — fast and simple enough for an 8086 emulator, no hardware RNG required.

## Project structure

| File | Purpose |
|---|---|
| `*.asm` | The full game source (single file). |
| `Battleship_8086_Final_Documentation.docx` | Full technical write-up: data structures, procedure reference, AI algorithm details, test plan. |

## Work division

| Owner | Features | Responsibility |
|---|---|---|
| Person 1 | 1–3 | Battlefield, dynamic fleet, ship placement and collision detection |
| Person 2 | 4–6 | Ship damage/destruction, combat resolution, all AI difficulty algorithms |
| Person 3 | 7–9 | Attack history, duplicate-shot prevention, game state, victory/defeat, statistics and screen integration |

## Fleet table

| Grid | Ships | Lengths |
|---|---|---|
| 5×5 | 2 | 3, 2 |
| 6×6 | 3 | 3, 2, 2 |
| 7×7 | 3 | 4, 3, 2 |
| 8×8 | 4 | 4, 3, 2, 2 |
| 9×9 | 4 | 5, 3, 2, 2 |
| 10×10 | 5 | 5, 4, 3, 3, 2 |
| 11×11 | 5 | 5, 4, 3, 3, 2 |
| 12×12 | 5 | 5, 4, 3, 3, 2 |
| 13×13 | 6 | 5, 4, 3, 3, 2, 2 |
| 14×14 | 6 | 5, 4, 4, 3, 2, 2 |
| 15×15 | 6 | 5, 4, 4, 3, 3, 2 |

## Known gaps vs. the original proposal

| Item | Status |
|---|---|
| Hard AI "Flood Fill" | Implemented as direction-lock line extension rather than a literal queue/stack flood fill |
| Rematch / restart | Not implemented — no return-to-menu after game over |
| Full match statistics | Partial — hits/misses/sunk/last-move shown; accuracy %, total attacks, ships-remaining and a final score formula are not |
| Default grid size | Player must type a size 5–15; there's no blank-input shortcut for a 10×10 default |
| Chronological attack history | Implemented as a state map (untouched/miss/hit per cell), not an ordered log of moves |

## License

Add your license of choice here.
