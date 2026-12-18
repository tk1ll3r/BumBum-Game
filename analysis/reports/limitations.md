# Static-analysis limitations

- No APK execution or network request was performed.
- Java source is JADX output and may omit compiler or synthetic details.
- Native reconstruction is pseudo-C/C++ based on ELF, symbols, strings and ARM disassembly.
- Lua paths assembled from server data are marked dynamic or unresolved.
- CCBI fields outside the lightweight dependency parser remain raw binary evidence.
- `apktool` was unavailable, so Android resource XML is taken from REA and the unpacked ZIP.
