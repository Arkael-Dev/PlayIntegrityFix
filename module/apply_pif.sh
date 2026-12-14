#!/bin/sh
# Pasang pif.prop tertanam persis apa adanya. Tanpa chattr, tanpa lock, tanpa ubah patch.
MODDIR="${0%/*}"
[ -f "$MODDIR/pif.prop" ] || exit 0
mkdir -p /data/adb
cp -af "$MODDIR/pif.prop" /data/adb/pif.prop
chmod 644 /data/adb/pif.prop
rm -f /data/adb/.arkael_pif_lock
exit 0
