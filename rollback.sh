#!/bin/sh
set -eu
DEST=${MISTER_FAT_ROOT:-/media/fat}
BACKMAIN=${1:-}; BACKSCRIPT=${2:-}
[ -n "$BACKMAIN" ] && [ -f "$BACKMAIN" ] && [ ! -L "$BACKMAIN" ] || exit 2
[ -d "$DEST" ] && [ ! -L "$DEST" ] && [ -d "$DEST/Scripts" ] && [ ! -L "$DEST/Scripts" ] || exit 2
DEST=$(cd "$DEST" && pwd -P)
MAIN="$DEST/MiSTer"; SCRIPT="$DEST/Scripts/4_Shutdown.sh"
[ "$(readlink -f "$BACKMAIN")" = "$BACKMAIN" ] && [ "$(dirname "$BACKMAIN")" = "$DEST" ] || exit 2
case "$(basename "$BACKMAIN")" in MiSTer.pre-standalone.*.bak) ;; *) exit 2;; esac
[ -f "$MAIN" ] && [ ! -L "$MAIN" ] && [ -f "$SCRIPT" ] && [ ! -L "$SCRIPT" ] || exit 2
EXPECTED=ad2bcc84f3dd4fd7f543db69513a8c41f1a7300612e6bdf157fd7ab61278f4d0
[ -n "$EXPECTED" ] && [ "$(sha256sum "$MAIN" | awk '{print $1}')" = "$EXPECTED" ] || { echo 'Current Main differs from packaged binary; refusing to overwrite update' >&2; exit 2; }
PKG=$(CDPATH= cd -- "$(dirname -- "$0")" && pwd -P)
[ "$(sha256sum "$SCRIPT" | awk '{print $1}')" = "$(sha256sum "$PKG/shutdown.sh" | awk '{print $1}')" ] || { echo 'Current script changed; refusing rollback' >&2; exit 2; }
if [ -n "$BACKSCRIPT" ]; then
 [ -f "$BACKSCRIPT" ] && [ ! -L "$BACKSCRIPT" ] && [ "$(dirname "$BACKSCRIPT")" = "$DEST/Scripts" ] || exit 2
 case "$(basename "$BACKSCRIPT")" in 4_Shutdown.pre-standalone.*.bak) ;; *) exit 2;; esac
fi
stage="$DEST/.MiSTer.rollback.$$"; scriptstage="$DEST/Scripts/.4_Shutdown.rollback.$$"
[ ! -e "$stage" ] && [ ! -L "$stage" ] && [ ! -e "$scriptstage" ] && [ ! -L "$scriptstage" ] || exit 2
cleanup() {
 [ "$(readlink -f "$stage")" = "$DEST/$(basename "$stage")" ] && rm -f -- "$stage"
 [ "$(readlink -f "$scriptstage")" = "$DEST/Scripts/$(basename "$scriptstage")" ] && rm -f -- "$scriptstage"
 :
}
trap cleanup EXIT HUP INT TERM
cp -p "$BACKMAIN" "$stage"
[ "$(sha256sum "$stage" | awk '{print $1}')" = "$(sha256sum "$BACKMAIN" | awk '{print $1}')" ] || exit 2
if [ -n "$BACKSCRIPT" ]; then
 cp -p "$BACKSCRIPT" "$scriptstage"
 [ "$(sha256sum "$scriptstage" | awk '{print $1}')" = "$(sha256sum "$BACKSCRIPT" | awk '{print $1}')" ] || exit 2
fi
[ "$(readlink -f "$stage")" = "$stage" ] && [ "$(readlink -f "$MAIN")" = "$DEST/MiSTer" ] && [ "$(readlink -f "$SCRIPT")" = "$DEST/Scripts/4_Shutdown.sh" ] || exit 2
if [ -n "$BACKSCRIPT" ]; then
 [ "$(readlink -f "$scriptstage")" = "$scriptstage" ] || exit 2
 mv -f -- "$scriptstage" "$SCRIPT"
else
 rm -f -- "$SCRIPT"
fi
mv -f -- "$stage" "$MAIN"
trap - EXIT HUP INT TERM
sync; echo 'Rolled back; restart manually when ready.'
