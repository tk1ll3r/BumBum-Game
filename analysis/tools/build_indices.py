#!/usr/bin/env python3
"""Build static indexes for the extracted Bùm Chíu APK.

This intentionally uses lightweight parsers so it works without apktool,
Pillow, Capstone, or a running Android device.
"""
from __future__ import annotations

import argparse
import hashlib
import json
import os
import plistlib
import re
import subprocess
import xml.etree.ElementTree as ET
from collections import Counter, defaultdict
from pathlib import Path


EXTENSIONS = {
    ".lua": "lua", ".json": "json", ".xml": "xml", ".plist": "plist",
    ".ccbi": "ccbi", ".png": "png", ".jpg": "jpg", ".jpeg": "jpg",
    ".mp3": "mp3", ".fnt": "fnt", ".ttf": "ttf", ".txt": "txt",
}
ASSET_RE = re.compile(
    r"(?P<token>(?:ppyzres/)?(?:ani|cocomap|cocouinew|equipitems|icon|avatar|"
    r"explode|guide|hud|sound|music)/[^\"'\s,;()]+|[^\"'\s,;()]+\.(?:ccbi|plist|xml|png|jpg|jpeg|mp3))",
    re.I,
)
URL_RE = re.compile(r"https?://[^\"'\s]+", re.I)
CCBI_REF_RE = re.compile(rb"(?<![A-Za-z0-9_])([A-Za-z0-9_./()\-]+\.(?:png|jpg|jpeg|plist|fnt))(?![A-Za-z0-9_])", re.I)


def sha256(path: Path) -> str:
    h = hashlib.sha256()
    with path.open("rb") as f:
        for chunk in iter(lambda: f.read(1024 * 1024), b""):
            h.update(chunk)
    return h.hexdigest()


def image_dimensions(path: Path) -> tuple[int | None, int | None]:
    """Read PNG/JPEG dimensions without third-party image libraries."""
    try:
        with path.open("rb") as f:
            head = f.read(32)
            if head[:8] == b"\x89PNG\r\n\x1a\n" and len(head) >= 24:
                return int.from_bytes(head[16:20], "big"), int.from_bytes(head[20:24], "big")
            if head[:2] != b"\xff\xd8":
                return None, None
            f.seek(2)
            while True:
                marker = f.read(2)
                if len(marker) != 2:
                    return None, None
                while marker[0] != 0xFF:
                    marker = f.read(2)
                code = marker[1]
                if code in (0xD8, 0xD9):
                    continue
                size_b = f.read(2)
                if len(size_b) != 2:
                    return None, None
                size = int.from_bytes(size_b, "big")
                if code in set(range(0xC0, 0xC4)) | set(range(0xC5, 0xC8)) | set(range(0xC9, 0xCC)) | set(range(0xCD, 0xD0)):
                    data = f.read(5)
                    if len(data) == 5:
                        return int.from_bytes(data[1:3], "big"), int.from_bytes(data[3:5], "big")
                    return None, None
                f.seek(max(0, size - 2), 1)
    except OSError:
        return None, None


def text_read(path: Path, limit: int = 4_000_000) -> str:
    data = path.read_bytes()[:limit]
    for encoding in ("utf-8", "gb18030", "latin-1"):
        try:
            return data.decode(encoding)
        except UnicodeDecodeError:
            pass
    return data.decode("utf-8", errors="replace")


def parse_xml(path: Path) -> dict:
    result = {"parse_status": "ok", "root": None, "tag_counts": {}, "attributes": {}}
    try:
        root = ET.parse(path).getroot()
        tags = Counter()
        attrs = defaultdict(list)
        for node in root.iter():
            tags[node.tag.split("}")[-1]] += 1
            for key, value in node.attrib.items():
                key = key.split("}")[-1]
                if len(attrs[key]) < 100:
                    attrs[key].append(value)
        result.update({"root": root.tag.split("}")[-1], "tag_counts": dict(tags), "attributes": dict(attrs)})
    except Exception as exc:
        result = {"parse_status": "error", "error": str(exc)}
    return result


def parse_plist(path: Path) -> dict:
    try:
        with path.open("rb") as f:
            value = plistlib.load(f)
        frames = value.get("frames", {}) if isinstance(value, dict) else {}
        metadata = value.get("metadata", {}) if isinstance(value, dict) else {}
        return {
            "parse_status": "ok",
            "frame_count": len(frames) if isinstance(frames, dict) else 0,
            "frame_names": list(frames)[:100] if isinstance(frames, dict) else [],
            "metadata": metadata if isinstance(metadata, dict) else {},
        }
    except Exception as exc:
        return {"parse_status": "error", "error": str(exc)}


