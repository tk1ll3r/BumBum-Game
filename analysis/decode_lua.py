#!/usr/bin/env python3
"""Decode Bùm Chíu's ppyz Lua container used by libcocos2dcpp.so."""
from __future__ import annotations
import argparse, json
from pathlib import Path

KEY = b"ppyzbmw5dc"

def decrypt_dnd(data: bytes, key: bytes = KEY) -> bytes:
    if len(data) < 2:
        raise ValueError("encrypted block too short")
    seed = data[-1]
    if seed >= len(data) - 1:
        raise ValueError(f"invalid insertion index {seed} for block length {len(data)}")
    mask = data[seed]
    out = bytearray(len(data) - 1)
    for i in range(len(data) - 1):
        src = data[i] if i < seed else data[i + 1]
        out[i] = src ^ mask ^ key[i % len(key)]
    # Native routine allocates len-1 bytes, puts NUL at len-2. The returned
    # logical payload therefore contains len-2 bytes.
    return bytes(out[:-1])

def decode_container(data: bytes) -> tuple[bytes, bytes, dict]:
    pos = 0
    if len(data) < 4:
        raise ValueError("missing metadata length")
    n1 = int.from_bytes(data[pos:pos+4], "big")
    pos += 4
    if pos + n1 + 2 > len(data):
        raise ValueError("metadata block exceeds file")
    enc_meta = data[pos:pos+n1+2]
    pos += n1 + 2
    meta = decrypt_dnd(enc_meta)
    if pos + 8 + 4 > len(data):
        raise ValueError("missing secondary header")
    skipped = data[pos:pos+8]
    pos += 8
    n2 = int.from_bytes(data[pos:pos+4], "big")
    pos += 4
    half = n2 // 2
    block_len = half + 2
    if pos + 2 * block_len > len(data):
        raise ValueError("payload blocks exceed file")
    enc_a = data[pos:pos+block_len]
    pos += block_len
    enc_b = data[pos:pos+block_len]
    pos += block_len
    # decodeLua decrypts both halves and emits the second half first.
    a = decrypt_dnd(enc_a)
    b = decrypt_dnd(enc_b)
    remaining = data[pos:]
    tail = None
    if remaining and remaining[0] != 0:
        # Native code consumes a marker byte, then reads one more byte and
        # appends that second byte as the final output byte.
        if len(remaining) >= 2:
            tail = remaining[1]
    out = b + a
    if tail is not None:
        out += bytes([tail])
    info = {
        "metadata_length": n1,
        "metadata": meta.hex(),
        "skipped_header": skipped.hex(),
        "payload_length": n2,
        "payload_half": half,
        "remaining_length": len(remaining),
        "remaining_prefix": remaining[:12].hex(),
        "tail_byte": tail,
        "encoded_length": len(data),
        "decoded_length": len(out),
    }
    return out, meta, info

def main() -> int:
    ap = argparse.ArgumentParser()
    ap.add_argument("input", type=Path)
    ap.add_argument("output", type=Path)
    ap.add_argument("--manifest", type=Path)
    args = ap.parse_args()
    data = args.input.read_bytes()
    out, meta, info = decode_container(data)
    args.output.parent.mkdir(parents=True, exist_ok=True)
    args.output.write_bytes(out)
    if args.manifest:
        args.manifest.write_text(json.dumps(info, ensure_ascii=False, indent=2) + "\n")
    return 0

if __name__ == "__main__":
    raise SystemExit(main())
