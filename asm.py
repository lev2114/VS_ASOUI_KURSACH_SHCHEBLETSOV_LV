"""Two passes: assign addresses, then encode operands."""
import re
import sys
from pathlib import Path

OPS = "HALT LDI LD LDX MULX ST ADD INCX CMPX CMP BLT JMP".split()

def assemble(source):
    labels, code = {}, []
    for n, line in enumerate(source.splitlines(), 1):
        line = line.split(';')[0].strip()
        if ':' in line:
            name, line = line.split(':', 1)
            if not re.fullmatch(r'[A-Za-z_]\w*', name) or name in labels:
                raise ValueError(f'{n}: invalid or duplicate label')
            labels[name] = len(code)
        if not line.strip():
            continue
        op, *args = line.split()
        op = op.upper()
        if op not in OPS + ['LED'] or len(args) != int(op not in ('HALT','INCX')):
            raise ValueError(f'{n}: bad instruction')
        if op == 'LED':  # two ROM words
            code.extend([(n,'LDI',args[0]), (n,'ST','255')])
        else:
            code.append((n,op,args[0] if args else '0'))
    if not 1 <= len(code) <= 256:
        raise ValueError('invalid ROM size')
    words = []
    for n,op,arg in code:
        try:
            v = labels[arg] if arg in labels else int(arg,0)
        except ValueError:
            raise ValueError(f'{n}: unknown operand {arg}') from None
        if not 0 <= v <= 255:
            raise ValueError(f'{n}: operand out of range')
        words.append(f'{OPS.index(op):08b}{v:08b}')
    return '\n'.join(words)+'\n'

if __name__ == '__main__':
    src = Path(sys.argv[1])
    src.with_suffix('.bin').write_text(
        assemble(src.read_text(encoding='utf-8-sig')), encoding='ascii')
