#!/bin/sh
MODDIR="/data/adb/modules/playintegrityfix"
echo "Arkael Integrity Fix"
echo "Pasang ulang fingerprint tertanam + keybox..."
mkdir -p /data/adb/tricky_store
cp -af "$MODDIR/pif.prop" /data/adb/pif.prop
chmod 644 /data/adb/pif.prop
if [ -f "$MODDIR/keybox.xml" ]; then
  cp -af "$MODDIR/keybox.xml" /data/adb/tricky_store/keybox.xml
  chmod 600 /data/adb/tricky_store/keybox.xml
fi
rm -f /data/adb/.arkael_pif_lock
echo ""
grep -E '^(MODEL|FINGERPRINT|SECURITY_PATCH)=' /data/adb/pif.prop
[ -f /data/adb/tricky_store/keybox.xml ] && echo "Keybox: ada" || echo "Keybox: tidak ada"
echo ""
echo "Selesai. Tidak usah reboot, langsung jalan."
