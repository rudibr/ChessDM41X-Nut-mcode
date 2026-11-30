"""HP-41 Nut M-code chess engine (assembly source generator) + ROM tables.

Register / memory conventions
  N  : [2:0] ALIGN (block1 abs), [5:3] BASE (abs of R10 = board rel 0),
       [9:6] TBLM (ROM addr of value tables minus 20), [12:10] ALIGN2 (block2)
  Board: FOCAL R10..R129, rel = q-10 = 10*row+col; abs = BASE+rel
  Piece register = FOCAL float: [13] sign 0/9, [12] type 1..6 (7 off board,
  8 end-of-scan marker at rel 99), [11] = 1 unmoved rook/king.
  Block1 (REG n after selecting ALIGN):
    0 SIDE([13]) 1 EP 2 KW 3 KB 4 SCORE([3:0] biased 8000)
    5 PLY 6 DEPTH 7 BESTMOVE 8 TARGET([5:0], [13]=1 validate)
    9 LISTFREE 10 LPTR 11 AB(alpha[3:0] beta[7:4] best[11:8] legal[12] chk[13])
    12 MOVE(from[5:3] to[2:0]) 13 CAPSAVE 14 FROMSAVE 15 UNDO(ep[2:0] score[6:3] kw[9:7] kb[12:10])
  Block2 (ALIGN2): 3 SLOT 4 ACC 5 WP 6 tmp 7 saveA 8 tmp 9 saveB 10 KNPTR
    11 ORTHPTR 12 DIAGPTR 13 ALLPTR 14 score tmp 15 tmp 0..2 tmp
  Frames: ALIGN2+16+6p (copies of block1 REG10..15); lists from ALIGN2+34.
  FOCAL interface: R00 SIDE R01 EP(rel) R02 SCORE (raw), R05 mode, R06 from,
  R07 to (floats, FOCAL q), R08 out1, R09 out2.
"""

KNIGHT = [8, 12, 19, 21, -8, -12, -19, -21]
ORTH = [1, -1, 10, -10]
DIAG = [9, 11, -9, -11]
ALLD = ORTH + DIAG
KVAL = [0, 79, 265, 289, 500, 900, 0]
WVAL = [0, 3, 5, 3, 0, 0, 0]


def w10(d):
    return d if d >= 0 else 0x400 + d


def tables():
    out = []
    for idx in range(7):
        for r in range(20, 100):
            f = r % 10; row = r // 10
            if not (1 <= f <= 8 and 2 <= row <= 9):
                out.append(0); continue
            R = row - 1
            c7 = 7 - abs(2 * f - 9) - abs(2 * R - 9) + 7
            if idx in (0, 1):
                v = KVAL[1] + WVAL[1] * c7 + 6 * ((R - 2) if idx == 0 else (7 - R))
            elif idx == 6:
                v = 0
            else:
                v = KVAL[idx] + WVAL[idx] * c7
            out.append(v)
    kn = len(out); out += [w10(d) for d in KNIGHT] + [0]
    orth = len(out); out += [w10(d) for d in ORTH] + [0]
    diag = len(out); out += [w10(d) for d in DIAG] + [0]
    alld = len(out); out += [w10(d) for d in ALLD] + [0]
    back = len(out)
    for t in (4, 2, 3, 5, 6, 3, 2, 4):
        out.append((t << 4) | (1 if t in (4, 6) else 0))
    algn = len(out)
    for diff in range(-77, 78):
        a = abs(diff); neg = diff < 0
        if a % 10 == 0: mag, dg = 10, 0
        elif a % 9 == 0: mag, dg = 9, 1
        elif a % 11 == 0: mag, dg = 11, 1
        elif a <= 7: mag, dg = 1, 0
        else: mag, dg = 0, 0
        out.append(0 if mag == 0 else mag | (((dg << 1) | int(neg)) << 8))
    return out, dict(kn=kn, orth=orth, diag=diag, all=alld, algn=algn, back=back)


TBL, TOFF = tables()

