#!/bin/sh
MODDIR="/data/adb/modules/playintegrityfix"
echo "Arkael Integrity Fix"
echo "Vol+ = pindah pilihan, Vol- = pilih"
echo ""
sel=0
items="Ambil fingerprint Pixel otomatis|Pilih model Pixel manual|Unduh keybox baru|Cek status modul|Buka WebUI|Keluar"
show() {
  i=0
  echo "$items" | tr '|' '\n' | while read -r it; do
    if [ "$i" = "$sel" ]; then echo "> $it"; else echo "  $it"; fi
    i=$((i+1))
  done
}
while true; do
  show
  key=$(getevent -qlc 1 2>/dev/null | grep -oE 'KEY_VOLUME(UP|DOWN)' | head -1)
  case "$key" in
    KEY_VOLUMEUP) sel=$(((sel+1)%6)) ;;
    KEY_VOLUMEDOWN) break ;;
    *) sel=$(((sel+1)%6)) ;;
  esac
done
case "$sel" in
  0) chattr -i /data/adb/pif.prop 2>/dev/null; sh "$MODDIR/autopif.sh"; cp -af /data/adb/pif.prop /data/adb/arkael_pif/pif.prop; touch /data/adb/arkael_pif/lock; sh "$MODDIR/apply_pif.sh"; echo "Selesai. Reboot." ;;
  1) sh "$MODDIR/autopif.sh" --list; echo "Pilih model lewat WebUI tab Fingerprint." ;;
  2) curl -fsSL -o /data/local/tmp/kb.xml "https://keybox.hzzmonet.io.vn/api/download?profile=rkp" && grep -q AndroidAttestation /data/local/tmp/kb.xml && cp -af /data/adb/tricky_store/keybox.xml /data/adb/tricky_store/keybox.xml.bak && cp -af /data/local/tmp/kb.xml /data/adb/tricky_store/keybox.xml && chmod 600 /data/adb/tricky_store/keybox.xml && echo "Keybox terpasang. Reboot." ;;
  3) grep -E '^(MODEL|SECURITY_PATCH|FINGERPRINT)=' /data/adb/pif.prop; ls -l /data/adb/tricky_store/keybox.xml ;;
  4) am start -n "io.github.a13e300.ksuwebui/.WebUIActivity" -e id "playintegrityfix" 2>/dev/null || echo "Buka WebUI dari KernelSU." ;;
  *) echo "Keluar." ;;
esac
