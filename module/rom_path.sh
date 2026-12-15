#!/bin/sh
# Jalur ROM terbukti Strong: config spoof Settings Secure + keybox + target + patch.
# Tanpa pm clear GMS, tanpa chattr. Config lama dibackup, tidak dihapus diam-diam.
MODDIR="${ARKAEL_MODDIR:-${0%/*}}"
DATA="${ARKAEL_DATA_DIR:-/data/adb}"
TS="$DATA/tricky_store"
SETTINGS="${ARKAEL_SETTINGS_BIN:-settings}"
PIF="$MODDIR/pif.prop"
[ -f "$PIF" ] || exit 0
mkdir -p "$DATA" "$TS"

# pif.prop -> JSON satu baris (semua nilai string, seperti config ROM)
JSON=$(awk '
  function esc(s){ gsub(/\\/,"\\\\",s); gsub(/"/,"\\\"",s); return s }
  /^[A-Za-z0-9_.]+=/ { i=index($0,"="); k=substr($0,1,i-1); v=substr($0,i+1);
    printf "%s\"%s\":\"%s\"", (n++?",":""), esc(k), esc(v) }
  END { }
' "$PIF")
JSON="{$JSON}"

# Backup config spoof lama bila beda dari punya kita
OLD=$("$SETTINGS" get secure spoof_pif_config 2>/dev/null)
if [ -n "$OLD" ] && [ "$OLD" != "null" ] && [ "$OLD" != "$JSON" ]; then
  printf '%s' "$OLD" > "$TS/spoof_pif_config.bak"
  chmod 600 "$TS/spoof_pif_config.bak"
fi
"$SETTINGS" put secure spoof_pif_config "$JSON" 2>/dev/null

# pif.prop jalur modul tetap
cp -af "$PIF" "$DATA/pif.prop"; chmod 644 "$DATA/pif.prop"
rm -f "$DATA/.arkael_pif_lock"

# Keybox (backup bila beda)
if [ -f "$MODDIR/keybox.xml" ]; then
  if [ -f "$TS/keybox.xml" ] && ! cmp -s "$TS/keybox.xml" "$MODDIR/keybox.xml"; then
    cp -af "$TS/keybox.xml" "$TS/keybox.xml.bak"
  fi
  cp -af "$MODDIR/keybox.xml" "$TS/keybox.xml"; chmod 600 "$TS/keybox.xml"
fi

# target.txt: pastikan vending + gms, entri user lain dipertahankan
touch "$TS/target.txt"
for pkg in com.android.vending com.google.android.gms; do
  grep -qx "$pkg" "$TS/target.txt" 2>/dev/null || echo "$pkg" >> "$TS/target.txt"
done
chmod 644 "$TS/target.txt"

# security_patch.txt persis jalur ROM (backup bila beda)
PATCH=$(grep '^SECURITY_PATCH=' "$PIF" | cut -d= -f2)
[ -n "$PATCH" ] || PATCH="2026-11-05"
NEW="all=$PATCH

[com.google.android.gms]
system=no"
if [ -f "$TS/security_patch.txt" ] && [ "$(cat "$TS/security_patch.txt")" != "$NEW" ]; then
  cp -af "$TS/security_patch.txt" "$TS/security_patch.txt.bak"
fi
printf '%s\n' "$NEW" > "$TS/security_patch.txt"
chmod 600 "$TS/security_patch.txt"
exit 0
