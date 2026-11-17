#!/usr/bin/env python3
"""Offline, deterministic incremental APK build. All writes stay under this directory."""
from pathlib import Path
import hashlib,json,os,shutil,struct,subprocess,zipfile,secrets
R=Path(__file__).resolve().parent
T=R.parent/'toolchain'
W=R.parents[3]
BASE=W/'diagnostics/2026-11-16_y900/module_redundancy/evidence/apks/local.penfix.compat.apk'
XPOSED=W/'repairs/2026-11-13_y900/build_tools/reference/api-82.jar'
EXPECTED='479b8cab2a3d0b3b3a960034c4b1a533e512c5364ec2af2b2b260c1895d02105'
OUT=R/'out';BUILD=R/'build';KEYS=R/'keys';E=R/'evidence'
for p in (OUT,BUILD,KEYS,E):p.mkdir(exist_ok=True)
def sha(p):return hashlib.sha256(p.read_bytes()).hexdigest()
def run(*args):
    result=subprocess.run([str(a) for a in args],cwd=R,stdout=subprocess.PIPE,stderr=subprocess.STDOUT,text=True)
    log.append('$ '+' '.join(str(a) for a in args)+'\n'+result.stdout)
    if result.returncode:raise RuntimeError(result.stdout)
    return result.stdout
log=[]
assert sha(BASE)==EXPECTED,'baseline hash differs'
classes=BUILD/'classes';dex=BUILD/'dex'
for d in (classes,dex):
    if d.exists():shutil.rmtree(d)
    d.mkdir()
run('/usr/bin/javac','-encoding','UTF-8','--release','11','-cp',str(T/'android-35.jar')+os.pathsep+str(XPOSED),'-d',classes,R/'src/local/penfix/compat/NativeBridgeV2.java')
files=sorted(classes.rglob('*.class'))
assert files and all(p.name.startswith('NativeBridgeV2') for p in files),'unexpected production classes'
run('/usr/bin/java','-cp',T/'d8-35.jar','com.android.tools.r8.D8','--min-api','28','--lib',T/'android-35.jar','--classpath',XPOSED,'--output',dex,*files)
shutil.copyfile(dex/'classes.dex',OUT/'classes2.dex')
# Parse actual DEX class_defs, not source names, to reject any unintended helper class.
data=(OUT/'classes2.dex').read_bytes()
def u32(off):return struct.unpack_from('<I',data,off)[0]
def dexstr(index):
    off=u32(u32(60)+4*index)
    while data[off]&128:off+=1
    off+=1;end=data.index(0,off)
    return data[off:end].decode('utf8')
names=[]
for i in range(u32(96)):
    cls=u32(u32(100)+32*i);string=u32(u32(68)+4*cls);names.append(dexstr(string))
assert names and all(n.startswith('Llocal/penfix/compat/NativeBridgeV2') for n in names),names
(E/'dex-class-definitions.json').write_text(json.dumps(names,indent=2)+'\n')
raw=OUT/'adapter-unsigned.apk'
with zipfile.ZipFile(BASE) as src,zipfile.ZipFile(raw,'w') as dst:
    assert 'classes2.dex' not in src.namelist()
    for info in src.infolist():
        payload=src.read(info.filename)
        if info.filename=='assets/xposed_init':
            assert payload.splitlines().count(b'local.penfix.compat.NativeBridge')==1
            payload=payload.replace(b'local.penfix.compat.NativeBridge\r\n',b'local.penfix.compat.NativeBridgeV2\r\n')
        dst.writestr(info,payload)
    info=zipfile.ZipInfo('classes2.dex',(1980,1,1,0,0,0));info.compress_type=zipfile.ZIP_DEFLATED;info.external_attr=0o100644<<16
    dst.writestr(info,data)
run(T/'zipalign','-f','4',raw,OUT/'adapter-aligned.apk')
key=KEYS/'nativebridge-v2.jks';password=KEYS/'keystore-password.txt'
assert key.is_file() and password.is_file(), 'Retained revision signing key is required; do not rotate certificate'
key.chmod(0o600);password.chmod(0o600)
assert password.exists()
# The base has historical v1 META-INF entries. Preserve their BYTES and sign v2 only.
# Repacking removes the old signing block, so append does NOT retain an old v2 signer.
run('/usr/bin/java','-jar',T/'apksigner-35.jar','sign','--ks',key,'--ks-key-alias','nativebridgev2','--ks-pass','file:'+str(password),
    '--min-sdk-version','28','--v1-signing-enabled','false','--v2-signing-enabled','true','--v3-signing-enabled','false','--v4-signing-enabled','false',
    '--append-signature','true','--alignment-preserved','true','--out',OUT/'local.penfix.compat-v2.apk',OUT/'adapter-aligned.apk')
