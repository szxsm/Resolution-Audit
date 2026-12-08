set -euo pipefail
cd "$(dirname "$0")/.."
module=${1:-Desingularization.Main}
fresh=${2:-0}
exec 9>state/pilot.lock
flock -n 9 || { echo "build/check owns state/pilot.lock" >&2; exit 75; }
id=kernel-$(date -u +%Y%m%dT%H%M%SZ)
d=$PWD/logs/$id
mkdir -p "$d/root"
printf '%s\n' "$module" >"$d/module"
gcc -shared -fPIC tests/guard_checker.c -o "$d/guard.so" -l:libseccomp.so.2
started=$(date -u -Iseconds)
set +e
systemd-run --user --wait --pipe --collect --working-directory="$PWD" \
  -p MemoryMax=16G -p TasksMax=128 -p CPUQuota=400% \
  /usr/bin/env -i PATH=/usr/sbin:/usr/bin:/bin LC_ALL=C \
  unshare --user --map-root-user --mount --propagation private --net --ipc --uts --pid --fork --kill-child --mount-proc \
  bash scripts/inside_checker.sh "$d/root" "$HOME/.elan/toolchains/leanprover--lean4---v4.33.1" \
  "$PWD/workspace/pilot" "$d/module" "$fresh" \
  >"$d/stdout.log" 2>"$d/stderr.log"
rc=$?
set -e
finished=$(date -u -Iseconds)
echo "$rc" >"$d/exit_code"
python3 - "$d" "$module" "$fresh" "$rc" "$started" "$finished" <<'PY'
import json, sys
from pathlib import Path as P
d=P(sys.argv[1]); module=sys.argv[2]; fresh=sys.argv[3]; rc=int(sys.argv[4]); started=sys.argv[5]; finished=sys.argv[6]
state={
 'schema_version':1,'task_id':'T08.kernel','run_id':d.name,'state':'PASS' if rc==0 else 'FAIL',
 'module':module,'fresh':fresh=='1','exit_code':rc,'started_at_utc':started,
 'finished_at_utc':finished,'command_argv':['bash','scripts/check_kernel.sh',module,fresh],
 'evidence_paths':[str(d)],'tool':'leanchecker (Lean 4.33.1 bundled)',
}
q=P('state/kernel.json.tmp');q.write_text(json.dumps(state,indent=1));q.replace('state/kernel.json')
line=f"{finished} {d.name} kernel {state['state']} rc={rc} module={module} fresh={state['fresh']}. See {d}/stdout.log and state/kernel.json."
for p in ('STATUS.md','HANDOFF.md'):
    with open(p,'a',encoding='utf-8') as f: f.write('\n'+line+'\n')
print(line)
PY
exit "$rc"
