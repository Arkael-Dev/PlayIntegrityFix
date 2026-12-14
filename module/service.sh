MODPATH="${0%/*}"
. "$MODPATH"/common_func.sh

# Conditional sensitive properties

# Magisk Recovery Mode
resetprop_if_match ro.boot.mode recovery unknown
resetprop_if_match ro.bootmode recovery unknown
resetprop_if_match vendor.boot.mode recovery unknown

# SELinux
resetprop_if_diff ro.boot.selinux enforcing
# use toybox to protect stat access time reading
if [ "$(toybox cat /sys/fs/selinux/enforce)" = "0" ]; then
    chmod 640 /sys/fs/selinux/enforce
    chmod 440 /sys/fs/selinux/policy
fi

# Conditional late sensitive properties

until [ "$(getprop sys.boot_completed)" = "1" ]; do
    sleep 1
done

# SafetyNet/Play Integrity + OEM
# avoid bootloop on some Xiaomi devices
resetprop_if_diff ro.secureboot.lockstate locked
# avoid breaking Realme fingerprint scanners
resetprop_if_diff ro.boot.flash.locked 1
resetprop_if_diff ro.boot.realme.lockstate 1
# avoid breaking Oppo fingerprint scanners
resetprop_if_diff ro.boot.vbmeta.device_state locked
# avoid breaking OnePlus display modes/fingerprint scanners
resetprop_if_diff vendor.boot.verifiedbootstate green
# avoid breaking OnePlus/Oppo fingerprint scanners on OOS/ColorOS 12+
resetprop_if_diff ro.boot.verifiedbootstate green
resetprop_if_diff ro.boot.veritymode enforcing
resetprop_if_diff vendor.boot.vbmeta.device_state locked

# Other
resetprop_if_diff sys.oem_unlock_allowed 0

# --- Arkael: jaga pif.prop custom + keybox tetap terpasang ---
ARKAEL_MODDIR="${0%/*}"
until [ "$(getprop sys.boot_completed)" = "1" ]; do sleep 2; done
sh "$ARKAEL_MODDIR/apply_pif.sh"
if [ ! -f /data/adb/tricky_store/keybox.xml ] && [ -f "$ARKAEL_MODDIR/keybox.xml" ]; then
    mkdir -p /data/adb/tricky_store
    cp -af "$ARKAEL_MODDIR/keybox.xml" /data/adb/tricky_store/keybox.xml
    chmod 600 /data/adb/tricky_store/keybox.xml
fi
( while true; do
    sleep 60
    [ -f /data/adb/arkael_pif/lock ] && ! cmp -s /data/adb/arkael_pif/pif.prop /data/adb/pif.prop && sh "$ARKAEL_MODDIR/apply_pif.sh"
done ) &

# --- Arkael: fingerprint Pixel otomatis, perbarui seminggu sekali ---
(
    STAMP=/data/adb/arkael_pif/last_autopif
    mkdir -p /data/adb/arkael_pif
    NOW=$(date +%s)
    LAST=0
    [ -f "$STAMP" ] && LAST=$(cat "$STAMP" 2>/dev/null || echo 0)
    if [ $((NOW - LAST)) -ge 604800 ]; then
        sleep 30
        chattr -i /data/adb/pif.prop 2>/dev/null
        if sh "$ARKAEL_MODDIR/autopif.sh" >/dev/null 2>&1 && [ -s /data/adb/pif.prop ]; then
            cp -af /data/adb/pif.prop /data/adb/arkael_pif/pif.prop
            touch /data/adb/arkael_pif/lock
            sh "$ARKAEL_MODDIR/apply_pif.sh"
            date +%s > "$STAMP"
        fi
    fi
) &
