import os
import sys; sys.path.insert(0,os.path.join(os.path.dirname(os.path.abspath(__file__)),'..','tools')); sys.path.insert(0,os.path.join(os.path.dirname(os.path.abspath(__file__)),'..','tools')); sys.path.insert(0,os.path.join(os.path.dirname(os.path.abspath(__file__)),'..','test'))
import hp41, rombuild, mcbuild
def build(rom='chess_mc.rom', mod=None):
    p = hp41.parse(os.path.join(os.path.join(os.path.dirname(os.path.abspath(__file__)),'..','src'),'front.src'))
    ins = rombuild.encode_instrs(p)
    it = mcbuild.mcode_item()
    w, info = rombuild.build_page(13, '-CHESS', [ins], compile_fn=rombuild.compile_rom, mcode=[it], rev='CH2A')
    rombuild.write_rom(w, rom)
    if mod:
        rombuild.write_mod(w, mod, 'Chess (M-code engine)', 'CHESS', version='2.0', author='Claude',
                           comments='XEQ "CHESS". M-code engine XROM 13,01 CHE. Needs SIZE 270.')
    a = rombuild.build_page.asms['CHE'][1]
    last = max(info[0][1])
    return w, a, last
if __name__ == '__main__':
    w, a, last = build(mod='CHESS.MOD')
    print('engine end', hex(a.end), 'focal end', hex(last), 'free', 0xFF0 - last)
