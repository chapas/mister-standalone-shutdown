#!/bin/sh
set -eu
PKG=$(CDPATH= cd -- "$(dirname -- "$0")" && pwd -P)
DEST=${MISTER_FAT_ROOT:-/media/fat}
case "$DEST" in /*) ;; *) exit 2;; esac
[ -d "$DEST" ] && [ ! -L "$DEST" ] && [ -d "$DEST/Scripts" ] && [ ! -L "$DEST/Scripts" ] || exit 2
DEST=$(cd "$DEST" && pwd -P)
MAIN="$DEST/MiSTer"; SCRIPT="$DEST/Scripts/4_Shutdown.sh"; INI="$DEST/MiSTer.ini"
[ -f "$INI" ] && [ ! -L "$INI" ] && [ -f "$MAIN" ] && [ ! -L "$MAIN" ] && [ ! -L "$SCRIPT" ] || exit 2
[ "$(readlink -f "$MAIN")" = "$MAIN" ] || exit 2
# Only [MiSTer] selects the boot Main. Other sections may legitimately
# declare per-core main= settings, which must not block installation.
awk 'BEGIN{s="";bad=0;n=0} {l=$0;sub(/\r$/, "", l);if(l~/^[[:space:]]*\[/){s=l;sub(/^[[:space:]]*\[/,"",s);sub(/\].*$/,"",s);next}sub(/[;#].*$/, "", l);if(s=="MiSTer"&&l~/^[[:space:]]*main[[:space:]]*=/){n++;sub(/^[[:space:]]*main[[:space:]]*=[[:space:]]*/,"",l);gsub(/[[:space:]]/,"",l);if(l!="MiSTer")bad=1}} END{exit bad||n>1}' "$INI" || { echo 'Custom or ambiguous [MiSTer] Main selection refused' >&2; exit 2; }
SOURCE="$PKG/payload/MiSTer"
EXPECTED=ad2bcc84f3dd4fd7f543db69513a8c41f1a7300612e6bdf157fd7ab61278f4d0
(cd "$PKG" && sha256sum -c SHA256SUMS) || exit 2
case "$EXPECTED" in *[!0123456789abcdefABCDEF]*|'') exit 2;; esac
[ "${#EXPECTED}" -eq 64 ] && [ -f "$SOURCE" ] && [ ! -L "$SOURCE" ] || exit 2
[ "$(od -An -tx1 -N4 "$SOURCE" | tr -d ' \n')" = 7f454c46 ] && [ "$(dd if="$SOURCE" bs=1 skip=18 count=2 2>/dev/null | od -An -tx1 | tr -d ' \n')" = 2800 ] || { echo 'ARM ELF required' >&2; exit 2; }
[ "$(sha256sum "$SOURCE" | awk '{print $1}')" = "$EXPECTED" ] || exit 2
# Observed stock-file digest on a device with a custom selected Main; NOT runtime-tested.
OBSERVED_STOCK_SHA256=e63ca7c84d135b22d56f24d121676dde613385f94f355b064fd66952b56e8da9
CURRENT=$(sha256sum "$MAIN" | awk '{print $1}')
if [ "$CURRENT" != "$OBSERVED_STOCK_SHA256" ]; then
 [ "${MISTER_ALLOW_UNKNOWN_MAIN:-}" = yes ] || { echo "Unknown Main SHA256 $CURRENT; set MISTER_ALLOW_UNKNOWN_MAIN=yes only after review" >&2; exit 2; }
fi
[ -f "$PKG/shutdown.sh" ] && [ ! -L "$PKG/shutdown.sh" ] || exit 2
[ ! -e "$SCRIPT" ] || [ -f "$SCRIPT" ] || exit 2
stamp=$(date -u +%Y%m%dT%H%M%SZ).$$
backmain="$DEST/MiSTer.pre-standalone.$stamp.bak"
backscript="$DEST/Scripts/4_Shutdown.pre-standalone.$stamp.bak"
stagemain="$DEST/.MiSTer.standalone.$stamp"
stagescript="$DEST/Scripts/.4_Shutdown.standalone.$stamp"
for f in "$backmain" "$backscript" "$stagemain" "$stagescript"; do [ ! -e "$f" ] && [ ! -L "$f" ] || exit 2; done
cleanup() {
 [ "$(readlink -f "$stagemain")" = "$DEST/$(basename "$stagemain")" ] && rm -f -- "$stagemain"
 [ "$(readlink -f "$stagescript")" = "$DEST/Scripts/$(basename "$stagescript")" ] && rm -f -- "$stagescript"
 :
}
trap cleanup EXIT HUP INT TERM
cp -p "$MAIN" "$backmain"
[ "$(sha256sum "$backmain" | awk '{print $1}')" = "$CURRENT" ] || exit 2
if [ -f "$SCRIPT" ]; then cp -p "$SCRIPT" "$backscript"; fi
cp "$SOURCE" "$stagemain"; cp "$PKG/shutdown.sh" "$stagescript"
chmod 755 "$stagemain" "$stagescript"
[ "$(sha256sum "$stagemain" | awk '{print $1}')" = "$EXPECTED" ] || exit 2
scriptsha=$(sha256sum "$PKG/shutdown.sh" | awk '{print $1}')
[ "$(sha256sum "$stagescript" | awk '{print $1}')" = "$scriptsha" ] || exit 2
# Check the actual resolved source and target paths before replacing anything.
[ "$(readlink -f "$stagemain")" = "$stagemain" ] && [ "$(readlink -f "$stagescript")" = "$stagescript" ] || exit 2
[ "$(readlink -f "$MAIN")" = "$DEST/MiSTer" ] || exit 2
if [ -e "$SCRIPT" ]; then [ "$(readlink -f "$SCRIPT")" = "$DEST/Scripts/4_Shutdown.sh" ] || exit 2; fi
printf 'WARNING: stock updates can overwrite /media/fat/MiSTer. No shutdown or restart will occur.\n'
mv -f -- "$stagescript" "$SCRIPT"
if ! mv -f -- "$stagemain" "$MAIN"; then
 if [ -f "$backscript" ]; then cp -p "$backscript" "$SCRIPT"; else
  [ "$(readlink -f "$SCRIPT")" = "$DEST/Scripts/4_Shutdown.sh" ] && rm -f -- "$SCRIPT"
 fi
 exit 1
fi
trap - EXIT HUP INT TERM
sync
printf 'Installed; Main backup: %s; script backup (if any): %s\n' "$backmain" "$backscript"
