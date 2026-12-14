#!/bin/sh
# usage: apply_pif.sh          -> apply master pif.prop if lock is on
#        apply_pif.sh unlock   -> release lock (back to auto)
DATA="/data/adb"
LOCK="$DATA/.arkael_pif_lock"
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
# Samakan SECURITY_PATCH spoof bila lebih tua dari patch sistem
SYS_PATCH="$(getprop ro.build.version.security_patch)"
PIF_PATCH="$(grep '^SECURITY_PATCH=' "$MASTER" | cut -d= -f2)"
if [ -n "$SYS_PATCH" ] && [ -n "$PIF_PATCH" ]; then
    NEWER="$(printf '%s\n%s\n' "$PIF_PATCH" "$SYS_PATCH" | sort | tail -1)"
    if [ "$NEWER" != "$PIF_PATCH" ]; then
        sed -i "s/^SECURITY_PATCH=.*/SECURITY_PATCH=$NEWER/" "$MASTER"
    fi
fi
if [ "$MASTER" != "$PIF" ]; then cp -f "$MASTER" "$PIF"; fi
chmod 644 "$PIF"
lock_file
exit 0
