from asm import assemble
import os, subprocess
from pathlib import Path
os.chdir(Path(__file__).parent)
os.environ['PATH'] += os.pathsep + r'C:\iverilog\bin'
for bad in ['JMP missing','a: HALT\na: HALT','LDI 256','HALT 1','BAD']:
    try:
        assemble(bad)
    except ValueError:
        continue
    raise RuntimeError(bad)
if assemble(Path('dot.asm').read_text()) != Path('dot.bin').read_text():
    raise RuntimeError('machine code mismatch')
print('ASM 5 negative tests + reference PASS',flush=True)
Path('battery.bin').write_text(assemble(Path('battery.asm').read_text()))
subprocess.run('iverilog -g2012 -Wall -o sim soc_top.v tb.v'.split(),check=True)
subprocess.run(['vvp','sim'],check=True)
