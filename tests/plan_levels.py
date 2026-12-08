#!/usr/bin/env python3
"""Split a module plan into dependency levels for parallel compilation.

All modules already present as valid ``.olean.ok`` are treated as level 0
(immediately available).  A missing module gets level 1 + the maximum level
of its missing dependencies, so every level can be compiled concurrently.
"""
from pathlib import Path as P
import json
import shutil
import sys

ROOT = P(__file__).resolve().parent.parent
PLAN = ROOT / "audit/module_order.json"
OUTDIR = ROOT / "audit/module_levels"


def main():
    plan = json.loads(PLAN.read_text())
    mods = plan["modules"]
    level = {}
    for m in mods:
        name = m["module"]
        if m["cached"]:
            level[name] = 0
            continue
        dep_level = 0
        for dep in m["imports"]:
            if dep in level:
                dep_level = max(dep_level, level[dep])
        level[name] = dep_level + 1

    if OUTDIR.exists():
        shutil.rmtree(OUTDIR)
    OUTDIR.mkdir(parents=True)
    groups = {}
    for m in mods:
        if m["cached"]:
            continue
        groups.setdefault(level[m["module"]], []).append(m)

    for lv in sorted(groups):
        path = OUTDIR / f"level-{lv:05d}.tsv"
        with open(path, "w", encoding="utf-8") as f:
            for m in groups[lv]:
                fields = [m["root"], m["package"], m["path"], m["sha256"],
                          "1" if m["module"] == plan["target"] else "0"]
                assert all("\t" not in x and "\n" not in x for x in fields)
                f.write("\t".join(fields) + "\n")

    summary = {
        "target": plan["target"],
        "missing": sum(len(v) for v in groups.values()),
        "levels": len(groups),
        "max_level": max(groups) if groups else 0,
        "per_level": {str(k): len(v) for k, v in sorted(groups.items())},
    }
    (ROOT / "audit/module_levels.json").write_text(
        json.dumps(summary, indent=1) + "\n", encoding="utf-8")
    print(json.dumps({k: summary[k] for k in ("target", "missing", "levels", "max_level")}))
    print("per_level", summary["per_level"])


if __name__ == "__main__":
    sys.exit(main())
