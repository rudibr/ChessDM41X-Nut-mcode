import mctest, ref, chess, random, sys
mctest.build_rom(); B=mctest.Board41()
q=lambda s: 10+ref.rel(s)
r=random.Random(int(sys.argv[2])); bad=0; n=0; tested=0
while tested < int(sys.argv[1]):
    b=chess.Board()
    for i in range(r.randint(4,60)):
        if b.is_game_over(): break
        b.push(r.choice(list(b.legal_moves)))
    if b.is_game_over(): continue
    ill=[m for m in b.pseudo_legal_moves if m not in b.legal_moves and not m.promotion]
    if not ill: continue
    tested+=1
    pos=ref.Pos(b)
    for m in ill[:4]:
        B.setpos(pos); B.call(11); B.wreg(0,('0' if b.turn else '9')+'0'*13); B.wreg(1,'%014X'%(pos.ep or 0))
        B.call(0,q(m.from_square),q(m.to_square)); n+=1
        if B.outnum(8)!=0: bad+=1; print('ACCEPTED ILLEGAL', b.fen(), m.uci())
print('positions',tested,'illegal moves tested',n,'bad',bad)
