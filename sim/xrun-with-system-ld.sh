#!/bin/sh
set -eu

if ! xrun=$(command -v xrun); then
    printf 'xrun is not in PATH\n' >&2
    exit 127
fi
resolved_xrun=$(readlink -f -- "$xrun")
cadence_root=${resolved_xrun%/*}
ld_path=tools.lnx86/cdsgcc/gcc/4.8/install/bin/ld

while [ -n "$cadence_root" ] && [ ! -x "$cadence_root/$ld_path" ]; do
    cadence_root=${cadence_root%/*}
done
if [ -z "$cadence_root" ]; then
    printf 'Cannot locate the Cadence GCC 4.8 linker for %s\n' "$xrun" >&2
    exit 1
fi
cadence_ld="$cadence_root/$ld_path"
system_ld=/usr/bin/ld
if [ ! -x "$system_ld" ]; then
    printf 'System linker is not executable at %s\n' "$system_ld" >&2
    exit 1
fi

if command -v bwrap >/dev/null 2>&1 &&
    bwrap --dev-bind / / --ro-bind "$system_ld" "$cadence_ld" -- /bin/true; then
    exec bwrap --dev-bind / / --ro-bind "$system_ld" "$cadence_ld" -- "$xrun" "$@"
fi

if ! command -v unshare >/dev/null 2>&1; then
    printf 'Cannot create the linker mount namespace. Use bwrap or unshare.\n' >&2
    exit 127
fi
exec unshare --user --map-root-user --mount --propagation private sh -c '
    mount --bind "$1" "$2" || exit 1
    shift 2
    exec "$@"
' sh "$system_ld" "$cadence_ld" "$xrun" "$@"
