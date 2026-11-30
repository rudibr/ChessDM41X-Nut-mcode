# ChessDM41X-Nut-mcode

A chess program for the SwissMicros **DM41X** (and other HP-41CX-compatible systems). The search engine is written in **Nut CPU machine code (M-code)**. A small FOCAL front end handles input and display. Both are packaged as a single ROM module (`.mod`).

It is about 30–80× faster than the pure RPN version ([ChessDM41X-RPN](https://github.com/rudibr/ChessDM41X-RPN)), which is why it has a fourth level.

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

## Strength

These figures come from 372 computer-vs-computer games against this program and the RPN version. The relative figures were measured; the absolute Elo is a rough estimate (±200 or more) and was not calibrated against a rated opponent.

| Level | Relative Elo (L1 = 0) | Estimated Elo |
|---|---|---|
| 1 | 0 | ~800 |
| 2 | +300 | ~1000 |
| 3 | +660 | ~1200 |
| 4 | +830 | ~1300 |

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
