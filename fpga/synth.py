import json, shutil, subprocess
from pathlib import Path
root = Path(__file__).resolve().parent
out = root / 'build'
out.mkdir(exist_ok=True)
for tool in ('yosys','nextpnr-ecp5'):
    if not shutil.which(tool):
        raise SystemExit(f'Missing tool: {tool}. Install Yosys and nextpnr-ecp5.')
def run(args, log):
    with (out/log).open('w', encoding='utf-8') as f:
        p = subprocess.run(args, cwd=root, stdout=f, stderr=subprocess.STDOUT)
    if p.returncode:
        raise SystemExit(f'Failed: {args[0]}; see {out/log}')
run(['yosys','-p','read_verilog soc_fpga.v; hierarchy -check -top soc_fpga; synth_ecp5 -top soc_fpga -json build/netlist.json; check -assert; stat'], 'yosys.log')
run(['nextpnr-ecp5','--45k','--package','CABGA381','--speed','6','--json','build/netlist.json','--textcfg','build/routed.config','--freq','12','--timing-allow-fail','--lpf-allow-unconstrained','--report','build/report.json','--seed','1'], 'nextpnr.log')
r=json.loads((out/'report.json').read_text())
summary={'device':'LFE5U-45F, CABGA381, speed 6','utilization':r.get('utilization',{}),'fmax_mhz':r.get('fmax',{})}
(out/'summary.json').write_text(json.dumps(summary,indent=2))
print(json.dumps(summary,indent=2))
if not summary['fmax_mhz']:
    raise SystemExit('No Fmax reported; inspect nextpnr.log')