def canonical_candidates(ref: str) -> list[str]:
    ref = ref.replace("\\", "/").lstrip("./")
    ref = re.sub(r"^ppyzres/", "", ref)
    out = []
    if ref.startswith(("texture/", "plist/")):
        out.append("assets/ppyzres/ani/effect/" + ref)
    out.append("assets/ppyzres/" + ref)
    out.append("assets/ppyzres/ani/effect/" + ref)
    base = Path(ref).name
    for root in ("assets/ppyzres/ani/effect", "assets/ppyzres/ani/hero", "assets/ppyzres/ani/pet", "assets/ppyzres/ani/character"):
        out.append(root + "/" + base)
    stem = str(Path(ref).with_suffix(""))
    for suffix in (".jpg", "_alpha_mask.png", ".png"):
        for root in ("assets/ppyzres/ani/effect/texture", "assets/ppyzres/ani/effect", "assets/ppyzres/ani/hero", "assets/ppyzres/ani/character"):
            out.append(root + "/" + Path(stem).name + suffix)
    return list(dict.fromkeys(out))


def resolve_ref(ref: str, paths: set[str], by_basename: dict[str, list[str]], frame_index: dict[str, list[str]] | None = None) -> str | None:
    for candidate in canonical_candidates(ref):
        if candidate in paths:
            return candidate
    base = Path(ref).name
    for candidate in by_basename.get(base, []):
        return candidate
    for candidate in by_basename.get(Path(base).stem + ".jpg", []):
        return candidate
    for candidate in by_basename.get(Path(base).stem + "_alpha_mask.png", []):
        return candidate
    if frame_index:
        plist_paths = frame_index.get(base) or frame_index.get(Path(base).name)
        if plist_paths:
            return "frame:" + plist_paths[0] + "#" + base
    return None


def parse_ccbi(path: Path, paths: set[str], by_basename: dict[str, list[str]], frame_index: dict[str, list[str]]) -> dict:
    data = path.read_bytes()
    raw_refs = sorted({x.decode("latin-1") for x in CCBI_REF_RE.findall(data)})
    resolved = {}
    unresolved = []
    for ref in raw_refs:
        target = resolve_ref(ref, paths, by_basename, frame_index)
        if target:
            resolved[ref] = target
        else:
            unresolved.append(ref)
    ascii_strings = re.findall(rb"[ -~]{4,}", data)
    names = [s.decode("latin-1") for s in ascii_strings if b"CC" in s or b"DN" in s or b"Node" in s or b"Layer" in s]
    return {
        "parse_status": "header_ok" if data[:4] == b"ibcc" else "bad_magic",
        "magic": data[:4].decode("latin-1", errors="replace"),
        "size": len(data),
        "reference_count": len(raw_refs),
        "references": raw_refs,
        "resolved": resolved,
        "unresolved": unresolved,
        "node_type_hints": sorted(set(names))[:200],
    }


def lua_index(lua_root: Path, asset_paths: set[str], by_basename: dict[str, list[str]], frame_index: dict[str, list[str]]) -> tuple[list[dict], list[dict]]:
    modules = []
    refs = []
    for path in sorted(lua_root.rglob("*.lua")):
        text = text_read(path)
        rel = path.relative_to(lua_root).as_posix()
        category = rel.split("/")[0] if "/" in rel else "global"
        requires = sorted(set(re.findall(r"\brequire\s*\(\s*[\"']([^\"']+)", text)))
        functions = sorted(set(re.findall(r"\bfunction\s+([A-Za-z0-9_:.]+)", text)))
        asset_tokens = sorted(set(m.group("token") for m in ASSET_RE.finditer(text)))
        urls = sorted(set(URL_RE.findall(text)))
        resolved = {}
        unresolved = []
        for token in asset_tokens:
            target = resolve_ref(token, asset_paths, by_basename, frame_index)
            if target:
                resolved[token] = target
            elif any(x in token.lower() for x in (".ccbi", ".plist", ".xml", ".png", ".jpg", ".mp3", "ani/", "cocouinew/", "equipitems/")):
                unresolved.append(token)
        module = {
            "path": rel,
            "category": category,
            "bytes": path.stat().st_size,
            "requires": requires,
            "function_count": len(functions),
            "functions": functions,
            "asset_token_count": len(asset_tokens),
            "asset_tokens": asset_tokens,
            "resolved_assets": resolved,
            "unresolved_assets": unresolved,
            "urls": urls,
        }
        modules.append(module)
        for token, target in resolved.items():
            refs.append({"lua": rel, "token": token, "asset": target})
    return modules, refs


