#!/usr/bin/env python3
"""Extract the APK once and produce a content inventory.

The APK is kept as the source of truth.  This script writes one unpacked copy
under analysis/apk-unpacked and avoids copying the APK itself.
"""
from __future__ import annotations

import argparse
import hashlib
import json
import os
import posixpath
import shutil
import zipfile
from pathlib import Path


def sha256_file(path: Path, chunk_size: int = 1024 * 1024) -> str:
    h = hashlib.sha256()
    with path.open("rb") as fh:
        for chunk in iter(lambda: fh.read(chunk_size), b""):
            h.update(chunk)
    return h.hexdigest()


def safe_destination(root: Path, name: str) -> Path:
    name = name.replace("\\", "/")
    if name.startswith("/") or "\x00" in name:
        raise ValueError(f"unsafe ZIP member {name!r}")
    normalized = posixpath.normpath(name)
    if normalized == ".." or normalized.startswith("../"):
        raise ValueError(f"unsafe ZIP member {name!r}")
    return root.joinpath(*normalized.split("/"))


def main() -> int:
    ap = argparse.ArgumentParser()
    ap.add_argument("apk", type=Path)
    ap.add_argument("--out", type=Path, default=Path("analysis/apk-unpacked"))
    ap.add_argument("--manifest", type=Path, default=Path("analysis/apk-manifest.json"))
    ap.add_argument("--no-extract", action="store_true")
    args = ap.parse_args()

    apk = args.apk.resolve()
    out = args.out.resolve()
    manifest_path = args.manifest.resolve()
    out.mkdir(parents=True, exist_ok=True)
    records = []
    category_counts: dict[str, int] = {}
    category_sizes: dict[str, int] = {}

    with zipfile.ZipFile(apk) as zf:
        infos = zf.infolist()
        for info in infos:
            if info.filename.endswith("/"):
                records.append({
                    "path": info.filename,
                    "directory": True,
                    "compressed_size": info.compress_size,
                    "size": 0,
                })
                continue
            dst = safe_destination(out, info.filename)
            if not args.no_extract:
                dst.parent.mkdir(parents=True, exist_ok=True)
                # Streaming copy avoids holding an APK member in memory.
                with zf.open(info, "r") as src, dst.open("wb") as target:
                    shutil.copyfileobj(src, target, length=1024 * 1024)
                digest = sha256_file(dst)
            else:
                h = hashlib.sha256()
                with zf.open(info, "r") as src:
                    for chunk in iter(lambda: src.read(1024 * 1024), b""):
                        h.update(chunk)
                digest = h.hexdigest()
            top = info.filename.split("/", 1)[0]
            category_counts[top] = category_counts.get(top, 0) + 1
            category_sizes[top] = category_sizes.get(top, 0) + info.file_size
            records.append({
                "path": info.filename,
                "directory": False,
                "compressed_size": info.compress_size,
                "size": info.file_size,
                "crc32": f"{info.CRC:08x}",
                "sha256": digest,
                "compression": info.compress_type,
                "date_time": list(info.date_time),
            })

    manifest = {
        "apk": str(apk),
        "apk_sha256": sha256_file(apk),
        "entry_count": len(records),
        "file_count": sum(1 for x in records if not x.get("directory")),
        "total_uncompressed_bytes": sum(x.get("size", 0) for x in records),
        "total_compressed_bytes": sum(x.get("compressed_size", 0) for x in records),
        "top_level_counts": category_counts,
        "top_level_uncompressed_bytes": category_sizes,
        "extracted_to": None if args.no_extract else str(out),
        "entries": records,
    }
    manifest_path.parent.mkdir(parents=True, exist_ok=True)
    manifest_path.write_text(json.dumps(manifest, ensure_ascii=False, indent=2) + "\n")
    print(json.dumps({
        "entry_count": len(records),
        "file_count": manifest["file_count"],
        "total_uncompressed_bytes": manifest["total_uncompressed_bytes"],
        "manifest": str(manifest_path),
        "extracted_to": manifest["extracted_to"],
    }, indent=2))
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
