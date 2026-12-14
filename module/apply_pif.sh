#!/bin/sh
# usage: apply_pif.sh          -> apply master pif.prop if lock is on
#        apply_pif.sh unlock   -> release lock (back to auto)
DATA="/data/adb/arkael_pif"
LOCK="$DATA/lock"
MASTER="$DATA/pif.prop"
PIF="/data/adb/pif.prop"

unlock_file() { chattr -i "$PIF" 2>/dev/null || busybox chattr -i "$PIF" 2>/dev/null; }
lock_file()   { chattr +i "$PIF" 2>/dev/null || busybox chattr +i "$PIF" 2>/dev/null; }

if [ "$1" = "unlock" ]; then
    unlock_file
    rm -f "$LOCK" "$PIF"
    exit 0
fi

[ -f "$LOCK" ] && [ -f "$MASTER" ] || exit 0
unlock_file
cp -f "$MASTER" "$PIF" && chmod 644 "$PIF"
lock_file
exit 0
