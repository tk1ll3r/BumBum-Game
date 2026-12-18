# Bùm Chíu reverse workspace

This directory contains the static reverse artefacts for the APK.

## Main paths

- `apk-unpacked/` contains the complete APK extraction.
- `source/java/` contains 2,625 JADX Java sources.
- `source/lua/` is reserved for the decoded Lua copy. The existing decoded files are in `lua-decoded/`.
- `source/native/native_recovered.cpp` contains the source-oriented native recovery bundle.
- `native/` contains the ARM libraries, strings and disassembly.
- `asset-catalog.json` contains metadata for all 7,536 `ppyzres` files.
- `characters.json` and `effects.json` contain parsed animation and effect indexes.
- `reports/` contains Markdown reports and local HTML galleries.

## Rebuild indexes

```bash
python3 analysis/tools/extract_apk.py Bùm+Chíu_1.0.0_APKPure.apk
python3 analysis/tools/reconstruct_native.py
python3 analysis/tools/build_indices.py --root analysis
python3 analysis/tools/finalize_reports.py
python3 analysis/tools/validate.py
```

The process is static. It does not launch the APK and does not contact any
application endpoint.
