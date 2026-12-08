#!/bin/bash
set -u
cd <repo> || exit 1
d=$(ls -dt logs/module* | head -1)
echo "RUN $d"
echo "===LEVELS==="
grep -n 'LEVEL' "$d/stdout.log" | tail -15 || true
echo "===ERRORS==="
grep -nE 'error|FAIL|rc=' "$d/stdout.log" | tail -30 || true
echo "===COUNTS==="
echo "START $(grep -c '^START' "$d/stdout.log")"
echo "DONE $(grep -c '^DONE' "$d/stdout.log")"
echo "FAIL $(grep -c '^FAIL' "$d/stdout.log")"
echo "OKCOUNT $(find workspace/pilot -name '*.olean.ok' | wc -l)"
