# Nut instruction tables (from nonpareil nasm grammar)
DM = [0o16,0o14,0o10,0o00,0o01,0o02,0o05,0o12,0o04,0o11,0o03,0o06,0o15,0o13]  # digit_map
INV_DM = {v:i for i,v in enumerate(DM)}
FIELDS = ['P','X','WPT','W','PQ','XS','M','S']
AOPS = ['A=0','B=0','C=0','AB EX','B=A','AC EX','C=B','BC EX','A=C','A=A+B','A=A+C','A=A+1','A=A-B','A=A-1','A=A-C',
        'C=C+C','C=A+C','C=C+1','C=A-C','C=C-1','C=-C','C=-C-1','?B#0','?C#0','?A<C','?A<B','?A#0','?A#C','A SR','B SR','C SR','A SL']
MISC = {'C=G':0o230,'G=C':0o130,'C EX G':0o330,'C=M':0o630,'M=C':0o530,'C EX M':0o730,'C=N':0o260,'N=C':0o160,
        'C EX N':0o360,'C=STK':0o660,'STK=C':0o560,'POP STK':0o040,'CLR ABC':0o640,'CLR ST':0o1704,'C EX ST':0o1730,
        'C=ST':0o1630,'ST=C':0o1530,'SEL P':0o240,'SEL Q':0o340,'INC PT':0o1734,'DEC PT':0o1724,'?P=Q':0o440,
        'DADD=C':0o1160,'PFAD=C':0o1760,'DATA=C':0o1360,'C=DATA':0o070,'SET HEX':0o1140,'SET DEC':0o1240,
        'C=C|A':0o1560,'C=C&A':0o1660,'CXISA':0o1460,'NOP':0,'RTN':0o1740,'?C RTN':0o1540,'?NC RTN':0o1640,
        'GOTOC':0x1E0}
INV_MISC = {v:k for k,v in MISC.items()}
def dis(words, i, base=0):
    w = words[i]
    if w & 3 == 2:
        return 1, '%s %s' % (AOPS[w >> 5], FIELDS[(w >> 2) & 7])
    if w & 3 == 3:
        rel = (w >> 3) & 0x7f
        if rel & 0x40: rel -= 128
        return 1, '%s GOTO %04X' % ('?C' if w & 4 else '?NC', base + i + rel)
    if w & 3 == 1:
        w2 = words[i + 1]
        addr = ((w2 >> 2) << 8) | (w >> 2)
        kind = 'GOLONG' if w2 & 2 else 'GOSUB'
        return 2, '%s %s %04X' % ('?C' if w2 & 1 else '?NC', kind, addr)
    if w in INV_MISC: return 1, INV_MISC[w]
    if w == 0o460: return 2, 'LDI %03X' % words[i + 1]
    lo = w & 0o77; hi = w >> 6
    if lo == 0o20: return 1, 'LC %d' % hi
    if lo == 0o34 and hi in INV_DM: return 1, 'PT=%d' % INV_DM[hi]
    if lo == 0o24 and hi in INV_DM: return 1, '?PT=%d' % INV_DM[hi]
    if lo == 0o04 and hi in INV_DM: return 1, 'S%d=0' % INV_DM[hi]
    if lo == 0o10 and hi in INV_DM: return 1, 'S%d=1' % INV_DM[hi]
    if lo == 0o14 and hi in INV_DM: return 1, '?S%d=1' % INV_DM[hi]
    if lo == 0o74 and hi in INV_DM: return 1, 'RCR %d' % INV_DM[hi]
    if lo == 0o50: return 1, 'REG=C %d' % hi
    if lo == 0o70: return 1, 'C=REG %d' % hi
    return 1, '??? %03X' % w
