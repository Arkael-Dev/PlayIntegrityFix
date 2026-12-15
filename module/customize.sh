# Don't flash in recovery!
if ! $BOOTMODE; then
    ui_print "*********************************************************"
    ui_print "! Install from recovery is NOT supported"
    ui_print "! Recovery sucks"
    ui_print "! Please install from Magisk / KernelSU / APatch app"
    abort    "*********************************************************"
fi

# Error on < Android 8
if [ "$API" -lt 26 ]; then
    abort "! You can't use this module on Android < 8.0"
fi

check_zygisk() {
    local MAGISK_DIR="/data/adb/magisk"
    local ZYGISK_MSG="Zygisk is not enabled. Please either:
    - Enable Zygisk in Magisk settings
    - Install ZygiskNext or ReZygisk module"

    # Check if Zygisk module exists
    if find /data/adb/modules /data/adb/modules_update -name "libzygisk.so" | grep -q .; then
        return 0
    fi

    # If Magisk is installed, check Zygisk settings
    if [ -d "$MAGISK_DIR" ]; then
        # Query Zygisk status from Magisk database
        local ZYGISK_STATUS
        ZYGISK_STATUS=$(magisk --sqlite "SELECT value FROM settings WHERE key='zygisk';")

        # Check if Zygisk is disabled
        if [ "$ZYGISK_STATUS" = "value=0" ]; then
            abort "$ZYGISK_MSG"
        fi
    else
        abort "$ZYGISK_MSG"
    fi
}

# Module requires Zygisk to work
check_zygisk

# safetynet-fix module is obsolete and it's incompatible with PIF
SNFix="/data/adb/modules/safetynet-fix"
if [ -d "$SNFix" ]; then
    ui_print "! safetynet-fix module is obsolete and it's incompatible with PIF, it will be removed on next reboot"
    ui_print "! Do not install it"
    touch "$SNFix"/remove
fi

# playcurl warn
if [ -d "/data/adb/modules/playcurl" ]; then
    ui_print "! playcurl may overwrite fingerprint with invalid one, be careful!"
fi

# MagiskHidePropsConf module is obsolete in Android 8+ but it shouldn't give issues
if [ -d "/data/adb/modules/MagiskHidePropsConf" ]; then
    ui_print "! WARNING, MagiskHidePropsConf module may cause issues with PIF."
fi

# Preserve previous setting
if [ -f "/data/adb/modules/playintegrityfix/system.prop" ]; then
    cp -af /data/adb/modules/playintegrityfix/system.prop "$MODPATH/system.prop"
fi

# give exec perm to autopif.sh
chmod +x "$MODPATH/autopif.sh"
chmod +x "$MODPATH/autopif_ota.sh"

# Clean up
for pkg in com.google.android.gms com.android.vending; do
    for dir in "/data/user_de/0/$pkg" "/data/data/$pkg"; do
        [ -d "$dir" ] || continue
        for artifact in libinject.so classes.dex pif.prop; do
            [ -f "$dir/$artifact" ] && rm -f "$dir/$artifact"
        done
    done
done


# --- Arkael Play Integrity Fix: keybox + pif.prop otomatis ---
ui_print " "
ui_print "*********************************************"
ui_print "  Arkael Play Integrity Fix"
ui_print "  Dev asli / Original devs: chiteroman, KOWX712"
ui_print "*********************************************"
DATA="/data/adb"
TS_DIR="/data/adb/tricky_store"
mkdir -p "$DATA" "$TS_DIR"
cp -af "$MODPATH/pif.prop" "$DATA/pif.prop"
rm -rf /data/adb/arkael_pif
rm -f "$DATA/.arkael_pif_lock"
if [ -f "$MODPATH/keybox.xml" ]; then
    if [ -f "$TS_DIR/keybox.xml" ] && ! cmp -s "$TS_DIR/keybox.xml" "$MODPATH/keybox.xml"; then
        cp -af "$TS_DIR/keybox.xml" "$TS_DIR/keybox.xml.bak"
        ui_print "- Keybox lama dibackup / Old keybox backed up: keybox.xml.bak"
    fi
    cp -af "$MODPATH/keybox.xml" "$TS_DIR/keybox.xml"
    chmod 600 "$TS_DIR/keybox.xml"
    ui_print "- Keybox terpasang / installed: $TS_DIR/keybox.xml"
fi
chmod 755 "$MODPATH/apply_pif.sh" "$MODPATH/rom_path.sh"
sh "$MODPATH/apply_pif.sh"
ARKAEL_MODDIR="$MODPATH" sh "$MODPATH/rom_path.sh"
ui_print "- Jalur ROM: spoof_pif_config + target + security_patch terpasang"
ui_print "- Fingerprint tertanam terpasang / embedded fingerprint installed: /data/adb/pif.prop"
ui_print "- Tidak usah reboot, langsung jalan / No reboot needed."
