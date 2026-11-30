import mctest, ref, chess, random, sys
def rnd_positions(n, seed):
    r = random.Random(seed); out = []
    while len(out) < n:
        b = chess.Board()
        for i in range(r.randint(0, 60)):
            if b.is_game_over(): break
            b.push(r.choice(list(b.legal_moves)))
        if not b.is_game_over(): out.append(b)
    return out
def q_of_rel(rel): return 10 + rel
def run(B, b, depth):
    pos = ref.Pos(b)
    B.setpos(pos)
    B.call(11)
    B.wreg(0, ('0' if b.turn else '9') + '0'*13)
    B.wreg(1, '%014X' % (pos.ep if pos.ep else 0))
    sc0 = B.rreg(2)
    cyc = B.call(depth)
    got = dict(from_=B.outnum(6), to=B.outnum(7), legal=B.outnum(8), chk=B.outnum(9), score=B.rreg(2), disp=B.e.disp())
    bm, v, lg, ic, nodes = ref.Pos(b).search(depth)
    exp = dict(bestv='%04X'%((v+0x8000)&0xFFFF), from_=q_of_rel(bm[0]) if bm else 0, to=q_of_rel(bm[1]) if bm else 0, legal=1 if lg else 0, chk=1 if ic else 0)
    ok = all(got[k] == exp[k] for k in exp if k!='bestv') and int(got['score'], 16) == (0x8000 + pos.score) & 0xFFFF and int(sc0,16) == (0x8000+pos.score)&0xFFFF
    return ok, got, exp, cyc, hex((0x8000+pos.score)&0xFFFF), sc0
if __name__ == '__main__':
    depth = int(sys.argv[1]); n = int(sys.argv[2]); seed = int(sys.argv[3]) if len(sys.argv) > 3 else 1
    mctest.build_rom()
    B = mctest.Board41()
    bad = 0; tc = 0
    for b in rnd_positions(n, seed):
        ok, got, exp, cyc, es, sc0 = run(B, b, depth)
        tc += cyc
        if not ok:
            bad += 1
            print('FAIL', b.fen(), got, exp, 'refscore', es, 'init', sc0)
            if bad > 5: break
    print('depth', depth, 'bad', bad, 'avg instr', tc // n)
