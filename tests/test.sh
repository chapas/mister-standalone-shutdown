#!/bin/sh
set -eu
base=$(CDPATH= cd -- "$(dirname "$0")/.." && pwd -P)
tmp=$(mktemp -d /tmp/mister-standalone-test.XXXXXXXX)
cleanup() {
 case "$(readlink -f "$tmp")" in /tmp/mister-standalone-test.*) rm -rf -- "$tmp";; esac
}
trap cleanup EXIT HUP INT TERM
mkdir -p "$tmp/fat/Scripts"
printf '[MiSTer]\nmain=custom/MiSTer\n' > "$tmp/fat/MiSTer.ini"
printf original > "$tmp/fat/MiSTer"
printf older > "$tmp/fat/Scripts/4_Shutdown.sh"
if MISTER_FAT_ROOT="$tmp/fat" MISTER_ALLOW_UNKNOWN_MAIN=yes sh "$base/install.sh"; then echo 'custom Main selection accepted' >&2; exit 1; fi
printf '[MiSTer]\n;main=custom/MiSTer\n[DVD]\nmain=MiSTer_DVDcss\n' > "$tmp/fat/MiSTer.ini"
if MISTER_FAT_ROOT="$tmp/fat" sh "$base/install.sh"; then echo 'unknown Main accepted' >&2; exit 1; fi
MISTER_FAT_ROOT="$tmp/fat" MISTER_ALLOW_UNKNOWN_MAIN=yes sh "$base/install.sh"
cmp "$base/payload/MiSTer" "$tmp/fat/MiSTer"
back=$(printf '%s\n' "$tmp"/fat/MiSTer.pre-standalone.*.bak)
sback=$(printf '%s\n' "$tmp"/fat/Scripts/4_Shutdown.pre-standalone.*.bak)
MISTER_FAT_ROOT="$tmp/fat" sh "$base/rollback.sh" "$back" "$sback"
printf original | cmp - "$tmp/fat/MiSTer"
printf older | cmp - "$tmp/fat/Scripts/4_Shutdown.sh"
printf 'PASS\n'
