import os, subprocess
from pathlib import Path
os.chdir(Path(__file__).parent)
os.environ['PATH'] += os.pathsep + r'C:\iverilog\bin'
subprocess.run('iverilog -g2012 -o monitor soc_top.v live.v'.split(),check=True)
with subprocess.Popen(['vvp','monitor'],stdin=subprocess.PIPE,
                      stdout=subprocess.PIPE,text=True) as sim:
    try:
        while True:
            s=input('Voltage in 0.1 V (32 = 3.2 V), Enter to exit: ')
            if not s:
                break
            if not s.isdecimal() or int(s)>255:
                print('0..255')
                continue
            print(int(s),file=sim.stdin,flush=True)
            result=sim.stdout.readline().strip()
            if not result.startswith('LED '):
                raise RuntimeError(result)
            print(result, result[4:][::-1].replace('1','#').replace('0','.'))
    finally:
        sim.stdin.close()
