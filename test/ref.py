"""Python reference model of the M-code chess engine (same order / eval)."""
import chess

EMPTY = None
OFF = 'off'
KNIGHT = [8, 12, 19, 21, -8, -12, -19, -21]
KDIRS = [1, -1, 10, -10, 9, 11, -9, -11]
KVAL = [0, 79, 265, 289, 500, 900, 0]
WVAL = [0, 3, 5, 3, 0, 0, 0]
MATE = 20000
INF = 32767


def rel(sq):   # python-chess square -> rel (10*row+col)
    return 10 * (chess.square_rank(sq) + 2) + chess.square_file(sq) + 1


def sq_of(r):
    return chess.square(r % 10 - 1, r // 10 - 2)


def cval(r):
    R = r // 10 - 1; f = r % 10
    return 7 - abs(2 * f - 9) - abs(2 * R - 9)


class Pos:
    def __init__(self, board=None):
        self.b = [OFF] * 120
        for r in range(21, 99):
            if 1 <= r % 10 <= 8:
                self.b[r] = EMPTY
        self.white = True
        self.ep = 0
        if board is not None:
            self.load(board)

    def load(self, board):
        for sq, pc in board.piece_map().items():
            r = rel(sq)
            unm = False
            if pc.piece_type == 6 and sq == (4 if pc.color else 60):
                unm = board.has_castling_rights(pc.color)
            if pc.piece_type == 4:
                if pc.color:
                    unm = (sq == 0 and board.has_queenside_castling_rights(True)) or (sq == 7 and board.has_kingside_castling_rights(True))
                else:
                    unm = (sq == 56 and board.has_queenside_castling_rights(False)) or (sq == 63 and board.has_kingside_castling_rights(False))
            self.b[r] = (pc.color, pc.piece_type, unm)
        self.white = board.turn
        self.ep = rel(board.ep_square) if board.ep_square is not None else 0
        self.kings = {c: rel(board.king(c)) for c in (True, False)}
        self.score = 0
        for r in range(120):
            p = self.b[r]
            if p not in (EMPTY, OFF):
                self.score += self.sval(p, r)

    def sval(self, p, r):
        col, t, _ = p
        v = KVAL[t] + WVAL[t] * (cval(r) + 7)
        if t == 1:
            R = r // 10 - 1
            v += 6 * ((R - 2) if col else (7 - R))
        return v if col else -v

    def attacked(self, s, by):
        b = self.b
        pd = (-9, -11) if by else (9, 11)
        for d in pd:
            p = b[s + d]
            if p not in (EMPTY, OFF) and p[0] == by and p[1] == 1:
                return True
        for d in KNIGHT:
            t = s + d
            if 0 <= t < 120:
                p = b[t]
                if p not in (EMPTY, OFF) and p[0] == by and p[1] == 2:
                    return True
        for i, d in enumerate(KDIRS):
            t = s + d; first = True
            while True:
                p = b[t]
                if p is EMPTY:
                    t += d; first = False; continue
                if p is OFF or p[0] != by:
                    break
                ty = p[1]
                if ty == 5 or (ty == 6 and first) or (ty == 4 and i < 4) or (ty == 3 and i >= 4):
                    return True
                break
        return False

    def gen(self, incheck):
        out = []
        b = self.b; me = self.white
        for cap_pass in (True, False):
            for q in range(21, 99):
                p = b[q]
                if p in (EMPTY, OFF) or p[0] != me:
                    continue
                t = p[1]
                if t == 1:
                    fwd = 10 if me else -10
                    if cap_pass:
                        for d in (fwd - 1, fwd + 1):
                            x = b[q + d]
                            if (x not in (EMPTY, OFF) and x[0] != me) or (q + d == self.ep and self.ep):
                                out.append((q, q + d))
                    else:
                        if b[q + fwd] is EMPTY:
                            out.append((q, q + fwd))
                            row = q // 10
                            if row == (3 if me else 8) and b[q + 2 * fwd] is EMPTY:
                                out.append((q, q + 2 * fwd))
                    continue
                if t == 2:
                    dirs, slide = KNIGHT, False
                elif t == 3:
                    dirs, slide = KDIRS[4:], True
                elif t == 4:
                    dirs, slide = KDIRS[:4], True
                elif t == 5:
                    dirs, slide = KDIRS, True
                else:
                    dirs, slide = KDIRS, False
                for d in dirs:
                    s = q + d
                    while True:
                        x = b[s] if 0 <= s < 120 else OFF
                        if x is EMPTY:
                            if not cap_pass:
                                out.append((q, s))
                            if slide:
                                s += d; continue
                            break
                        if x is not OFF and x[0] != me and cap_pass:
                            out.append((q, s))
                        break
                if t == 6 and not cap_pass and p[2] and not incheck:
                    for d in (1, -1):
                        s = q + d
                        while b[s] is EMPTY:
                            s += d
                        x = b[s]
                        if x not in (EMPTY, OFF) and x[0] == me and x[1] == 4 and x[2]:
                            if not self.attacked(q + d, not me):
                                out.append((q, q + 2 * d))
        return out

    def make(self, m):
        f, to = m
        b = self.b
        undo = (f, to, b[f], b[to], self.ep, dict(self.kings), self.score, self.white)
        p = b[f]; cap = b[to]; me = p[0]
        np = (me, p[1], False)
        self.score -= self.sval(p, f)
        if cap is not EMPTY:
            self.score -= self.sval(cap, to)
        newep = 0
        if p[1] == 1:
            fwd = 10 if me else -10
            if to == self.ep and self.ep:
                cs = to - fwd
                self.score -= self.sval(b[cs], cs)
                b[cs] = EMPTY
            if abs(to - f) == 20:
                newep = f + fwd
            if to // 10 in (2, 9):
                np = (me, 5, False)
        if p[1] == 6:
            self.kings[me] = to
            if abs(to - f) == 2:
                rf, rt = (f + 3, f + 1) if to > f else (f - 4, f - 1)
                b[rt] = (me, 4, False); b[rf] = EMPTY
        b[to] = np; b[f] = EMPTY
        self.score += self.sval(np, to)
        self.ep = newep
        self.white = not self.white
        return undo

    def unmake(self, u):
        f, to, pf, pt, ep, kings, score, white = u
        b = self.b
        b[f] = pf; b[to] = pt
        if pf[1] == 1 and to == ep and ep:
            fwd = 10 if pf[0] else -10
            b[to - fwd] = (not pf[0], 1, False)
        if pf[1] == 6 and abs(to - f) == 2:
            rf, rt = (f + 3, f + 1) if to > f else (f - 4, f - 1)
            b[rf] = (pf[0], 4, True); b[rt] = EMPTY
        self.ep = ep; self.kings = kings; self.score = score; self.white = white

    def search(self, depth, target=None):
        """returns (best_move, best_score, legal_count, incheck, nodes)"""
        self.nodes = 0
        res = {}
        v = self.node(0, depth, -INF, INF, res, target)
        return res.get('best'), v, res['legal0'], res['inchk0'], self.nodes

    def node(self, p, D, alpha, beta, res, target=None):
        self.nodes += 1
        me = self.white
        inchk = self.attacked(self.kings[me], not me)
        best = -INF - 1
        legal = 0
        for m in self.gen(inchk):
            if p == 0 and target is not None and m != target:
                continue
            u = self.make(m)
            if self.attacked(self.kings[me], not me):
                self.unmake(u); continue
            legal += 1
            if p + 1 == D:
                s = self.score if me else -self.score
            else:
                s = -self.node(p + 1, D, -beta, -alpha, res)
            self.unmake(u)
            if s > best:
                best = s
                if p == 0:
                    res['best'] = m
                if s > alpha:
                    alpha = s
                    if alpha >= beta:
                        break
        if p == 0:
            res['legal0'] = legal; res['inchk0'] = inchk
        if legal == 0:
            return -(MATE - p) if inchk else 0
        return best


if __name__ == '__main__':
    import random
    rnd = random.Random(1)
    # perft-1 check of legal move generation against python-chess
    bad = 0
    for g in range(300):
        b = chess.Board()
        for i in range(rnd.randint(0, 80)):
            if b.is_game_over(): break
            ms = list(b.legal_moves)
            b.push(rnd.choice(ms))
        if b.is_game_over(): continue
        pos = Pos(b)
        inchk = pos.attacked(pos.kings[pos.white], not pos.white)
        assert inchk == b.is_check(), b.fen()
        mine = set()
        for m in pos.gen(inchk):
            u = pos.make(m)
            if not pos.attacked(pos.kings[not pos.white], pos.white):
                mine.add((sq_of(m[0]), sq_of(m[1])))
            pos.unmake(u)
        ref = set((m.from_square, m.to_square) for m in b.legal_moves)
        if mine != ref:
            bad += 1; print('MISMATCH', b.fen(), mine ^ ref)
    print('gen mismatches', bad)
    b = chess.Board('r1bqkbnr/pppp1ppp/2n5/4p3/4P3/5N2/PPPP1PPP/RNBQKB1R w KQkq - 2 3')
    for d in (1, 2, 3):
        pos = Pos(b); bm, v, lg, ic, n = pos.search(d)
        print(d, chess.Move(sq_of(bm[0]), sq_of(bm[1])), v, lg, n)