verify=run('/usr/bin/java','-jar',T/'apksigner-35.jar','verify','--verbose','--print-certs','--min-sdk-version','28',OUT/'local.penfix.compat-v2.apk')
expected_cert='511b38cc968391781d572cacf9ce81cc2bac28e24eef19d96dee08febf34eab4'
assert 'Signer #1 certificate SHA-256 digest: '+expected_cert in verify, 'Retained signer certificate differs'
assert 'Number of signers: 1' in verify, 'Unexpected effective signer count'
(E/'signature-verification.txt').write_text(verify)
alignment=run(T/'zipalign','-c','-v','4',OUT/'local.penfix.compat-v2.apk')
(E/'alignment-verification.txt').write_text(alignment)
# Byte evidence includes every original ZIP payload, including old signature files.
with zipfile.ZipFile(BASE) as b,zipfile.ZipFile(OUT/'local.penfix.compat-v2.apk') as n:
    assert set(n.namelist())==set(b.namelist())|{'classes2.dex'},(b.namelist(),n.namelist())
    rows=[]
    for name in b.namelist():
        a,z=b.read(name),n.read(name)
        rows.append({'entry':name,'before_sha256':hashlib.sha256(a).hexdigest(),'after_sha256':hashlib.sha256(z).hexdigest(),'identical':a==z})
        if name!='assets/xposed_init':assert a==z,name
    before=b.read('assets/xposed_init').splitlines();after=n.read('assets/xposed_init').splitlines()
    assert after==[b'local.penfix.compat.NativeBridgeV2' if x==b'local.penfix.compat.NativeBridge' else x for x in before]
(E/'apk-entry-verification.json').write_text(json.dumps({'basis':'uncompressed ZIP entry payload bytes','only_added':'classes2.dex','only_changed':'assets/xposed_init','entries':rows,'xposed_entry_order_preserved':True,'all_other_entries_byte_identical':True},indent=2)+'\n')
shutil.copyfile(BASE,OUT/'local.penfix.compat-baseline.apk')
oldservice=R/'original/service.sh'
assert sha(oldservice)=='da8bc692206b1d8fa219c9b92aac91ed4147b174954c13e9c96679c6ec0e170f'
oldline='_expected=$(sha256sum "$APK" | cut -d \' \' -f 1)'
service=oldservice.read_text();assert service.count(oldline)==1
newhash=sha(OUT/'local.penfix.compat-v2.apk')
newservice=service.replace(oldline,"_expected='"+newhash+"'\n[ \"$(sha256sum \"$APK\" | cut -d ' ' -f 1)\" = \"$_expected\" ] || { echo 'adapter artifact hash mismatch'; exit 4; }")
(OUT/'service-v2.sh').write_text(newservice)
(OUT/'manifest.env').write_text("BASE_APK_SHA256='"+EXPECTED+"'\nNEW_APK_SHA256='"+newhash+"'\nBASE_SERVICE_SHA256='"+sha(oldservice)+"'\nNEW_SERVICE_SHA256='"+sha(OUT/'service-v2.sh')+"'\n")
artifacts=[]
for p in sorted(OUT.iterdir()):
    if p.is_file():artifacts.append({'path':str(p.relative_to(R)),'size':p.stat().st_size,'sha256':sha(p)})
manifest={'schema':1,'offline':True,'baseline_apk':{'path':str(BASE),'sha256':EXPECTED},'production_source':{'path':'src/local/penfix/compat/NativeBridgeV2.java','sha256':sha(R/'src/local/penfix/compat/NativeBridgeV2.java')},'original_source_sha256':sha(R/'original/local/penfix/compat/NativeBridge.java'),
    'toolchain':[{'path':str(p),'sha256':sha(p)} for p in [T/'android-35.jar',T/'d8-35.jar',T/'apksigner-35.jar',T/'zipalign',XPOSED]],
    'signature':{'new_key':str(key.relative_to(R)),'key_sha256':sha(key),'alias':'nativebridgev2','certificate_sha256':expected_cert,'schemes':['v2'],'historical_v1_entries_preserved_inactive':True,'uninstall_required_on_first_deploy':True},'artifacts':artifacts}
(R/'build_manifest.json').write_text(json.dumps(manifest,indent=2)+'\n')
(R/'SHA256SUMS.txt').write_text(''.join(a['sha256']+'  '+a['path']+'\n' for a in artifacts))
(E/'build-output.txt').write_text('\n'.join(log))
print('APK SHA256 '+newhash)
print('DEX SHA256 '+sha(OUT/'classes2.dex'))
print('ALL ORIGINAL ZIP ENTRY BYTES IDENTICAL EXCEPT xposed_init; classes2.dex only addition')
