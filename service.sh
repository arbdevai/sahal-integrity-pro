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

# Terapkan spoofing dari pif.prop menyeluruh ke semua partisi
PIF_FILE="$MODDIR/pif.prop"
[ -f "$PIF_FILE" ] || PIF_FILE="/data/adb/sahal_pro/pif.prop"

ERR_STATUS=0
if [ -f "$PIF_FILE" ]; then
    ALL_PARTS="system product odm odm_dlkm vendor vendor_dlkm system_ext bootimage product_services"
    while IFS='=' read -r key val || [ -n "$key" ]; do
        case "$key" in
            \#*|"") continue ;;
        esac
        key=$(printf '%s' "$key" | tr -d ' \t\r\n')
        val=$(printf '%s' "$val" | tr -d '\r\n')
        case "$key" in
            MANUFACTURER)
                "$RESETPROP" -n ro.product.manufacturer "$val"
                for part in $ALL_PARTS; do
                    "$RESETPROP" -n ro.product.${part}.manufacturer "$val"
                done
                ;;
            BRAND)
                "$RESETPROP" -n ro.product.brand "$val"
                for part in $ALL_PARTS; do
                    "$RESETPROP" -n ro.product.${part}.brand "$val"
                done
                ;;
            MODEL)
                "$RESETPROP" -n ro.product.model "$val"
                "$RESETPROP" -n ro.product.marketname "$val"
                for part in $ALL_PARTS; do
                    "$RESETPROP" -n ro.product.${part}.model "$val"
                    "$RESETPROP" -n ro.product.${part}.marketname "$val"
                done
                ;;
            PRODUCT)
                "$RESETPROP" -n ro.product.name "$val"
                for part in $ALL_PARTS; do
                    "$RESETPROP" -n ro.product.${part}.name "$val"
                done
                ;;
            DEVICE)
                "$RESETPROP" -n ro.product.device "$val"
                for part in $ALL_PARTS; do
                    "$RESETPROP" -n ro.product.${part}.device "$val"
                done
                ;;
            RELEASE)
                "$RESETPROP" -n ro.build.version.release "$val"
                for part in $ALL_PARTS; do
                    "$RESETPROP" -n ro.${part}.build.version.release "$val"
                done
                ;;
            ID)
                "$RESETPROP" -n ro.build.id "$val"
                for part in $ALL_PARTS; do
                    "$RESETPROP" -n ro.${part}.build.id "$val"
                done
                ;;
            INCREMENTAL)
                "$RESETPROP" -n ro.build.version.incremental "$val"
                for part in $ALL_PARTS; do
                    "$RESETPROP" -n ro.${part}.build.version.incremental "$val"
                done
                ;;
            TYPE)
                "$RESETPROP" -n ro.build.type "$val"
                for part in $ALL_PARTS; do
                    "$RESETPROP" -n ro.${part}.build.type "$val"
                done
                ;;
            TAGS)
                "$RESETPROP" -n ro.build.tags "$val"
                for part in $ALL_PARTS; do
                    "$RESETPROP" -n ro.${part}.build.tags "$val"
                done
                ;;
            SECURITY_PATCH)
                "$RESETPROP" -n ro.build.version.security_patch "$val"
                for part in $ALL_PARTS; do
                    "$RESETPROP" -n ro.${part}.build.version.security_patch "$val"
                done
                ;;
            FINGERPRINT)
                "$RESETPROP" -n ro.build.fingerprint "$val"
                for part in $ALL_PARTS; do
                    "$RESETPROP" -n ro.${part}.build.fingerprint "$val"
                    "$RESETPROP" -n ro.product.${part}.build.fingerprint "$val"
                    "$RESETPROP" -n ro.${part}.build.description "$val"
                done
                ;;
        esac
    done < "$PIF_FILE"

    # Bersihkan sisa identitas Xiaomi / Redmi lama
    "$RESETPROP" -n ro.build.flavor "sailfish-user"
    "$RESETPROP" -n ro.build.product "sailfish"
    "$RESETPROP" -n ro.product.cert "sailfish"
    "$RESETPROP" -n ro.product.mod_device "sailfish"
    for part in $ALL_PARTS; do
        "$RESETPROP" -n ro.${part}.build.product "sailfish"
        "$RESETPROP" -n ro.product.${part}.cert "sailfish"
    done
else
    ERR_STATUS=1
fi

# ============================================================
# SETUP SYMLINKS WAJIB UNTUK TEESimulator INJECTION ENGINE
# ============================================================
# 1. 'inject' binary - TEESimulator memanggil "./inject <pid> <lib> <entry>"
#    relatif dari MODDIR. Harus berupa executable di root modul.
ln -sf "$MODDIR/lib/arm64-v8a/libinject.so" "$MODDIR/inject" 2>/dev/null
chmod 755 "$MODDIR/inject" 2>/dev/null

# 2. libTEESimulator.so - inject library yang disuntikkan ke keystore2
ln -sf "$MODDIR/lib/arm64-v8a/libTEESimulator.so" "$MODDIR/libTEESimulator.so" 2>/dev/null

# 3. libcertgen.so - TEESimulator mencari di <config_root>/libcertgen.so
#    Config root defaultnya /data/adb/tricky_store (jika MODDIR tidak dipass).
#    Karena kita pass MODDIR, ia mencari di MODDIR/libcertgen.so.
ln -sf "$MODDIR/lib/arm64-v8a/libcertgen.so" "$MODDIR/libcertgen.so" 2>/dev/null
# Juga symlink ke tricky_store untuk kompatibilitas fallback
mkdir -p /data/adb/tricky_store 2>/dev/null
ln -sf "$MODDIR/lib/arm64-v8a/libcertgen.so" /data/adb/tricky_store/libcertgen.so 2>/dev/null
mkdir -p /data/adb/modules/tricky_store 2>/dev/null
ln -sf "$MODDIR/lib/arm64-v8a/libcertgen.so" /data/adb/modules/tricky_store/libcertgen.so 2>/dev/null

# ============================================================
# Jalankan daemon Keystore/KeyMint TEE injection
# ============================================================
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
    cmd notification post -t "Sahal Integrity Pro 🚀" "sahal_status" "Sistem Siap: TEESimulator Aktif, Hardware Attestation Bridged [✓]" >/dev/null 2>&1
else
    cmd notification post -t "⚠️ Sahal Integrity Alert" "sahal_status" "Peringatan: Berkas pif.prop tidak ditemukan! Buka sahal_diagnostic.txt" >/dev/null 2>&1
fi

exit 0
