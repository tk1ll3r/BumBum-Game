#!/usr/bin/env python3
from __future__ import annotations
import argparse
import shutil
from pathlib import Path

ap = argparse.ArgumentParser()
ap.add_argument('--source', type=Path, default=Path('analysis/apk-unpacked/assets/ppyzres'))
ap.add_argument('--destination', type=Path, default=Path('ios/Resources/ppyzres'))
ap.add_argument('--lua-mode', choices=('decoded', 'encrypted'), default='decoded')
args = ap.parse_args()
source = args.source.resolve()
destination = args.destination.resolve()
if not source.is_dir():
    raise SystemExit(f'source does not exist: {source}')
destination.parent.mkdir(parents=True, exist_ok=True)
if destination.exists() or destination.is_symlink():
    shutil.rmtree(destination)
shutil.copytree(source, destination, symlinks=False)
if args.lua_mode == 'decoded':
    decoded = Path('analysis/lua-decoded/assets/ppyzres/script/lua').resolve()
    lua_target = destination / 'script' / 'lua'
    if decoded.is_dir():
        shutil.rmtree(lua_target)
        shutil.copytree(decoded, lua_target, symlinks=False)
        readme = source / 'script' / 'lua' / 'lib' / 'bit' / 'readme.txt'
        if readme.exists():
            target_readme = lua_target / 'lib' / 'bit' / 'readme.txt'
            target_readme.parent.mkdir(parents=True, exist_ok=True)
            shutil.copy2(readme, target_readme)
print(f'staged {destination}')
print(f'lua_mode={args.lua_mode}')
