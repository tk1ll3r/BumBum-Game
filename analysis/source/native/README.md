# Native recovery

`native_recovered.cpp` contains a source-oriented recovery bundle. The Lua
container decoder is reconstructed from the observed ARM routine and verified
against the decoded Lua files. Other symbols are emitted as evidence stubs
with their original address and symbol name. The complete ARM instructions
remain in `analysis/native/disassembly.txt`.
