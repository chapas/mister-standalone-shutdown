#!/bin/sh
# Called only by the native binary after its explicit confirmation.
set -eu
[ "${1:-}" = --confirmed ] || { echo 'Confirmation required' >&2; exit 2; }
sync
sync
sleep 10
# Flush writes that occurred during the additional wait, too.
sync
: > /tmp/mister-shutdown-synced
sleep 1
/sbin/poweroff
