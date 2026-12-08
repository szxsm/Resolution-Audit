set -euo pipefail
cd "$(dirname "$0")/.."

usage(){ echo "usage: bash scripts/module_parallel.sh MODULE [--decl NAME]... [--decl-file FILE]" >&2; exit 2; }
test "$#" -ge 1 || usage
target=$1; shift
decls=()
while test "$#" -gt 0; do
  case "$1" in
    --decl) test "$#" -ge 2 || usage; decls+=("$2"); shift 2 ;;
    --decl-file) test "$#" -ge 2 || usage; mapfile -t extra < "$2"; decls+=("${extra[@]}"); shift 2 ;;
    *) usage ;;
  esac
done

exec 9>state/pilot.lock
flock -n 9 || { echo "another build owns state/pilot.lock" >&2; exit 75; }

id=modulep-$(date -u +%Y%m%dT%H%M%SZ)
d=$PWD/logs/$id
mkdir -p "$d/root"
echo "$id" >state/module.latest
printf '%s\n' "${decls[@]}" >"$d/declarations"
git rev-parse HEAD >"$d/git" 2>/dev/null || echo unknown >"$d/git"
started=$(date -u -Iseconds)
{
  printf '%s\n' "$started"
  printf 'cwd=%s\n' "$PWD"
  printf 'target=%s\n' "$target"
  printf 'declarations=%s\n' "${decls[*]:-}"
  printf 'lean=leanprover/lean4:v4.33.1\n'
  printf 'jobs=6\n'
  printf 'cache=%s\n' "$PWD/workspace/pilot"
} >"$d/command.log"

echo "=== planning $target (parallel=6) ===" | tee "$d/plan.log"
plan_args=(tests/plan_module_v2.py "$target" --out audit/module_order.json)
for decl in "${decls[@]}"; do plan_args+=(--decl "$decl"); done
if ! python3 "${plan_args[@]}" >>"$d/plan.log" 2>&1; then
  cat "$d/plan.log" >&2
  echo "PLAN_FAIL $target" | tee -a STATUS.md HANDOFF.md
  exit 1
fi
if ! python3 tests/plan_levels.py >>"$d/plan.log" 2>&1; then
  cat "$d/plan.log" >&2
  echo "LEVEL_PLAN_FAIL $target" | tee -a STATUS.md HANDOFF.md
  exit 1
fi
cat "$d/plan.log"
mkdir -p "$d/levels"
shopt -s nullglob
level_files=(audit/module_levels/*.tsv)
if test "${#level_files[@]}" -gt 0; then
  cp "${level_files[@]}" "$d/levels/"
else
  : >"$d/levels/level-00000.tsv"
fi

python3 - "$d" <<'PY'
import hashlib, json, os, sys
from pathlib import Path as P
d = P(sys.argv[1]); plan = json.loads(P('audit/module_order.json').read_text())
rows = plan['modules']; target = plan['target']
(d/'target').write_text(target + '\n')
(d/'declarations').write_text('\n'.join(plan['declarations']) + ('\n' if plan['declarations'] else ''))
cached = sum(1 for m in rows if m['cached'])
now = __import__('datetime').datetime.now(__import__('datetime').UTC).isoformat()
state = {
    'schema_version': 1,
    'task_id': 'T04.module',
    'run_id': d.name,
    'state': 'RUNNING',
    'parallel': 6,
    'target': target,
    'started_at_utc': now,
    'updated_at_utc': now,
    'git': P(d/'git').read_text().strip() if (d/'git').exists() else 'unknown',
    'plan': 'audit/module_order.json',
    'total_modules': len(rows),
    'cached': cached,
    'missing': len(rows) - cached,
    'declarations': plan['declarations'],
    'command_argv': ['bash', 'scripts/module_parallel.sh', target],
    'cwd': os.getcwd(),
    'evidence_paths': [str(d)],
}
q = P('state/module.json.tmp'); q.write_text(json.dumps(state, indent=1)); q.replace('state/module.json')
PY

gcc -shared -fPIC tests/guard.c -o "$d/guard.so" -l:libseccomp.so.2

set +e
systemd-run --user --wait --pipe --collect --working-directory="$PWD" \
  -p MemoryMax=24G -p TasksMax=384 -p CPUQuota=600% \
  /usr/bin/env -i PATH=/usr/sbin:/usr/bin:/bin LC_ALL=C \
  unshare --user --map-root-user --mount --propagation private --net --ipc --uts --pid --fork --kill-child --mount-proc \
  bash scripts/inside_module_parallel.sh "$d/root" "$HOME/.elan/toolchains/leanprover--lean4---v4.33.1" \
  "$PWD/source" "$PWD/workspace/pilot" "$d/levels" "$d/target" "$d/declarations" \
  >"$d/stdout.log" 2>"$d/stderr.log"
rc=$?
set -e
echo "$rc" >"$d/exit_code"
finished=$(date -u -Iseconds)

python3 - "$d" "$rc" "$started" "$finished" <<'PY'
import json, re, sys
from pathlib import Path as P
d = P(sys.argv[1]); rc = int(sys.argv[2]); started = sys.argv[3]; finished = sys.argv[4]
state = json.loads(P('state/module.json').read_text())
text = (d/'stdout.log').read_text(errors='replace')
axioms = {}
for m in re.finditer(r"'([^']+)' depends on axioms: \[(.*?)\]", text, re.S):
    name = m.group(1).strip()
    vals = [x.strip() for x in re.split(r',|\n', m.group(2)) if x.strip()]
    axioms[name] = vals
for m in re.finditer(r"'([^']+)' does not depend on axioms", text):
    axioms.setdefault(m.group(1).strip(), [])
bad = sorted({a for vals in axioms.values() for a in vals if a not in ('propext', 'Classical.choice', 'Quot.sound')})
status = 'PASS' if rc == 0 and not bad else ('WARNING' if rc == 0 else 'FAIL')
state.update({
    'state': status,
    'exit_code': rc,
    'finished_at_utc': finished,
    'axioms': axioms,
    'disallowed_axioms': bad,
})
(d/'result.json').write_text(json.dumps({
    'run_id': d.name, 'target': state['target'], 'exit_code': rc,
    'state': status, 'started_at_utc': started, 'finished_at_utc': finished,
    'axioms': axioms, 'disallowed_axioms': bad,
    'evidence': [str(d/'stdout.log'), str(d/'stderr.log'), 'audit/module_order.json'],
}, indent=1))
q = P('state/module.json.tmp'); q.write_text(json.dumps(state, indent=1)); q.replace('state/module.json')
line = f"{finished} {d.name} {status} rc={rc} target={state['target']} modules={state['total_modules']} missing={state['missing']} parallel=6 axioms={len(axioms)} bad={bad}. See {d}/stdout.log and state/module.json."
for p in ('STATUS.md', 'HANDOFF.md'):
    with open(p, 'a', encoding='utf-8') as f:
        f.write('\n' + line + '\n')
print(line)
PY

echo "$finished $id exit=$rc see logs/$id; target=$target" >"$d/result.log"
exit "$rc"
