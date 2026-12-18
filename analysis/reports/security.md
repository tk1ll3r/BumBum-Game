# Security observations

Local evidence contains SDK identifiers, API constants, a crash report path,
tracking identifiers, payment URL templates, device identifiers and custom
Lua/crash encryption logic. Exact values remain in local source and native
evidence. They are intentionally omitted from the final chat response.

Relevant evidence paths include `analysis/source/java/`, `analysis/lua-decoded/`,
`analysis/native/strings.txt`, `analysis/native/disassembly.txt` and
`analysis/source/native/native_recovered.cpp`.
