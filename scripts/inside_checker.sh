set -eu
r=$1
tool=$2
out=$3
module=$4
fresh=$5

mount -t tmpfs -o size=32m,nodev,nosuid tmpfs "$r"
cd "$r"
mkdir tool old proc tmp bin lib lib64
for x in /usr/bin/{bash,unshare,setpriv,id,grep,cat,ls,umount,mount}; do
 cp "$x" bin/
 for f in $(ldd "$x" | awk '/=> \// {print $3}'); do cp -L "$f" lib/; done
done
cp -L /lib64/ld-linux-x86-64.so.2 lib64/
mount -t proc -o nosuid,nodev,noexec proc proc
mount -t tmpfs -o size=8m,nodev,nosuid,noexec tmpfs tmp
mount --bind "$tool" tool
mount -o remount,bind,ro,nodev,nosuid tool
cp -L /lib/x86_64-linux-gnu/{libm.so.6,libgcc_s.so.1,libstdc++.so.6,libpthread.so.0,libdl.so.2,librt.so.1} lib/
mkdir dev
touch dev/urandom dev/null
mount --bind /dev/urandom dev/urandom
mount --bind /dev/null dev/null
cp "$r/../guard.so" lib/
cp -L /lib/x86_64-linux-gnu/libseccomp.so.2 lib/
mkdir out
mount --bind "$out" out
mount -o remount,bind,ro,nodev,nosuid,noexec out
cp "$module" module
test "$fresh" = 1 && echo fresh > fresh || true
pivot_root . old
cd /
/bin/umount -l /old
/bin/mount -o remount,bind,ro,nodev,nosuid / /
exec /bin/unshare --user --map-user=1000 --map-group=1000 /bin/setpriv --no-new-privs /bin/bash -ec '
set -u
id
grep -E "^(Cap|NoNewPrivs)" /proc/self/status
test "$EUID" = 1000
grep -q "^CapEff:.*0000000000000000$" /proc/self/status
grep -q "^NoNewPrivs:.*1$" /proc/self/status
for x in /old/etc /home /mnt /run /init /sys /dev/sda /proc/1/root/mnt; do test ! -e "$x"; done
test -z "${WSL_INTEROP-}"
export LEAN_PATH=/out
export PATH=/tool/bin:/bin
module=$(cat /module)
if test -s /fresh; then
  LD_PRELOAD=/lib/guard.so /tool/bin/leanchecker --fresh "$module"
else
  LD_PRELOAD=/lib/guard.so /tool/bin/leanchecker "$module"
fi
'
