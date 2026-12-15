#!/bin/sh
MODDIR="/data/adb/modules/playintegrityfix"
echo "Arkael Integrity Fix"
echo "Pasang ulang jalur ROM: spoof config + fingerprint + keybox + target + patch..."
ARKAEL_MODDIR="$MODDIR" sh "$MODDIR/rom_path.sh"
echo ""
grep -E '^(MODEL|FINGERPRINT|SECURITY_PATCH)=' /data/adb/pif.prop
[ -f /data/adb/tricky_store/keybox.xml ] && echo "Keybox: ada" || echo "Keybox: tidak ada"
echo ""
echo "Selesai. Tidak usah reboot, langsung jalan."
