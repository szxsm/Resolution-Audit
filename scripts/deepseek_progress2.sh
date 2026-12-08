#!/bin/bash
set -u
cd <repo> || exit 1
d=$(ls -dt logs/module* | head -1)
echo "RUN $d"
tail -10 "$d/stdout.log"
echo "OK_COUNT $(find workspace/pilot -name '*.olean.ok' | wc -l)"
echo "STATE"
if test -s state/module.json; then
  python3 - <<'PY'
import json, os
s=json.load(open('state/module.json'))
print({k:s.get(k) for k in ('run_id','state','parallel','target','total_modules','cached','missing','exit_code','disallowed_axioms')})
PY
fi
echo "LEAN_PROCS"
ps -eo pid,etimes,pcpu,args | grep '/tool/bin/lean' | grep -v grep || true
echo "LEVEL"
grep '^LEVEL ' "$d/stdout.log" | tail -1 || true
