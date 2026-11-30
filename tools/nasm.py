"""Tiny Nut (HP-41) assembler. Syntax per line:  [label:] instr [; comment]"""
import re
from nutops import DM, FIELDS, AOPS, MISC
OSLBL = {'GOL0':0x23D0,'GOSUB0':0x23D2,'GOL1':0x23D9,'GOSUB1':0x23DB,'GOL2':0x23E2,'GOSUB2':0x23E4,'GOL3':0x23EB,'GOSUB3':0x23ED}
CARRY_OPS = set(range(9, 28))
class Asm:
    def __init__(self, org):
        self.org = org
    def parse(self, text):
        items = []
        for ln, raw in enumerate(text.split('\n'), 1):
            line = raw.split(';')[0].strip()
            if not line: continue
            m = re.match(r'^([A-Za-z_][\w]*):\s*(.*)$', line)
            if m:
                items.append(('label', m.group(1), ln)); line = m.group(2).strip()
                if not line: continue
            items.append(('ins', line, ln))
        return items
    def size(self, ins):
        u = ins.upper()
        if u.startswith('LDI ') or ' GOSUB ' in ' '+u or ' GOLONG ' in ' '+u: return 2
        if re.match(r'^(PGOSUB|PGOTO) ', u): return 3
        if re.match(r'^(\?NC |\?C )(PGOSUB|PGOTO) ', u): return 4
        if u.startswith('DW '): return len(u[3:].split(','))
        return 1
    def assemble(self, text, page):
        items = self.parse(text)
        # pass 1: sizes (insert NOP before unconditional jumps after carry-setting ops)
        self.labels = {}; pc = self.org; prev_carry = False; out_items = []
        for kind, val, ln in items:
            if kind == 'label':
                self.labels[val] = pc; out_items.append((kind, val, ln)); continue
            u = val.upper()
            uncond = re.match(r'^(GOTO|GOLONG|GOSUB|PGOSUB|PGOTO) ', u)
            if uncond and prev_carry:
                out_items.append(('ins', 'NOP', ln)); pc += 1
            out_items.append((kind, val, ln)); pc += self.size(val)
            prev_carry = self.sets_carry(u)
        self.items = out_items; self.end = pc
        words = []; pc = self.org; errs = []
        for kind, val, ln in out_items:
            if kind == 'label': continue
            try:
                w = self.enc(val.upper(), pc, page)
            except Exception as ex:
                errs.append('line %d: %s: %s' % (ln, val, ex)); w = [0] * self.size(val)
            words += w; pc += len(w)
        if errs: raise Exception('\n'.join(errs))
        return words
    def sets_carry(self, u):
        if re.search(r'GOTO|GOSUB|GOLONG|RTN', u): return False
        for i, op in enumerate(AOPS):
            if u == op or u.startswith(op + ' '):
                return i in CARRY_OPS
        return u.startswith('?')
    def val(self, s):
        s = s.strip()
        env = {k.upper(): v for k, v in self.labels.items()}
        env.update({k.upper(): v for k, v in getattr(self, 'consts', {}).items()})
        try:
            return int(eval(s.upper().replace('0X', '0x'), {}, env))
        except NameError:
            if getattr(self, 'pass1', False): return 0
            raise
    def enc(self, u, pc, page):
        if u.startswith('DW '): return [self.val(x) & 0x3FF for x in u[3:].split(',')]
        m = re.match(r'^(\?C |\?NC )?GOTO (\S+)$', u)
        if m:
            cond = 1 if m.group(1) == '?C ' else 0
            rel = self.val(m.group(2)) - pc
            if not -64 <= rel <= 63: raise Exception('short goto out of range %d' % rel)
            return [((rel & 0x7f) << 3) + (cond << 2) + 3]
        m = re.match(r'^(\?C |\?NC )?(GOSUB|GOLONG) (\S+)$', u)
        if m:
            cond = 1 if m.group(1) == '?C ' else 0
            t = m.group(3)
            a = OSLBL[t] if t in OSLBL else int(t, 0)
            return [((a & 0xff) << 2) + 1, ((a >> 8) << 2) + cond + (2 if m.group(2) == 'GOLONG' else 0)]
        m = re.match(r'^(\?C |\?NC )?(PGOSUB|PGOTO) (\S+)$', u)
        if m:   # port independent call/jump inside own page via OS GOSUBn/GOLn
            t = self.val(m.group(3)) & 0xFFF
            q = t >> 10
            os = OSLBL[('GOSUB%d' if m.group(2) == 'PGOSUB' else 'GOL%d') % q]
            body = [((os & 0xff) << 2) + 1, ((os >> 8) << 2), t & 0x3FF]
            if m.group(1):
                inv = 0 if m.group(1) == '?C ' else 1     # skip body if condition false
                return [((4 & 0x7f) << 3) + (inv << 2) + 3] + body
            return body
        if u in MISC: return [MISC[u]]
        if u.startswith('LDI '): return [0o460, self.val(u[4:]) & 0x3FF]
        m = re.match(r'^LC (\S+)$', u)
        if m: return [0o20 + (self.val(m.group(1)) << 6)]
        m = re.match(r'^(\?)?PT=(\d+)$', u)
        if m: return [(0o24 if m.group(1) else 0o34) + (DM[int(m.group(2))] << 6)]
        m = re.match(r'^S(\d+)=([01])$', u)
        if m: return [(0o10 if m.group(2) == '1' else 0o04) + (DM[int(m.group(1))] << 6)]
        m = re.match(r'^\?S(\d+)=1$', u)
        if m: return [0o14 + (DM[int(m.group(1))] << 6)]
        m = re.match(r'^RCR (\d+)$', u)
        if m: return [0o74 + (DM[int(m.group(1))] << 6)]
        m = re.match(r'^REG=C (\d+)$', u)
        if m: return [0o50 + (int(m.group(1)) << 6)]
        m = re.match(r'^C=REG (\d+)$', u)
        if m: return [0o70 + (int(m.group(1)) << 6)]
        for i, op in enumerate(AOPS):
            if u.startswith(op + ' '):
                f = u[len(op) + 1:].strip()
                return [(i << 5) | (FIELDS.index(f) << 2) | 2]
        raise Exception('unknown instruction')
