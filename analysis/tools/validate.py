from __future__ import annotations
import hashlib, json, subprocess
from pathlib import Path
root=Path('analysis')
errors=[]
manifest=json.loads((root/'apk-manifest.json').read_text())
if manifest['entry_count'] != 8415: errors.append(('apk_entry_count',manifest['entry_count']))
if manifest['file_count'] != 8415: errors.append(('apk_file_count',manifest['file_count']))
# Verify extracted files against the ZIP manifest without rehashing directories.
for rec in manifest['entries']:
    if rec.get('directory'): continue
    p=root/'apk-unpacked'/rec['path']
    if not p.exists(): errors.append(('missing',rec['path'])); continue
    if p.stat().st_size != rec['size']: errors.append(('size',rec['path']))
    h=hashlib.sha256();
    with p.open('rb') as f:
        for c in iter(lambda:f.read(1024*1024),b''): h.update(c)
    if h.hexdigest()!=rec['sha256']: errors.append(('hash',rec['path']))
# Lua
lm=json.loads((root/'lua-decoded/manifest.json').read_text())
if len(lm)!=542: errors.append(('lua_manifest',len(lm)))
if any(v.get('decoded_length') != v.get('payload_length') for v in lm.values()): errors.append(('lua_lengths',True))
if len(list((root/'lua-decoded').rglob('*.lua')))!=542: errors.append(('lua_files',len(list((root/'lua-decoded').rglob('*.lua')))))
# Java
sj=json.loads((root/'source-java-manifest.json').read_text())
if sj.get('count') != 2625: errors.append(('java_manifest',sj.get('count')))
if len(list((root/'source/java').rglob('*.java'))) != 2625: errors.append(('java_files',len(list((root/'source/java').rglob('*.java')))))
if any('error' in x for x in sj.get('manifest',[])): errors.append(('java_errors',sum('error' in x for x in sj['manifest'])))
# Native and asset indexes
ni=json.loads((root/'native-index.json').read_text())
if len(ni.get('libraries',[])) != 2: errors.append(('native_libraries',len(ni.get('libraries',[]))))
ac=json.loads((root/'asset-catalog.json').read_text())
if ac.get('count') != 7536: errors.append(('asset_count',ac.get('count')))
ec=json.loads((root/'effects.json').read_text())
if ec.get('count') != 1038: errors.append(('ccbi_count',ec.get('count')))
if ec.get('magic_ok') != 1038: errors.append(('ccbi_magic',ec.get('magic_ok')))
cc=json.loads((root/'characters.json').read_text())
expected={'character':(37,37),'hero':(383,188),'pet':(9,9)}
for k,(xml_count,complete) in expected.items():
    if cc[k]['xml_bundles'] != xml_count: errors.append((k+'_xml',cc[k]['xml_bundles']))
    if cc[k]['complete_bundles'] != complete: errors.append((k+'_complete',cc[k]['complete_bundles']))
result={'ok':not errors,'errors':errors,'checks':{'apk_entries':manifest['entry_count'],'apk_bytes':manifest['total_uncompressed_bytes'],'lua_files':len(lm),'java_files':len(list((root/'source/java').rglob('*.java'))),'assets':ac['count'],'ccbi':ec['count'],'ccbi_magic_ok':ec['magic_ok'],'native_libraries':len(ni['libraries']),'character_xml_bundles':cc['character']['xml_bundles'],'hero_xml_bundles':cc['hero']['xml_bundles'],'pet_xml_bundles':cc['pet']['xml_bundles']}}
(root/'validation.json').write_text(json.dumps(result,ensure_ascii=False,indent=2)+'\n')
print(json.dumps(result,ensure_ascii=False,indent=2))
raise SystemExit(0 if not errors else 1)
