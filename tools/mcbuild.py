import os, re, sys
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import engine
_n = [0]
def lbl():
    _n[0] += 1; return 'ZZ%d' % _n[0]
def expand(text, consts):
    out = []
    for line in text.split('\n'):
        st = line.split(';')[0].strip()
        m2 = re.match(r'^B=C (\w+)$', st)
        if m2:
            out += ['BC EX %s' % m2.group(1), 'C=B %s' % m2.group(1)]; continue
        if not st.startswith('@'):
            out.append(line); continue
        p = st[1:].split()
        m = p[0]
        if m == 'SEL1': out += ['C=N', 'DADD=C']
        elif m == 'SEL2': out += ['C=N', 'RCR 10', 'DADD=C']
        elif m == 'READA': out += ['AC EX X', 'DADD=C', 'AC EX X', 'C=DATA']
        elif m == 'SELR':
            out += ['C=N', 'RCR 3', 'A=C X', 'C=0 W', 'LDI %d' % (10 - int(p[1])), 'C=A-C X', 'DADD=C']
        elif m == 'SIGNEXT':
            l = lbl(); out += ['PT=2', '?C#0 P', '?NC GOTO ' + l, 'LC 15', l + ':']
        elif m == 'FLIP':
            a, b = lbl(), lbl()
            out += ['?C#0 S', '?C GOTO ' + a, 'PT=13', 'LC 9', 'GOTO ' + b, a + ':', 'C=0 S', b + ':']
        elif m == 'DIRPTR':
            out += ['C=N', 'RCR 3', 'A=0 W', 'A=C M', 'C=0 W', 'LDI %s' % p[1], 'RCR 11', 'C=A+C M',
                    'A=C W', 'C=N', 'RCR 10', 'DADD=C', 'AC EX W', 'REG=C %s' % p[2]]
        elif m == 'WRA':     # write C to board square at abs A[2:0] (A preserved)
            out += ['AC EX X', 'DADD=C', 'AC EX X', 'DATA=C']
        elif m == 'PUSH':
            out += ['C=N', 'DADD=C', 'C=REG %s' % p[1], 'A=C W', 'C=B X', 'DADD=C', 'AC EX W', 'DATA=C',
                    'BC EX X', 'C=C+1 X', 'BC EX X']
        elif m == 'POP':
            out += ['C=B X', 'DADD=C', 'C=DATA', 'M=C', 'C=N', 'DADD=C', 'C=M', 'REG=C %s' % p[1],
                    'BC EX X', 'C=C+1 X', 'BC EX X']
        else:
            raise Exception('macro ' + m)
    return '\n'.join(out)
def mcode_item(name='CHE'):
    words, offs = engine.TBL, engine.TOFF
    consts = {'TBLD': len(words) + len(name), 'KNOFS': offs['kn'], 'ORTHOFS': offs['orth'],
              'DIAGOFS': offs['diag'], 'ALLOFS': offs['all'], 'ALGNOFS': offs['algn'] + 77, 'BACKOFS': offs['back']}
    text = expand(open(os.path.join(os.path.dirname(os.path.abspath(__file__)),'..','src','engine.asm')).read(), consts)
    return (name, text, words, consts)
