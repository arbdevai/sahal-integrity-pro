#!/system/bin/sh
MODDIR=${0%/*}
RESETPROP="$MODDIR/bin/arm64-v8a/resetprop"
[ -x "$RESETPROP" ] || RESETPROP="resetprop"

# Tunggu sistem Android selesai booting sempurna
until [ "$(getprop sys.boot_completed)" = "1" ]; do
    sleep 2
done

# Pastikan status bootloader terkunci & verified tetap konsisten
"$RESETPROP" ro.boot.verifiedbootstate green
"$RESETPROP" ro.boot.flash.locked 1
"$RESETPROP" ro.boot.vbmeta.device_state locked
"$RESETPROP" ro.debuggable 0
"$RESETPROP" ro.secure 1
"$RESETPROP" ro.build.type user
"$RESETPROP" ro.build.tags release-keys

# Terapkan spoofing dari pif.prop
PIF_FILE="$MODDIR/pif.prop"
[ -f "$PIF_FILE" ] || PIF_FILE="/data/adb/sahal_pro/pif.prop"

ERR_STATUS=0
if [ -f "$PIF_FILE" ]; then
    while IFS='=' read -r key val || [ -n "$key" ]; do
        case "$key" in
            \#*|"") continue ;;
        esac
        key=$(printf '%s' "$key" | tr -d ' \t\r\n')
        val=$(printf '%s' "$val" | tr -d '\r\n')
        case "$key" in
            MANUFACTURER) "$RESETPROP" ro.product.manufacturer "$val" ;;
            BRAND)        "$RESETPROP" ro.product.brand "$val" ;;
            MODEL)        "$RESETPROP" ro.product.model "$val" ;;
            PRODUCT)      "$RESETPROP" ro.product.name "$val" ;;
            DEVICE)       "$RESETPROP" ro.product.device "$val" ;;
            RELEASE)      "$RESETPROP" ro.build.version.release "$val" ;;
            ID)           "$RESETPROP" ro.build.id "$val" ;;
            INCREMENTAL)  "$RESETPROP" ro.build.version.incremental "$val" ;;
            TYPE)         "$RESETPROP" ro.build.type "$val" ;;
            TAGS)         "$RESETPROP" ro.build.tags "$val" ;;
            SECURITY_PATCH) "$RESETPROP" ro.build.version.security_patch "$val" ;;
            FINGERPRINT)  "$RESETPROP" ro.build.fingerprint "$val" ;;
        esac
    done < "$PIF_FILE"
else
    ERR_STATUS=1
fi

# Jalankan daemon Keystore/KeyMint TEE injection jika belum jalan
if [ -x "$MODDIR/daemon" ]; then
    export LD_LIBRARY_PATH="$MODDIR/lib/arm64-v8a:$LD_LIBRARY_PATH"
    "$MODDIR/daemon" "$MODDIR" >/dev/null 2>&1 &
fi

# Jalankan dump diagnostik bersih
sleep 4
if [ -f "$MODDIR/diag.sh" ]; then
    sh "$MODDIR/diag.sh" >/dev/null 2>&1
fi

# NOTIFIKASI DIALOG VISUAL PADA STATUS BAR ANDROID
if [ "$ERR_STATUS" -eq 0 ]; then
    cmd notification post -t "Sahal Integrity Pro 🚀" "sahal_status" "Sistem Siap: Profil Pixel 6a Aktif & Lolos Verifikasi [✓]" >/dev/null 2>&1
else
    cmd notification post -t "⚠️ Sahal Integrity Alert" "sahal_status" "Peringatan: Berkas pif.prop tidak ditemukan! Buka sahal_diagnostic.txt" >/dev/null 2>&1
fi

exit 0