def java_index(source_root: Path, dump_manifest: Path | None) -> dict:
    files = []
    for path in sorted(source_root.rglob("*.java")):
        rel = path.relative_to(source_root).as_posix()
        text = text_read(path, 500_000)
        m = re.search(r"\b(class|interface|enum)\s+([A-Za-z0-9_$]+)", text)
        package = re.search(r"^\s*package\s+([^;]+);", text, re.M)
        files.append({
            "path": rel,
            "bytes": path.stat().st_size,
            "package": package.group(1) if package else None,
            "declared_type": m.group(2) if m else None,
            "method_count": len(re.findall(r"\b(?:public|private|protected|static|final|synchronized|native|abstract|void|int|boolean|String|Object)\s+[A-Za-z_$][\w$]*\s*\(", text)),
            "native_calls": sorted(set(re.findall(r"nativeCall(?:Java|CFunc)\s*\(\s*[\"']([^\"']+)", text))),
        })
    errors = []
    if dump_manifest and dump_manifest.exists():
        try:
            raw = json.loads(dump_manifest.read_text())
            errors = [x for x in raw.get("manifest", []) if x.get("error")]
        except Exception as exc:
            errors = [{"error": str(exc)}]
    return {"source_file_count": len(files), "decompile_errors": errors, "files": files}


def native_index(native_root: Path) -> dict:
    libs = []
    for path in sorted(native_root.glob("*.so")):
        record = {"path": str(path), "bytes": path.stat().st_size, "sha256": sha256(path)}
        for command, key in ((["file", str(path)], "file"), (["readelf", "-h", str(path)], "elf_header"), (["readelf", "-S", str(path)], "sections"), (["nm", "-C", "-D", str(path)], "dynamic_symbols"), (["nm", "-C", str(path)], "symbols")):
            try:
                output = subprocess.run(command, capture_output=True, text=True, timeout=60, check=False)
                record[key] = output.stdout[-2_000_000:] if key in ("symbols", "dynamic_symbols") else output.stdout
            except Exception as exc:
                record[key + "_error"] = str(exc)
        libs.append(record)
    strings = native_root / "strings.txt"
    symbol_lines = []
    if strings.exists():
        for line in strings.read_text(errors="replace").splitlines():
            if any(term in line for term in ("DND", "NetSocket", "HttpConnection", "Protocol", "decodeLua", "DeCrypt", "encryptTo", "CCB", "tolua", "JNI")):
                symbol_lines.append(line)
    return {"libraries": libs, "key_strings": sorted(set(symbol_lines))}


def group_bundles(records: list[dict], kind: str) -> list[dict]:
    grouped = defaultdict(list)
    marker = f"assets/ppyzres/ani/{kind}/"
    for record in records:
        path = record["path"]
        if not path.startswith(marker):
            continue
        name = Path(path).name
        if name.endswith("_alpha_mask.png"):
            stem = name[:-len("_alpha_mask.png")]
        else:
            stem = Path(name).stem
        grouped[stem].append(record)
    output = []
    for stem, items in sorted(grouped.items()):
        files = {Path(x["path"]).suffix.lower(): x["path"] for x in items}
        output.append({
            "id": stem,
            "kind": kind,
            "file_count": len(items),
            "files": files,
            "paths": sorted(x["path"] for x in items),
            "complete_bundle": all(x in files for x in (".jpg", ".plist", ".xml")) and any(p.endswith("_alpha_mask.png") for p in files.values()),
        })
    return output


