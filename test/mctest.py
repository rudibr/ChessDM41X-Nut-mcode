import os
import sys; sys.path.insert(0,os.path.join(os.path.dirname(os.path.abspath(__file__)),'..','tools')); sys.path.insert(0,os.path.join(os.path.dirname(os.path.abspath(__file__)),'..','tools')); sys.path.insert(0,os.path.join(os.path.dirname(os.path.abspath(__file__)),'..','test'))
import emu, rombuild, mcbuild, hp41, chess, ref
def build_rom(path='che.rom', progs=()):
    it = mcbuild.mcode_item()
    w, info = rombuild.build_page(13, '-CH', list(progs), compile_fn=rombuild.compile_rom, mcode=[it])
    rombuild.write_rom(w, path)
    return rombuild.build_page.asms['CHE'][1]
def fnum(x):
    """python number -> 14 nibble hex string of HP float (nonneg int)"""
    if x == 0: return '0'*14
    s = str(x); e = len(s) - 1
    m = (s + '0'*10)[:10]
    return '0' + m + '%03d' % e
def piecehex(p):
    if p is ref.EMPTY: return '0'*14
    if p is ref.OFF: return '07' + '0'*12
    col, t, unm = p
    return ('0' if col else '9') + str(t) + ('1' if unm else '0') + '0'*11
class Board41:
    def __init__(self, size=260):
        self.e = emu.Emu({8: 'che.rom'})
        e = self.e
        e.key('XEQ'); e.key('ALPHA')
        for c in 'SIZE': e.key(emu.ALPHA[c])
        e.key('ALPHA')
        e.idle()
        for c in '%03d' % size:
            e.key(c); e.idle()
        r = e.ram(0xd).split(':')[1].split()
        nib = ''.join(r)            # nibbles 13..0
        self.curtain = int(nib[8:11], 16)   # c[5:3]
    def wreg(self, n, hx):
        self.e.cmd('wram %x %s' % (self.curtain + n, hx))
    def rreg(self, n):
        return ''.join(self.e.ram(self.curtain + n).split(':')[1].split())
    def setpos(self, pos):
        for r in range(120):
            hx = piecehex(pos.b[r])
            if r == 99: hx = '08' + '0'*12
            self.wreg(10 + r, hx)
    def call(self, mode, a=0, b=0):
        self.wreg(5, fnum(mode)); self.wreg(6, fnum(a)); self.wreg(7, fnum(b))
        c0 = self.e.cyc()
        self.e.xeq('CHE'); self.e.idle(10**9)
        return self.e.cyc() - c0
    def outnum(self, n):
        h = self.rreg(n)
        if int(h, 16) == 0: return 0
        e = int(h[11:], 10); return int(h[1:2+e])
if __name__ == '__main__':
    build_rom()
    B = Board41()
    print('curtain', hex(B.curtain))
    pos = ref.Pos(chess.Board())
    B.setpos(pos)
    B.wreg(0, '0'*14)
    cyc = B.call(11)
    print('init cyc', cyc, 'R00', B.rreg(0), 'R01', B.rreg(1), 'R02', B.rreg(2), 'disp', B.e.disp())
    print('ref score', hex(0x8000 + pos.score))
