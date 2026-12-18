#!/usr/bin/env python3
from __future__ import annotations

import html
import json
import re
from collections import Counter
from pathlib import Path
from urllib.parse import quote


URL_RE = re.compile(r"https?://[^\"'\s<>]+", re.I)
PATH_RE = re.compile(r"/(?:appconfig|accountapi|billingapi|facebookads|oauth)/[^\"'\s<>),]+", re.I)


def read_json(path: Path):
    return json.loads(path.read_text())


def main() -> int:
    root = Path("analysis")
    reports = root / "reports"
    reports.mkdir(exist_ok=True)
    manifest = read_json(root / "apk-manifest.json")
    assets_data = read_json(root / "asset-catalog.json")
    effects = read_json(root / "effect-catalog.json")["effects"]
    bundles = read_json(root / "character-catalog.json")
    lua = read_json(root / "lua-index.json")
    source = read_json(root / "source-index.json")
    native = read_json(root / "native-index.json")
    asset_by_path = {x["path"]: x for x in assets_data["assets"]}

    def xml_metrics(path: str) -> dict:
        item = asset_by_path.get(path, {})
        tags = item.get("xml", {}).get("tag_counts", {})
        attrs = item.get("xml", {}).get("attributes", {})
        return {
            "clips": tags.get("mov", 0),
            "frames": tags.get("f", 0),
            "bones": tags.get("bone", 0) + tags.get("b", 0),
            "subtextures": tags.get("SubTexture", 0),
            "frame_rates": attrs.get("frameRate", []),
            "parse_status": item.get("xml", {}).get("parse_status"),
        }

    logical = {}
    for kind, records in bundles.items():
        enriched = []
        totals = Counter()
        frame_rates = Counter()
        for record in records:
            metrics = Counter()
            rates = []
            for path in record["paths"]:
                if path.endswith(".xml"):
                    m = xml_metrics(path)
                    metrics.update({k: v for k, v in m.items() if isinstance(v, int)})
                    rates.extend(m["frame_rates"])
            for key, value in metrics.items():
                totals[key] += value
            for rate in rates:
                frame_rates[str(rate)] += 1
            enriched.append({**record, "animation_metrics": dict(metrics), "frame_rates": sorted(set(rates))})
        logical[kind] = {
            "count": len(enriched),
            "xml_bundles": sum(1 for x in enriched if any(p.endswith(".xml") for p in x["paths"])),
            "complete_bundles": sum(1 for x in enriched if x["complete_bundle"]),
            "totals": dict(totals),
            "frame_rate_file_counts": dict(frame_rates),
            "bundles": enriched,
        }
    (root / "characters.json").write_text(json.dumps(logical, ensure_ascii=False, indent=2) + "\n")

    effect_tags = Counter()
    for effect in effects:
        data_path = root / "apk-unpacked" / effect["path"]
        try:
            raw = data_path.read_bytes()
            for tag in (b"CCSprite", b"CCParticleSystemQuad", b"CCNode", b"CCLayer", b"DNDCcbiLayer"):
                if tag in raw:
                    effect_tags[tag.decode()] += 1
        except OSError:
            pass
    ccbi_ref_count = sum(len(x.get("references", [])) for x in effects)
    ccbi_resolved = sum(len(x.get("resolved", {})) for x in effects)
    ccbi_unresolved = sorted(set(r for x in effects for r in x.get("unresolved", [])))
    (root / "effects.json").write_text(json.dumps({
        "count": len(effects),
        "magic_ok": sum(1 for x in effects if x.get("magic") == "ibcc"),
        "reference_count": ccbi_ref_count,
        "resolved_reference_count": ccbi_resolved,
        "unresolved_reference_count": sum(len(x.get("unresolved", [])) for x in effects),
        "unique_unresolved": ccbi_unresolved,
        "tag_counts": dict(effect_tags),
        "effects": effects,
    }, ensure_ascii=False, indent=2) + "\n")

    java_urls = []
    api_paths = []
    for path in (root / "source" / "java").rglob("*.java"):
        text = path.read_text(errors="replace")
        java_urls.extend(URL_RE.findall(text))
        api_paths.extend(PATH_RE.findall(text))
    lua_urls = [u for module in lua["modules"] for u in module.get("urls", [])]
    for module in lua["modules"]:
        for token in module.get("asset_tokens", []):
            if token.startswith(("/appconfig/", "/accountapi/", "/billingapi/", "/facebookads/", "/oauth/")):
                api_paths.append(token)
    native_strings = native.get("key_strings", [])
    native_urls = [u for line in native_strings for u in URL_RE.findall(line)]
    all_urls = sorted(set(java_urls + lua_urls + native_urls))
    domains = Counter()
    for url in all_urls:
        domains[re.sub(r"^https?://", "", url).split("/", 1)[0]] += 1
    endpoint_text = "## URL count by host\n\n" + "\n".join(f"- `{host}` {count}" for host, count in sorted(domains.items())) + "\n\n## URL literals\n\n" + "\n".join(all_urls) + "\n\n## API path literals\n\n" + "\n".join(sorted(set(api_paths)))
    source["urls"] = sorted(set(java_urls))
    source["source_file_count"] = len(list((root / "source" / "java").rglob("*.java")))
    (root / "source-index.json").write_text(json.dumps(source, ensure_ascii=False, indent=2) + "\n")

    server_profiles = []
    profile_path = root / "lua-decoded/assets/ppyzres/script/lua/data/view_c_s_i.lua"
    if profile_path.exists():
        profile_text = profile_path.read_text(errors="replace")
        for block in re.findall(r"view_c_s_i\[\d+\]=\{(.*?)\n\}", profile_text, re.S):
            fields = dict(re.findall(r"(id|ip|port|area|down_url|down_id|down_ver|channel_id|dis_ver|backup_host)=\"?([^,\n}\"]+)", block))
            server_profiles.append(fields)
    (root / "server-profiles.json").write_text(json.dumps(server_profiles, ensure_ascii=False, indent=2) + "\n")

    audio = [x for x in assets_data["assets"] if x["type"] in ("mp3", "ttf", "fnt")]
    by_category = Counter(x["category"] for x in assets_data["assets"])
    reports.joinpath("assets.md").write_text("""# Asset inventory

The unpacked source is under `analysis/apk-unpacked/`. Structured records are
in `analysis/asset-catalog.json`.

## Counts by category

""" + "\n".join(f"- `{k}` {v}" for k, v in sorted(by_category.items())) + "\n\n## Audio and font files\n\n" + "\n".join(f"- `{x['path']}` {x['size']} bytes" for x in audio) + "\n")

    reports.joinpath("characters.md").write_text("# Characters, heroes and pets\n\n" + "\n\n".join(
        f"## {kind}\n\n- Logical bundles {data['count']}\n- Bundles with XML animation {data['xml_bundles']}\n- Complete bundles {data['complete_bundles']}\n- XML clips {data['totals'].get('clips', 0)}\n- XML frames {data['totals'].get('frames', 0)}\n- Bones {data['totals'].get('bones', 0)}\n- SubTexture entries {data['totals'].get('subtextures', 0)}\n- Frame-rate distribution {data['frame_rate_file_counts']}"
        for kind, data in logical.items()
    ) + "\n")
    reports.joinpath("effects.md").write_text(f"""# Effects

- CCBI files {len(effects)}
- Valid `ibcc` headers {sum(1 for x in effects if x.get('magic') == 'ibcc')}
- Dependency references {ccbi_ref_count}
- Resolved dependency references {ccbi_resolved}
- Unresolved dependency references {sum(len(x.get('unresolved', [])) for x in effects)}
- Unique unresolved references {len(ccbi_unresolved)}
- Node and particle tags {dict(effect_tags)}

The complete effect records are in `analysis/effects.json`. CCBI source files
are under `analysis/apk-unpacked/assets/ppyzres/ani/effect/`.
""")
    profile_lines = "\n".join(f"- `{p.get('area')}` {p.get('ip')}:{p.get('port')} download `{p.get('down_url')}` channel `{p.get('channel_id')}`" for p in server_profiles)
    reports.joinpath("endpoints.md").write_text("# Endpoint and URL inventory\n\nNo endpoint was contacted. URLs are extracted from Java, Lua and native string evidence.\n\n## Server profiles from Lua\n\n" + profile_lines + "\n\n" + endpoint_text + "\n")
    reports.joinpath("security.md").write_text("""# Security observations

Local evidence contains SDK identifiers, API constants, a crash report path,
tracking identifiers, payment URL templates, device identifiers and custom
Lua/crash encryption logic. Exact values remain in local source and native
evidence. They are intentionally omitted from the final chat response.

Relevant evidence paths include `analysis/source/java/`, `analysis/lua-decoded/`,
`analysis/native/strings.txt`, `analysis/native/disassembly.txt` and
`analysis/source/native/native_recovered.cpp`.
""")

    def make_gallery(title: str, rows: list[dict], output: Path) -> None:
        body = ["<!doctype html><meta charset='utf-8'>", f"<title>{html.escape(title)}</title>", f"<h1>{html.escape(title)}</h1>", f"<p>{len(rows)} records</p>", "<table border='1' cellspacing='0' cellpadding='4'><tr><th>Path</th><th>Type</th><th>Size</th><th>Dimensions</th></tr>"]
        for row in rows:
            p = row["path"]
            href = "../apk-unpacked/" + quote(p, safe="/()_-")
            dim = ""
            if row.get("width") and row.get("height"):
                dim = f"{row['width']}×{row['height']}"
            body.append(f"<tr><td><a href='{href}'>{html.escape(p)}</a></td><td>{html.escape(row['type'])}</td><td>{row['size']}</td><td>{dim}</td></tr>")
        body.append("</table>")
        output.write_text("\n".join(body) + "\n")

    make_gallery("Characters, heroes and pets", [x for x in assets_data["assets"] if x["category"] == "ani" and x["type"] in ("jpg", "png", "xml", "plist")], reports / "character-gallery.html")
    make_gallery("Effects and CCBI dependencies", [x for x in assets_data["assets"] if x["path"].startswith("assets/ppyzres/ani/effect/")], reports / "effect-gallery.html")
    make_gallery("All extracted assets", assets_data["assets"], reports / "asset-gallery.html")

    (root / "analysis-summary.json").write_text(json.dumps({
        "apk_entries": manifest["entry_count"],
        "asset_entries": assets_data["count"],
        "java_sources": source["source_file_count"],
        "lua_modules": lua["module_count"],
        "ccbi": len(effects),
        "ccbi_magic_ok": sum(1 for x in effects if x.get("magic") == "ibcc"),
        "ccbi_refs": ccbi_ref_count,
        "ccbi_resolved": ccbi_resolved,
        "ccbi_unique_unresolved": ccbi_unresolved,
        "logical_bundles": {k: {"count": v["count"], "complete": v["complete_bundles"]} for k, v in logical.items()},
        "native_libraries": len(native.get("libraries", [])),
    }, ensure_ascii=False, indent=2) + "\n")
    print(json.dumps({"endpoints": len(all_urls), "galleries": 3, "reports": str(reports)}, indent=2))
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
