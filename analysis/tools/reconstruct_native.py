#!/usr/bin/env python3
"""Generate a source-oriented native recovery bundle from static evidence."""
from __future__ import annotations

import argparse
import hashlib
import json
import re
from pathlib import Path


LABEL = re.compile(r"^([0-9a-f]+) <(.+)>:$")


def clean_identifier(name: str, index: int) -> str:
    base = re.sub(r"[^A-Za-z0-9_]", "_", name)
    base = re.sub(r"_+", "_", base).strip("_") or "anonymous"
    if base[0].isdigit():
        base = "fn_" + base
    return f"recovered_{index:05d}_{base[:100]}"


def main() -> int:
    ap = argparse.ArgumentParser()
    ap.add_argument("--disassembly", type=Path, default=Path("analysis/native/disassembly.txt"))
    ap.add_argument("--out", type=Path, default=Path("analysis/source/native"))
    args = ap.parse_args()
    text = args.disassembly.read_text(errors="replace")
    symbols = []
    seen = set()
    for line in text.splitlines():
        match = LABEL.match(line)
        if not match:
            continue
        address, name = match.groups()
        key = (address, name)
        if key in seen:
            continue
        seen.add(key)
        symbols.append({"index": len(symbols), "address": "0x" + address, "name": name, "identifier": clean_identifier(name, len(symbols))})

    args.out.mkdir(parents=True, exist_ok=True)
    (args.out / "native-symbols.json").write_text(json.dumps({"count": len(symbols), "symbols": symbols}, ensure_ascii=False, indent=2) + "\n")
    cpp = []
    cpp.append("// Automatically generated native recovery bundle.\n")
    cpp.append("// Each stub preserves the original disassembly symbol and address.\n")
    cpp.append("// Bodies are intentionally conservative because the APK contains ARM binary code, not source.\n")
    cpp.append("#include <cstdint>\n#include <string>\n#include <vector>\n#include <stdexcept>\n\n")
    cpp.append("namespace bumchiu_recovered {\n\n")
    cpp.append("static const std::string kLuaKey = \"ppyzbmw5dc\";\n\n")
    cpp.append("std::vector<std::uint8_t> decrypt_dnd_block(const std::vector<std::uint8_t>& encrypted) {\n")
    cpp.append("    if (encrypted.size() < 2) throw std::invalid_argument(\"encrypted block too short\");\n")
    cpp.append("    const std::size_t seed = encrypted.back();\n")
    cpp.append("    if (seed >= encrypted.size() - 1) throw std::invalid_argument(\"invalid insertion index\");\n")
    cpp.append("    const std::uint8_t mask = encrypted[seed];\n")
    cpp.append("    std::vector<std::uint8_t> output(encrypted.size() - 2);\n")
    cpp.append("    for (std::size_t i = 0; i < encrypted.size() - 1; ++i) {\n")
    cpp.append("        const std::uint8_t src = i < seed ? encrypted[i] : encrypted[i + 1];\n")
    cpp.append("        if (i < output.size()) output[i] = src ^ mask ^ static_cast<std::uint8_t>(kLuaKey[i % kLuaKey.size()]);\n")
    cpp.append("    }\n    return output;\n}\n\n")
    cpp.append("std::vector<std::uint8_t> decode_lua_container(const std::vector<std::uint8_t>& input) {\n")
    cpp.append("    auto u32be = [](const std::vector<std::uint8_t>& d, std::size_t p) { return (std::uint32_t(d[p]) << 24) | (std::uint32_t(d[p+1]) << 16) | (std::uint32_t(d[p+2]) << 8) | std::uint32_t(d[p+3]); };\n")
    cpp.append("    std::size_t p = 0;\n    if (input.size() < 4) throw std::invalid_argument(\"missing metadata length\");\n")
    cpp.append("    const std::size_t metadata_length = u32be(input, p); p += 4 + metadata_length + 2 + 8;\n")
    cpp.append("    if (p + 4 > input.size()) throw std::invalid_argument(\"missing payload length\");\n")
    cpp.append("    const std::size_t payload_length = u32be(input, p); p += 4;\n    const std::size_t half = payload_length / 2;\n")
    cpp.append("    const std::size_t block_length = half + 2;\n    if (p + block_length * 2 > input.size()) throw std::invalid_argument(\"payload exceeds container\");\n")
    cpp.append("    std::vector<std::uint8_t> a(input.begin() + p, input.begin() + p + block_length); p += block_length;\n")
    cpp.append("    std::vector<std::uint8_t> b(input.begin() + p, input.begin() + p + block_length);\n    auto decoded_a = decrypt_dnd_block(a); auto decoded_b = decrypt_dnd_block(b);\n")
    cpp.append("    decoded_b.insert(decoded_b.end(), decoded_a.begin(), decoded_a.end());\n    return decoded_b;\n}\n\n")
    for symbol in symbols:
        escaped = symbol["name"].replace("*/", "* /")
        cpp.append(f"// {symbol['address']} <{escaped}>\n")
        cpp.append(f"void {symbol['identifier']}() {{ /* ARM implementation preserved in disassembly */ }}\n\n")
    cpp.append("} // namespace bumchiu_recovered\n")
    (args.out / "native_recovered.cpp").write_text("".join(cpp))
    (args.out / "README.md").write_text("""# Native recovery

`native_recovered.cpp` contains a source-oriented recovery bundle. The Lua
container decoder is reconstructed from the observed ARM routine and verified
against the decoded Lua files. Other symbols are emitted as evidence stubs
with their original address and symbol name. The complete ARM instructions
remain in `analysis/native/disassembly.txt`.
""")
    print(json.dumps({"symbols": len(symbols), "source": str(args.out / "native_recovered.cpp")}, indent=2))
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
