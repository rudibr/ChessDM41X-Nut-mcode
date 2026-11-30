# ChessDM41X-Nut-mcode

A chess program for the SwissMicros **DM41X** (and other HP-41CX-compatible systems). The search engine is written in **Nut CPU machine code (M-code)**. A small FOCAL front end handles input and display. Both are packaged as a single ROM module (`.mod`).

It is about 30–80× faster than the pure RPN version ([ChessDM41X-RPN](https://github.com/rudibr/ChessDM41X-RPN)), which is why it has a fourth level.

![Example game](docs/example-game.gif)

*Example game: M-code level 3 (White) vs M-code level 2 (Black): White mates in 11 moves. The panel shows each move as it would be keyed on the DM41X.*

## Install

1. Copy `rom/CHESS.MOD` to the DM41X (USB disk, `MOD` folder).
2. Load it into a free port. It uses XROM 13.
3. Set `SIZE` to at least 270.

## Play

`XEQ "CHESS"`

1. `SIDE 1=W 2=B`: key 1 or 2, then `R/S`.
2. `LEVEL 1-4`: key the level, then `R/S`.
3. `YOUR MOVE`: key your move as four digits, from square then to square, file then rank. For example, `5254` = e2–e4. Then `R/S`.
4. The program shows `THINKING`, then its reply, e.g. `ME 5755`.

Castling is entered as the king's move (`5171`). En passant is supported. Promotion is always to a queen. Illegal moves are rejected. Check, mate and stalemate are detected.

| Level | Avg time per move (DM41X, FAST) | Max seen |
|---|---|---|
| 1 | ~0.3 s | – |
| 2 | ~1.5 s | – |
| 3 | ~9 s | ~44 s |
| 4 | ~95 s | ~265 s |

## Strength and timings

### Matches played

There were 372 games between the two programs, plus 90 against Stockfish (see below). Each pairing played both colours from the same short random openings (4 random plies). The M-code games used `test/ref.py`, which plays exactly the same moves as the ROM. The RPN games ran in the FOCAL simulator (`tools/hp41.py`). On a real DM41X the moves are identical; only the time per move differs.

| Player 1 | Player 2 | Games | Points (P1) | Score | Elo diff |
|---|---|---|---|---|---|
| M-code L1 | Random mover | 60 | 30.5 | 50.8 % | (n/a¹) |
| M-code L2 | M-code L1 | 60 | 51.0 | 85.0 % | +301 |
| RPN L1 | M-code L1 | 60 | 29.0 | 48.3 % | −12 |
| RPN L2 | M-code L2 | 50 | 32.0 | 64.0 % | +100 |
| RPN L2 | RPN L1 | 50 | 44.0 | 88.0 % | +346 |
| M-code L3 | M-code L2 | 40 | 35.5 | 88.8 % | +359 |
| M-code L4 | M-code L3 | 20 | 14.5 | 72.5 % | +168 |
| RPN L3 | M-code L3 | 16 | 9.0 | 56.3 % | +44 |
| RPN L3 | RPN L2 | 16 | 15.5 | 96.9 % | +597² |
| **Total** | | **372** | | | |

¹ Level 1 wins nearly all the material against a random mover but often cannot force mate, so most of those games end as draws by repetition.
² The sample is small, so this difference is overstated.

### Rating ladder

| Level | M-code relative Elo | RPN relative Elo | M-code Elo | RPN Elo | M-code time/move | RPN time/move |
|---|---|---|---|---|---|---|
| 1 | 0 | ≈ −10 | ~320 ± 110 | ~320 ± 110 | 0.3 s | 11 s |
| 2 | +300 | ≈ +370 | ~610 ± 100 | ~680 ± 100 | 1.5 s | 80 s |
| 3 | +660 | ≈ +720 | ~1010 ± 70 | ~1070 ± 75 | 9 s (max ~44 s) | ~12 min |
| 4 | +830 | – | ~1210 ± 70 | – | 95 s (max ~265 s) | – |

- *Relative Elo* is measured from the matches above, with M-code level 1 set to 0.
- *Elo* is a combined fit of all 462 games, anchored to Stockfish at `UCI_Elo` 1320 (see below). ± is one standard error.
- *Times* are averages measured on the DM41X in FAST mode. Real-HP-41 times are about 50× longer.
- At the same level the RPN version plays slightly better. Given equal thinking time, though, the M-code version is far stronger: level 4 thinks about as long as RPN level 2 and is about 500 Elo better.

### Stockfish calibration

Stockfish 16 played with `UCI_LimitStrength` on and `UCI_Elo` set to 1320, its lowest setting, at 0.1 s per move. Each match used 10 random openings, with each opening played once with each colour.

| DM41X program | Games | W / D / L | Score | Performance |
|---|---|---|---|---|
| M-code L4 | 20 | 6 / 3 / 11 | 37.5 % | ~1230 |
| M-code L3 | 20 | 2 / 2 / 16 | 15.0 % | ~1020 |
| RPN L3 | 20 | 0 / 6 / 14 | 15.0 % | ~1020 |
| M-code L2 | 20 | 0 / 1 / 19 | 2.5 % | ~680 (very uncertain) |
| M-code L1 | 10 | 0 / 0 / 10 | 0 % | – |

The final figures in the ladder come from a single maximum-likelihood fit of all 462 games. Some caveats:

- Stockfish's `UCI_Elo` is calibrated against other engines (CCRL-style ratings), not against human FIDE ratings.
- 1320 is the lowest setting, so levels 1–2 are mostly placed by the self-play results and are much less certain.
- Stockfish played at a much faster time per move than it was calibrated at.

In short: level 4 is roughly comparable to a 1200-rated engine, and levels 1–2 are beginner strength.

## Repository layout

| Path | Contents |
|---|---|
| `rom/CHESS.MOD` | Ready-to-use ROM image |
| `rom/CHESS_front_rpn.txt` | Listing of the FOCAL front end |
| `src/engine.asm` | M-code engine `CHE` (XROM 13,01), about 2400 words |
| `src/front.src` | FOCAL front end `CHESS` |
| `tools/nasm.py`, `tools/nutops.py` | Nut assembler and disassembler |
| `tools/mcbuild.py`, `tools/engine.py` | Macro expander and generator for the ROM tables |
| `tools/hp41.py`, `tools/rombuild.py` | FOCAL encoder and ROM / `.mod` builder |
| `tools/buildall.py` | Build script |
| `test/ref.py` | Python reference engine; it produces exactly the same moves as the M-code engine |
| `test/` | Other test scripts. Some of them drive an HP-41 Nut emulator, which is not included |

## Rebuild

```
cd tools
python3 buildall.py      # writes CHESS.MOD and chess_mc.rom
```

The output is byte-identical to `rom/CHESS.MOD`.

## Engine interface

`XROM 13,01` (`CHE`) runs in the mode held in R05:

| R05 | Mode |
|---|---|
| 0 | Validate the move in R06→R07. R08 = legal, R09 = in check |
| 1–9 | Search to that depth. Best move in R06/R07 |
| 10 | Make the move |
| 11 | Initialise |
| 12 | New game |

- The board is held in R10–R129 on a 10×12 mailbox.
- The search is iterative negamax alpha-beta, with captures generated first, a pin shortcut for legality checks, and incremental piece-square evaluation.
- Port-independent calls go through the OS `GOSUBn`/`GOLn` helpers, so the module works in any port.

## Acknowledgements

- [python-chess](https://github.com/niklasf/python-chess) (GPL-3.0) refereed the test games. It checked that every move was legal and detected mate, stalemate and draws. It is a test dependency only and is not part of the ROM.
- [Stockfish](https://stockfishchess.org) 16 (GPL-3.0), at reduced strength, was the rated opponent used to anchor the Elo figures. It was used for testing only and is not part of the ROM.