def write_reports(root: Path, manifest: dict, assets: list[dict], lua_modules: list[dict], lua_refs: list[dict], java: dict, native: dict, ccbi: list[dict], bundles: dict) -> None:
    reports = root / "reports"
    reports.mkdir(parents=True, exist_ok=True)
    ext_counts = Counter(a["type"] for a in assets)
    category_counts = Counter(a["category"] for a in assets)
    unresolved_ccbi = sum(len(x["unresolved"]) for x in ccbi)
    resolved_ccbi = sum(len(x["resolved"]) for x in ccbi)
    report = f"""# Bùm Chíu static reverse report

## Evidence

- APK `{manifest.get('apk')}`
- APK SHA-256 `{manifest.get('apk_sha256')}`
- ZIP entries `{manifest.get('entry_count')}`
- Uncompressed bytes `{manifest.get('total_uncompressed_bytes')}`
- Package `com.vtcmobile.genkihero`
- Version `1.0.0`, version code `7`

## Coverage

- Java source files dumped `{java.get('source_file_count')}`
- Lua modules indexed `{len(lua_modules)}`
- Lua to asset references `{len(lua_refs)}`
- Asset files indexed `{len(assets)}`
- CCBI files indexed `{len(ccbi)}`
- CCBI dependency references resolved `{resolved_ccbi}`
- CCBI dependency references unresolved `{unresolved_ccbi}`
- Native libraries indexed `{len(native.get('libraries', []))}`

## Architecture

The APK uses Android Java as a Cocos2d-x bridge. Gameplay, UI, protocol and
asset loading are distributed across decoded Lua and `libcocos2dcpp.so`.
The Java entry point is `com.wsg.dnd.dnd`.

## Static-analysis limits

This report was generated without executing the APK and without contacting
application servers. Decompiler output is an approximation. Native C++ source
cannot be restored exactly from the compiled ARM libraries. Dynamic Lua paths,
reflection and server-provided identifiers can remain unresolved.
"""
    (reports / "report.md").write_text(report)
    (reports / "limitations.md").write_text("""# Static-analysis limitations

- No APK execution or network request was performed.
- Java source is JADX output and may omit compiler or synthetic details.
- Native reconstruction is pseudo-C/C++ based on ELF, symbols, strings and ARM disassembly.
- Lua paths assembled from server data are marked dynamic or unresolved.
- CCBI fields outside the lightweight dependency parser remain raw binary evidence.
- `apktool` was unavailable, so Android resource XML is taken from REA and the unpacked ZIP.
""")
    (reports / "architecture.md").write_text("""# Architecture

1. Android launcher `com.wsg.dnd.dnd` loads `cocos2dcpp`.
2. Cocos2d-x invokes the native application and Lua runtime.
3. Lua modules implement UI, battle, protocol, data and network flows.
4. Native code provides JNI, Cocos rendering, socket/HTTP, serialization and Lua loading.
5. Asset groups contain sprite atlases, XML animation, CCBI effects, UI scenes, maps and audio.
""")
    native_symbols = root / "source/native/native-symbols.json"
    native_symbol_count = json.loads(native_symbols.read_text()).get("count", 0) if native_symbols.exists() else 0
    (reports / "source-index.md").write_text(f"# Source index\n\n- Java source files {java['source_file_count']}\n- Java decompile errors {len(java.get('decompile_errors', []))}\n- Java source `analysis/source/java/`\n- Native recovery `analysis/source/native/native_recovered.cpp`\n- Native symbol manifest `analysis/source/native/native-symbols.json`\n- Native evidence `analysis/native/disassembly.txt`\n")
    (reports / "lua-index.md").write_text(f"# Lua index\n\n- Decoded modules {len(lua_modules)}\n- Lua asset references {len(lua_refs)}\n- Decoded source `analysis/lua-decoded/`\n- Module index `analysis/lua-index.json`\n")
    (reports / "characters.md").write_text("# Characters, heroes and pets\n\n" + json.dumps({k: {"count": len(v), "complete": sum(1 for x in v if x["complete_bundle"])} for k, v in bundles.items()}, ensure_ascii=False, indent=2) + "\n")
    (reports / "effects.md").write_text(f"# Effects\n\nCCBI files `{len(ccbi)}`. Resolved dependency references `{resolved_ccbi}`. Unresolved references `{unresolved_ccbi}`.\n")
    (reports / "assets.md").write_text("# Asset inventory\n\n## By type\n\n" + "\n".join(f"- `{k}` {v}" for k, v in sorted(ext_counts.items())) + "\n\n## By category\n\n" + "\n".join(f"- `{k}` {v}" for k, v in sorted(category_counts.items())) + "\n")
    (reports / "native.md").write_text(f"""# Native analysis

- Native libraries {len(native.get('libraries', []))}
- Recovered symbol/function labels {native_symbol_count}
- ARM libraries `analysis/native/libcocos2dcpp.arm.so` and `analysis/native/libcocos2dcpp.armv7.so`
- Shared disassembly `analysis/native/disassembly.txt`
- Recovered source bundle `analysis/source/native/native_recovered.cpp`
- Lua container decoder is reconstructed in the source bundle.
- Other functions are emitted as address-preserving evidence stubs because the APK contains compiled ARM code rather than original C++ source.

Key native names include `DNDConnectCenter`, `HttpConnection`, `ProtocolReader`, `ProtocolWriter`, `DNDUtil`, `decodeLua`, `DNDScene*`, `DNDSprite` and CCB loader symbols.
""")
    (reports / "endpoints.md").write_text("# Endpoints\n\nURLs and endpoint strings extracted from Java and Lua are recorded in `lua-index.json` and `source-index.json`. No endpoint was contacted.\n")
    (reports / "security.md").write_text("# Security observations\n\nHardcoded SDK identifiers, API constants, permissions and crash-report paths are preserved in local source evidence. Values are omitted from the final chat response. Rotate any credential that belongs to an owned production service.\n")


