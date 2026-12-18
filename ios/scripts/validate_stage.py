#!/usr/bin/env python3
from __future__ import annotations
import json
import sys
from pathlib import Path

root = Path(sys.argv[1] if len(sys.argv) > 1 else 'ios/Resources/ppyzres')
required = [
    root / 'script/lua/LMain.lua',
    root / 'script/lua/LGlobal.lua',
    root / 'ani/character/C0_B001.xml',
    root / 'ani/character/C0_B001.plist',
    root / 'ani/character/C0_B001.jpg',
    root / 'ani/character/C0_B001_alpha_mask.png',
    root / 'ani/effect/eff_c0_b001_gongji1.ccbi',
]
missing = [str(p) for p in required if not p.exists()]
count = sum(1 for p in root.rglob('*') if p.is_file()) if root.exists() else 0
if missing or count < 7536:
    print(json.dumps({'ok': False, 'file_count': count, 'missing': missing}, indent=2))
    raise SystemExit(1)
print(json.dumps({'ok': True, 'file_count': count, 'missing': []}, indent=2))
