#!/system/bin/sh
MODDIR=${0%/*}
ASFETCH="$MODDIR/bin/arm64-v8a/asfetch"
RESETPROP="$MODDIR/bin/arm64-v8a/resetprop"
[ -x "$RESETPROP" ] || RESETPROP="resetprop"

echo " "
echo "=========================================="
echo "      🚀 SAHAL INTEGRITY PRO - ACTION     "
echo "=========================================="
echo " "

# 1. Cek Fitur Pembaruan Online (OTA Updater)
UPDATE_JSON="https://raw.githubusercontent.com/arbdevai/sahal-integrity-pro/main/update.json"
echo " [1/4] Memeriksa pembaruan online dari GitHub..."
ONLINE_VC=$(curl -k -s --connect-timeout 5 "$UPDATE_JSON" 2>/dev/null | grep -o '"versionCode"[[:space:]]*:[[:space:]]*[0-9]*' | grep -o '[0-9]*')
CURRENT_VC=122

if [ -n "$ONLINE_VC" ] && [ "$ONLINE_VC" -gt "$CURRENT_VC" ]; then
    echo "   [!] Versi baru ditemukan di GitHub (v$ONLINE_VC)!"
    echo "   [*] Mengunduh pembaruan modul..."
    ZIP_URL=$(curl -k -s --connect-timeout 5 "$UPDATE_JSON" 2>/dev/null | grep -o '"zipUrl"[[:space:]]*:[[:space:]]*"[^"]*"' | cut -d'"' -f4)
    if [ -n "$ZIP_URL" ]; then
        curl -k -L -s --connect-timeout 10 "$ZIP_URL" -o /data/local/tmp/sahal_update.zip 2>/dev/null
        if [ -s /data/local/tmp/sahal_update.zip ]; then
            unzip -o /data/local/tmp/sahal_update.zip -d "$MODDIR" >/dev/null 2>&1
            rm -f /data/local/tmp/sahal_update.zip
            echo "   [✓] Modul berhasil diperbarui ke versi v$ONLINE_VC!"
            cmd notification post -t "Sahal Integrity Pro 🚀" "sahal_update" "Modul sukses diupdate ke versi v$ONLINE_VC! [✓]" >/dev/null 2>&1
        fi
    fi
else
    echo "   [✓] Modul Anda sudah versi paling mutakhir (v$CURRENT_VC)."
fi

# 2. Terapkan Profil Bersertifikasi (Software Fallback SDK 25)
echo " [2/4] Menerapkan profil bersertifikasi resmi Google..."
PIF_FILE="$MODDIR/pif.prop"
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
    echo "   [✓] Profil $(getprop ro.product.model) berhasil diterapkan ke sistem!"
fi

# 3. Reset Status Bootloader
echo " [3/4] Memastikan status bootloader aman (green/locked)..."
"$RESETPROP" ro.boot.verifiedbootstate green
"$RESETPROP" ro.boot.flash.locked 1

# 4. Bersihkan Cache Google Play Services
echo " [4/4] Membersihkan cache & me-restart Google Services..."
rm -rf /data/data/com.google.android.gms/app_dg_cache/* 2>/dev/null
rm -rf /data/data/com.android.vending/cache/* 2>/dev/null

pkill -f com.google.android.gms 2>/dev/null
pkill -f com.google.android.gms.unstable 2>/dev/null
pkill -f com.android.vending 2>/dev/null

# Jalankan dump diagnostik bersih
if [ -f "$MODDIR/diag.sh" ]; then
    sh "$MODDIR/diag.sh"
    echo " "
    echo " [✓] Laporan Diagnostik Bersih Tersimpan:"
    echo "     👉 /sdcard/Download/sahal_diagnostic.txt"
fi

cmd notification post -t "Sahal Integrity Pro 🚀" "sahal_action" "Action Selesai: Cache dibersihkan & Fingerprint aktif [✓]" >/dev/null 2>&1

echo " "
echo "=========================================="
echo " [✓] PROSES SELESAI DENGAN SUKSES!"
echo "=========================================="
echo " "
exit 0