def main() -> int:
    ap = argparse.ArgumentParser()
    ap.add_argument("--root", type=Path, default=Path("analysis"))
    args = ap.parse_args()
    root = args.root.resolve()
    unpacked = root / "apk-unpacked"
    asset_root = unpacked / "assets" / "ppyzres"
    manifest = json.loads((root / "apk-manifest.json").read_text())
    manifest_by_path = {x["path"]: x for x in manifest["entries"] if not x.get("directory")}
    paths = set(manifest_by_path)
    by_basename = defaultdict(list)
    for p in paths:
        by_basename[Path(p).name].append(p)

    assets = []
    for path_text, record in sorted(manifest_by_path.items()):
        if not path_text.startswith("assets/ppyzres/"):
            continue
        path = unpacked / path_text
        suffix = path.suffix.lower()
        typ = EXTENSIONS.get(suffix, "other")
        item = {
            "path": path_text,
            "relative": path_text[len("assets/ppyzres/"):],
            "type": typ,
            "size": record["size"],
            "compressed_size": record["compressed_size"],
            "sha256": record["sha256"],
            "category": path_text[len("assets/ppyzres/"):].split("/", 1)[0],
        }
        if typ in ("png", "jpg"):
            item["width"], item["height"] = image_dimensions(path)
        elif typ == "xml":
            item["xml"] = parse_xml(path)
        elif typ == "plist":
            item["plist"] = parse_plist(path)
        assets.append(item)
    (root / "asset-catalog.json").write_text(json.dumps({"count": len(assets), "assets": assets}, ensure_ascii=False, indent=2) + "\n")

    frame_index: dict[str, list[str]] = defaultdict(list)
    for item in assets:
        if item["type"] == "plist":
            for frame_name in item.get("plist", {}).get("frame_names", []):
                frame_index[frame_name].append(item["path"])
    (root / "plist-frame-index.json").write_text(json.dumps(frame_index, ensure_ascii=False, indent=2) + "\n")

    ccbi = []
    for item in assets:
        if item["type"] == "ccbi":
            result = {"path": item["path"], **parse_ccbi(unpacked / item["path"], paths, by_basename, frame_index)}
            ccbi.append(result)
    (root / "effect-catalog.json").write_text(json.dumps({"count": len(ccbi), "effects": ccbi}, ensure_ascii=False, indent=2) + "\n")

    lua_modules, lua_refs = lua_index(root / "lua-decoded", paths, by_basename, frame_index)
    (root / "lua-index.json").write_text(json.dumps({"module_count": len(lua_modules), "asset_ref_count": len(lua_refs), "modules": lua_modules, "asset_refs": lua_refs}, ensure_ascii=False, indent=2) + "\n")

    java = java_index(root / "source" / "java", root / "source-java-manifest.json")
    (root / "source-index.json").write_text(json.dumps(java, ensure_ascii=False, indent=2) + "\n")
    native = native_index(root / "native")
    (root / "native-index.json").write_text(json.dumps(native, ensure_ascii=False, indent=2) + "\n")

    bundles = {kind: group_bundles(assets, kind) for kind in ("character", "hero", "pet")}
    (root / "character-catalog.json").write_text(json.dumps(bundles, ensure_ascii=False, indent=2) + "\n")
    write_reports(root, manifest, assets, lua_modules, lua_refs, java, native, ccbi, bundles)
    print(json.dumps({
        "assets": len(assets),
        "ccbi": len(ccbi),
        "lua_modules": len(lua_modules),
        "lua_refs": len(lua_refs),
        "java_sources": java["source_file_count"],
        "native_libraries": len(native["libraries"]),
        "reports": str(root / "reports"),
    }, indent=2))
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
