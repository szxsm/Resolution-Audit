set -eu
r=$1
tool=$2
src=$3
out=$4
levels=$5
target=$6
decls=$7

mount -t tmpfs -o size=64m,nodev,nosuid tmpfs "$r"
cd "$r"
mkdir tool old proc tmp bin lib lib64
for x in /usr/bin/{bash,unshare,setpriv,id,grep,cat,ls,umount,mount,date,dirname,mkdir,wc,head}; do
 cp "$x" bin/
 for f in $(ldd "$x" | awk '/=> \// {print $3}'); do cp -L "$f" lib/; done
done
cp -L /lib64/ld-linux-x86-64.so.2 lib64/
mount -t proc -o nosuid,nodev,noexec proc proc
mount -t tmpfs -o size=16m,nodev,nosuid,noexec tmpfs tmp
mount --bind "$tool" tool
mount -o remount,bind,ro,nodev,nosuid tool
cp -L /lib/x86_64-linux-gnu/{libm.so.6,libgcc_s.so.1,libstdc++.so.6,libpthread.so.0,libdl.so.2,librt.so.1} lib/
mkdir dev
touch dev/urandom dev/null
mount --bind /dev/urandom dev/urandom
mount --bind /dev/null dev/null
cp "$r/../guard.so" lib/
cp -L /lib/x86_64-linux-gnu/libseccomp.so.2 lib/
mkdir src out levels
mount --bind "$src" src
mount -o remount,bind,ro,nodev,nosuid,noexec src
mount --bind "$out" out
mount -o remount,bind,nodev,nosuid,noexec out
cp "$levels"/*.tsv levels/
cp "$target" target
cp "$decls" declarations
pivot_root . old
cd /
/bin/umount -l /old
/bin/mount -o remount,bind,ro,nodev,nosuid / /
exec /bin/unshare --user --map-user=1000 --map-group=1000 /bin/setpriv --no-new-privs /bin/bash -ec '
set -u
id
grep -E "^(Cap|NoNewPrivs)" /proc/self/status
cat /proc/net/dev
test "$EUID" = 1000
grep -q "^CapEff:.*0000000000000000$" /proc/self/status
grep -q "^NoNewPrivs:.*1$" /proc/self/status
for x in /old/etc /home /mnt /run /init /sys /dev/sda /proc/1/root/mnt; do test ! -e "$x"; done
test -z "${WSL_INTEROP-}"
echo ok >/tmp/test
export LEAN_PATH=/out
run(){ LD_PRELOAD=/lib/guard.so /tool/bin/lean -j2 "$@"; }
target=$(cat /target)
: > /tmp/failures

compile_one(){
  local kind=$1 pkg=$2 path=$3 is_target=$4 rc=0 flags=() srcfile=
  if test "$is_target" = 0 && test -s "/out/$path.olean.ok"; then
    return 0
  fi
  if test "$kind" = dependency; then
    cd "/src/dependencies/$pkg" || return 90
    srcfile="$path.lean"
  else
    cd /src/Resolution || return 91
    srcfile="$path.lean"
  fi
  flags=()
  if test "$kind" = original || test "$pkg" = mathlib; then
    flags=(-DautoImplicit=false -DmaxSynthPendingDepth=3)
  fi
  mkdir -p "/out/$(dirname "$path")" || return 92
  echo "START $kind $path $(date -u +%FT%TZ)"
  run "${flags[@]}" -o "/out/$path.olean" "$srcfile" || rc=$?
  if test "$rc" != 0; then
    echo "FAIL $kind $path rc=$rc"
    echo "FAIL $kind $path rc=$rc" >> /tmp/failures
    return "$rc"
  fi
  if test "$is_target" = 0; then
    echo ok > "/out/$path.olean.ok"
  fi
  echo "DONE $kind $path $(date -u +%FT%TZ)"
  return 0
}

max=6
jobs=0
for lf in /levels/*.tsv; do
  test -e "$lf" || continue
  echo "LEVEL ${lf##*/}"
  while IFS=$(printf "\t") read -r kind pkg path sha is_target; do
    if test "$is_target" = 0 && test -s "/out/$path.olean.ok"; then
      continue
    fi
    while test "$jobs" -ge "$max"; do
      wait -n || true
      jobs=$((jobs-1))
    done
    compile_one "$kind" "$pkg" "$path" "$is_target" &
    jobs=$((jobs+1))
  done < "$lf"
  wait
  jobs=0
  if test -s /tmp/failures; then
    echo "LEVEL_FAILED ${lf##*/}"
    exit 1
  fi
done

cd /
if test -s /declarations; then
  {
    echo "import $target"
    while IFS= read -r d; do
      test -n "$d" || continue
      echo "#check $d"
      echo "#print axioms $d"
    done < /declarations
  } > /tmp/Audit.lean
  echo "AUDIT $target"
  run /tmp/Audit.lean
fi
echo "TARGET_OK $target"
'
