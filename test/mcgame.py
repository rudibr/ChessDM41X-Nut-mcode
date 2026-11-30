import os
import sys; sys.path.insert(0,os.path.join(os.path.dirname(os.path.abspath(__file__)),'..','tools')); sys.path.insert(0,os.path.join(os.path.dirname(os.path.abspath(__file__)),'..','tools')); sys.path.insert(0,os.path.join(os.path.dirname(os.path.abspath(__file__)),'..','test'))
import emu, chess, random
def code(m):
    f=lambda s:(chess.square_file(s)+1)*10+chess.square_rank(s)+1
    return f(m.from_square)*100+f(m.to_square)
def decode(c):
    c=int(c); a,b=divmod(c,100)
    return chess.square(a//10-1,a%10-1), chess.square(b//10-1,b%10-1)
IPS=316000
def play(side, level, seed, maxply=80, illegal=True, log=False):
    rnd=random.Random(seed); board=chess.Board(); comp=chess.BLACK if side==1 else chess.WHITE
    e=emu.Emu({8:'chess_mc.rom'})
    e.xeq('CHESS'); e.idle(); e.num(side); e.key('R/S'); e.idle(); e.num(level); e.key('R/S')
    times=[]; ev={}
    while True:
        c0=e.cyc(); e.idle(10**9); d=e.disp().strip(); dt=(e.cyc()-c0)/IPS
        if log: print(repr(d), '%.1fs'%dt)
        if d.startswith('ME '):
            times.append(dt)
            fr,to=decode(d[3:7]); mv=chess.Move(fr,to)
            if board.piece_type_at(fr)==chess.PAWN and chess.square_rank(to) in (0,7): mv=chess.Move(fr,to,chess.QUEEN)
            assert board.turn==comp and mv in board.legal_moves, ('ILLEGAL COMP', d, board.fen())
            for k,f in (('castle',board.is_castling),('ep',board.is_en_passant)):
                if f(mv): ev['C'+k]=ev.get('C'+k,0)+1
            if mv.promotion: ev['Cpromo']=ev.get('Cpromo',0)+1
            board.push(mv)
            assert ('+' in d[7:])==board.is_check(), ('chk', d, board.fen())
            if 'MATE' in d: assert board.is_checkmate(); return board,'usermated',times,ev
            if 'DRAW' in d: assert board.is_stalemate(); return board,'stalemate',times,ev
        elif d in ('YOU WIN','STALEMATE'):
            assert board.is_checkmate() if d=='YOU WIN' else board.is_stalemate(), (d, board.fen())
            return board,d,times,ev
        elif d not in ('YOUR MOVE','ILLEGAL'):
            raise Exception('display %r fen %s'%(d, board.fen()))
        assert not (board.is_checkmate() or board.is_stalemate()), ('missed end', board.fen())
        if board.ply()>=maxply: return board,'max',times,ev
        legal=list(board.legal_moves)
        if illegal and rnd.random()<0.15:
            ill=[m for m in board.pseudo_legal_moves if m not in legal]
            m = rnd.choice(ill) if ill else chess.Move(rnd.randrange(64), rnd.randrange(64))
            if chess.Move(m.from_square,m.to_square,chess.QUEEN) not in legal and chess.Move(m.from_square,m.to_square) not in legal:
                e.num(code(m)); e.key('R/S'); e.idle(10**9)
                assert e.disp().strip()=='ILLEGAL', ('should be illegal', m, board.fen(), e.disp())
                ev['illegal_ok']=ev.get('illegal_ok',0)+1
        sp=[m for m in legal if board.is_castling(m) or board.is_en_passant(m) or m.promotion]
        mv=rnd.choice(sp) if sp and rnd.random()<0.7 else rnd.choice(legal)
        if mv.promotion: mv=chess.Move(mv.from_square,mv.to_square,chess.QUEEN)
        for k,f in (('castle',board.is_castling),('ep',board.is_en_passant)):
            if f(mv): ev['U'+k]=ev.get('U'+k,0)+1
        board.push(mv); e.num(code(mv)); e.key('R/S')
if __name__=='__main__':
    side,level,seed,maxply=map(int,sys.argv[1:5])
    b,r,ts,ev=play(side,level,seed,maxply)
    print('result',r,'plies',b.ply(),'est DM41X s/move avg %.2f max %.2f'%(sum(ts)/max(1,len(ts)),max(ts or [0])),ev)
