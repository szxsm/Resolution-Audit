#!/usr/bin/env python3
"""Build a dependency-ordered plan for one original Lean module.

This is an audit-tool extension of tests/order.py.  It does not modify any
original source.  It reads the already computed manifests, verifies every
source file in the transitive import closure against its recorded SHA-256,
and writes a plan that scripts/module.sh can execute incrementally.
"""
from pathlib import Path as P
import argparse
import graphlib
import hashlib
import json
import re

ROOT = P(__file__).resolve().parent.parent
SRC = ROOT / "source"
RES = SRC / "Resolution"
DEPS = SRC / "dependencies"
OUT = ROOT / "workspace" / "pilot"

_EXTERNAL_OK = ("Lean", "Init", "Std", "Lake")


def die(msg):
    raise SystemExit("ERROR: " + msg)


def load_modules():
    modules = {}
    source_manifest = json.loads((ROOT / "audit/source_manifest.json").read_text())
    for key, meta in source_manifest.items():
        if not key.endswith(".lean") or not key.startswith("Resolution/"):
            continue
        rel = P(key).relative_to("Resolution").with_suffix("")
        mod = ".".join(rel.parts)
        modules[mod] = {
            "module": mod,
            "path": str(rel),
            "root": "original",
            "package": "Resolution",
            "sha256": meta["sha256"],
        }
    dep_manifest = json.loads((ROOT / "audit/dependency_manifest.json").read_text())
    for key, sha in dep_manifest["files"].items():
        if not key.endswith(".lean"):
            continue
        parts = P(key).parts
        if len(parts) < 2:
            continue
        rel = P(*parts[1:]).with_suffix("")
        mod = ".".join(rel.parts)
        if rel.parts and rel.parts[-1] in ("lakefile", "docs"):
            # Package build files are not importable library modules.
            continue
        if mod in modules:
            die("module name collision: " + mod)
        modules[mod] = {
            "module": mod,
            "path": str(rel),
            "root": "dependency",
            "package": parts[0],
            "sha256": sha,
        }
    return modules


def parse_imports(path):
    """Return imports from a Lean file, ignoring comments and docstrings."""
    text = path.read_text(encoding="utf-8")
    found = []
    depth = 0
    for line in text.splitlines():
        buf = ""
        for token in re.split(r"(/-|-/|--)", line):
            if token == "/-":
                depth += 1
            elif token == "-/" and depth:
                depth -= 1
            elif not depth:
                if token == "--":
                    break
                buf += token
        buf = buf.strip()
        if not buf or buf in ("module", "prelude"):
            continue
        m = re.fullmatch(r"(?:(?:public|meta|private)\s+)*import\s+(?:all\s+)?(.+)", buf)
        if not m:
            # Imports may be followed by declarations; stop scanning after the
            # import header, as in tests/order.py.
            break
        found.extend(m.group(1).split())
    return found


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("target", help="fully-qualified original module name")
    ap.add_argument("--out", default="audit/module_order.json")
    ap.add_argument("--decl", action="append", default=[],
                    help="fully-qualified declaration to check and print axioms for")
    args = ap.parse_args()

    modules = load_modules()
    if args.target not in modules:
        die("unknown target module: " + args.target)
    if modules[args.target]["root"] != "original":
        die("target must be an original module, not a dependency")

    imports = {}
    digests = {}
    for mod, meta in modules.items():
        if meta["root"] == "original":
            p = RES / (meta["path"] + ".lean")
        else:
            p = DEPS / meta["package"] / (meta["path"] + ".lean")
        b = p.read_bytes()
        actual = hashlib.sha256(b).hexdigest()
        if actual != meta["sha256"]:
            die(f"source hash mismatch: {p}")
        digests[mod] = actual
        imports[mod] = parse_imports(p)

    # Closure, restricted to source modules.  Toolchain modules are external.
    closure = set()
    external = set()
    todo = [args.target]
    while todo:
        mod = todo.pop()
        if mod in closure:
            continue
        closure.add(mod)
        for imp in imports.get(mod, []):
            if imp in modules:
                todo.append(imp)
            elif imp.split(".")[0] not in _EXTERNAL_OK:
                external.add(imp)

    edges = {m: sorted(set(imports[m]) & closure) for m in closure}
    try:
        order = list(graphlib.TopologicalSorter(edges).static_order())
    except graphlib.CycleError as exc:
        die("import cycle: " + repr(exc))

    # TopologicalSorter emits dependencies before dependants; keep that order.
    rows = []
    for mod in order:
        meta = dict(modules[mod])
        meta["imports"] = edges[mod]
        meta["cached"] = (OUT / (meta["path"] + ".olean.ok")).is_file()
        rows.append(meta)

    plan = {
        "schema_version": 1,
        "target": args.target,
        "declarations": args.decl,
        "external_unknown": sorted(external),
        "modules": rows,
    }
    out = ROOT / args.out
    tmp = out.with_suffix(out.suffix + ".tmp")
    tmp.write_text(json.dumps(plan, indent=1, ensure_ascii=False) + "\n",
                   encoding="utf-8")
    tmp.replace(out)

    cached = sum(1 for r in rows if r["cached"])
    print(f"target={args.target}")
    print(f"modules={len(rows)} cached={cached} missing={len(rows)-cached}")
    print(f"external_unknown={len(external)}")
    if external:
        print("unknown:", sorted(external)[:25])
    print("plan=" + str(out.relative_to(ROOT)))


if __name__ == "__main__":
    main()
