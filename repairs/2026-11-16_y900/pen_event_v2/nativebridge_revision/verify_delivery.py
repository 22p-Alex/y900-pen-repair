#!/usr/bin/env python3
from pathlib import Path
import hashlib,json,difflib,re
R=Path(__file__).resolve().parent
W=R.parents[3]
def sha(p):return hashlib.sha256(p.read_bytes()).hexdigest()
orig=R.parent/'inbox/pen-fix-src-20261116/Pad/pen-app-compat/src/local/penfix/compat/NativeBridge.java'
copy=R/'original/local/penfix/compat/NativeBridge.java'
assert orig.read_bytes()==copy.read_bytes()
prod=R/'src/local/penfix/compat/NativeBridgeV2.java'
(R/'evidence/source.diff').write_text(''.join(difflib.unified_diff(copy.read_text().splitlines(True),prod.read_text().splitlines(True),fromfile=str(orig),tofile=str(prod))))
for name,source,test in [('before',copy,R/'test-src/before/local/penfix/compat/NativeBridge.java'),('after',prod,R/'test-src/after/local/penfix/compat/NativeBridgeV2.java')]:
    (R/f'evidence/test-seams-{name}.diff').write_text(''.join(difflib.unified_diff(source.read_text().splitlines(True),test.read_text().splitlines(True),fromfile=str(source),tofile=str(test))))
# The independent oracle, runtime decision-free observation code and runner are untouched.
rows=[]
for folder in ('src','tests'):
    for p in sorted((R.parent/'harness'/folder).rglob('*')):
        if p.is_file():
            q=R/'harness-runtime'/p.relative_to(R.parent/'harness');assert p.read_bytes()==q.read_bytes(),p
            rows.append({'path':str(p),'sha256':sha(p),'clone_identical':True})
for name in ('run.sh','verify_evidence.py','README.md'):
    p=R.parent/'harness'/name;q=R/'harness-runtime'/name;assert p.read_bytes()==q.read_bytes();rows.append({'path':str(p),'sha256':sha(p),'clone_identical':True})
for name in ('ReviewRegressions.java','RevisionAcceptance.java'):
    p=R.parent/'reviewer'/name;q=R/'harness-adapter/harness/nativebridge'/name
    assert p.read_bytes()==q.read_bytes(),p
    rows.append({'path':str(p),'sha256':sha(p),'test_clone_identical':True})
previous=R.parent/'nativebridge/src/local/penfix/compat/NativeBridgeV2.java'
(R/'evidence/revision.diff').write_text(''.join(difflib.unified_diff(previous.read_text().splitlines(True),prod.read_text().splitlines(True),fromfile=str(previous),tofile=str(prod))))
for name in ('vendor-ancestor-contract.json','vendor-lifecycle-contract.json'):
    p=R.parent/'reviewer/device-before-readonly'/name
    rows.append({'path':str(p),'sha256':sha(p),'used_read_only':True})
for name in ('DESIGN.md','SOURCE_VERIFICATION.md','baseline_manifest.json'):
    p=R.parent/name;rows.append({'path':str(p),'sha256':sha(p),'used_read_only':True})
(R/'evidence/input-and-oracle-verification.json').write_text(json.dumps({'original_source_byte_identical':True,'original_source_sha256':sha(orig),'read_only_inputs':rows},indent=2)+'\n')
properties=[]
for code in ('P1','P2','P3','P4','P5','P6'):
    d={'property':code}
    for stage in ('before','after'):
        s=(R/f'evidence/{stage}/external-adapter-output.txt').read_text()
        d[stage]={'passed':len(re.findall(r'^PASS '+code+r'\.',s,re.M)),'failed':len(re.findall(r'^FAIL '+code+r'\.',s,re.M)),'errors':len(re.findall(r'^ERROR '+code+r'\.',s,re.M))}
    properties.append(d)
(R/'evidence/property-results.json').write_text(json.dumps(properties,indent=2)+'\n')
# Full hashes for deliverable sources, scripts, APK/dex, and verification evidence.
selected=[]
for folder in ('src','original','harness-adapter','test-src','out','evidence/first-version-review','evidence/main-independent','evidence/reason-split','evidence/reason-details'):
    selected.extend(p for p in (R/folder).rglob('*') if p.is_file())
selected.extend(p for p in R.iterdir() if p.is_file() and p.name not in ('delivery_manifest.json','DELIVERY_SHA256SUMS.txt'))
selected.extend(p for p in (R/'evidence').iterdir() if p.is_file())
for folder in ('before','after'):
    selected.extend(p for p in (R/'evidence'/folder).iterdir() if p.is_file())
entries=[{'path':str(p.relative_to(R)),'size':p.stat().st_size,'sha256':sha(p)} for p in sorted(set(selected))]
(R/'delivery_manifest.json').write_text(json.dumps({'schema':1,'all_task_writes_under':str(R),'device_operations_executed':False,'delivery_files':entries},indent=2)+'\n')
(R/'DELIVERY_SHA256SUMS.txt').write_text(''.join(x['sha256']+'  '+x['path']+'\n' for x in entries))
print('DELIVERY VERIFIED: original source copy and cloned independent oracle byte identical; '+str(len(entries))+' files hashed')
print(json.dumps(properties,indent=2))
