#!/usr/bin/env python3
from pathlib import Path
import hashlib,json,subprocess
r=Path(__file__).resolve().parent
outputs=[];snapshots=[]
for i in (1,2):
    result=subprocess.run(['/usr/bin/python3',str(r/'build.py')],cwd=r,text=True,stdout=subprocess.PIPE,stderr=subprocess.STDOUT)
    outputs.append('BUILD '+str(i)+' exit='+str(result.returncode)+'\n'+result.stdout)
    if result.returncode:raise RuntimeError(result.stdout)
    manifest=json.loads((r/'build_manifest.json').read_text())
    snapshots.append({a['path']:a['sha256'] for a in manifest['artifacts']})
assert snapshots[0]==snapshots[1],snapshots
record={'reproducible':True,'condition':'same canonical working source, baseline, JDK/toolchain and retained new signing key','builds':snapshots}
(r/'evidence/reproducibility.json').write_text(json.dumps(record,indent=2)+'\n')
(r/'evidence/reproducibility-output.txt').write_text('\n'.join(outputs)+'\nALL OUTPUT ARTIFACT HASHES IDENTICAL ACROSS BOTH BUILDS\n')
print(json.dumps(record,indent=2))
