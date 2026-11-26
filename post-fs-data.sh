#!/system/bin/sh
MODDIR=${0%/*}
MODNAME=$(basename "$MODDIR")
RESETPROP="$MODDIR/bin/arm64-v8a/resetprop"
[ -x "$RESETPROP" ] || RESETPROP="resetprop"

# 1. ANTI-HARDCODE DYNAMIC PATH RESOLVER
# Menjamin biner C/C++ precompiled selalu menemukan jalurnya di perangkat apapun
if [ "$MODNAME" != "playintegrityfix" ]; then
    ln -sf "$MODDIR" /data/adb/modules/playintegrityfix 2>/dev/null
fi

# 2. Hiding Status Bootloader Dini
"$RESETPROP" -n ro.boot.verifiedbootstate green
"$RESETPROP" -n ro.boot.flash.locked 1
"$RESETPROP" -n ro.boot.vbmeta.device_state locked
"$RESETPROP" -n ro.debuggable 0
"$RESETPROP" -n ro.secure 1
"$RESETPROP" -n ro.build.type user
"$RESETPROP" -n ro.build.tags release-keys

# 3. Validasi Keberadaan Berkas Vital
mkdir -p /data/adb/sahal_pro 2>/dev/null
cp -f "$MODDIR/target.txt" /data/adb/sahal_pro/target.txt 2>/dev/null
if [ ! -f /data/adb/sahal_pro/pif.prop ]; then
    cp -f "$MODDIR/pif.prop" /data/adb/sahal_pro/pif.prop 2>/dev/null
fi
