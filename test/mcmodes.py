import mctest, ref, chess, random, sys
def special_positions(n, seed):
    r = random.Random(seed); out = []
    while len(out) < n:
        b = chess.Board()
        for i in range(r.randint(2, 70)):
            if b.is_game_over(): break
            ms = list(b.legal_moves)
            sp = [m for m in ms if b.is_castling(m) or b.is_en_passant(m) or m.promotion or (b.piece_type_at(m.from_square)==1 and abs(m.to_square-m.from_square)==16)]
            b.push(r.choice(sp) if sp and r.random() < 0.5 else r.choice(ms))
        if not b.is_game_over(): out.append(b)
    return out
def q(sq): return 10 + ref.rel(sq)
def board_hex(B):
    return [B.rreg(10 + r) for r in range(120)]
mctest.build_rom()
B = mctest.Board41()
r = random.Random(5); bad = 0; nspec = 0; nval = 0
for b in special_positions(int(sys.argv[1]), int(sys.argv[2])):
    pos = ref.Pos(b)
    legal = list(b.legal_moves)
    # --- validate: some legal, some illegal pseudo moves
    cands = [m for m in legal]
    for _ in range(6):
        cands.append(chess.Move(r.randrange(64), r.randrange(64)))
    for m in r.sample(cands, min(6, len(cands))):
        B.setpos(pos); B.call(11)
        B.wreg(0, ('0' if b.turn else '9') + '0'*13); B.wreg(1, '%014X' % (pos.ep or 0))
        B.call(0, q(m.from_square), q(m.to_square))
        got = B.outnum(8)
        exp = 1 if any(x.from_square == m.from_square and x.to_square == m.to_square for x in legal) else 0
        nval += 1
        if got != exp:
            bad += 1; print('VALIDATE FAIL', b.fen(), m, got, exp)
    # --- make: pick special if available
    sp = [m for m in legal if b.is_castling(m) or b.is_en_passant(m) or m.promotion or abs(m.to_square - m.from_square) == 16]
    m = r.choice(sp) if sp else r.choice(legal)
    if m.promotion and m.promotion != chess.QUEEN: m = chess.Move(m.from_square, m.to_square, chess.QUEEN)
    nspec += bool(sp)
    B.setpos(pos); B.call(11)
    B.wreg(0, ('0' if b.turn else '9') + '0'*13); B.wreg(1, '%014X' % (pos.ep or 0))
    sc = int(B.rreg(2), 16)
    B.call(10, q(m.from_square), q(m.to_square))
    p2 = ref.Pos(b); p2.score = sc - 0x8000
    p2.make((ref.rel(m.from_square), ref.rel(m.to_square)))
    exp = [mctest.piecehex(p2.b[i]) if i != 99 else '08' + '0'*12 for i in range(120)]
    got = board_hex(B)
    side = B.rreg(0)[0]; ep = int(B.rreg(1), 16); score = int(B.rreg(2), 16)
    ok = got == exp and side == ('0' if p2.white else '9') and ep == p2.ep and score == (0x8000 + p2.score) & 0xFFFF
    if not ok:
        bad += 1
        diff = [(i, got[i], exp[i]) for i in range(120) if got[i] != exp[i]]
        print('MAKE FAIL', b.fen(), m, diff[:4], side, ep, p2.ep, hex(score), hex((0x8000 + p2.score) & 0xFFFF))
print('bad', bad, 'validations', nval, 'special makes', nspec)
