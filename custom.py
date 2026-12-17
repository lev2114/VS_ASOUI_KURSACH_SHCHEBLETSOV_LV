import argparse
import os
from pathlib import Path
import subprocess
from tempfile import TemporaryDirectory
from asm import assemble

root = Path(__file__).resolve().parent
os.environ['PATH'] += os.pathsep + r'C:\iverilog\bin'
p = argparse.ArgumentParser()
p.add_argument('source', nargs='?', type=Path, default=root/'example.asm')
p.add_argument('voltage', nargs='?', type=int, default=0)
args = p.parse_args()
if not 0 <= args.voltage <= 255:
    p.error('voltage must be 0..255')
try:
    code = assemble(args.source.read_text(encoding='utf-8-sig'))
except (ValueError, OSError) as exc:
    p.error(str(exc))
with TemporaryDirectory() as tmp:
    Path(tmp,'program.bin').write_text(code, encoding='ascii')
    subprocess.run(['iverilog','-g2012','-s','custom','-o',Path(tmp,'sim'),
                    'soc_top.v','custom.v'],cwd=root,check=True)
    subprocess.run(['vvp','sim',f'+words={len(code.splitlines())}',
                    f'+voltage={args.voltage}'],cwd=tmp,check=True)
