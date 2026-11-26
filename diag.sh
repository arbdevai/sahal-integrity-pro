#!/system/bin/sh
# Sahal Integrity Pro - Clean Diagnostic Engine
# Didesain khusus agar laporan akurat berbasis data tanpa log sampah

OUT_INTERNAL="/data/adb/sahal_pro/diag.log"
OUT_SDCARD="/sdcard/Download/sahal_diagnostic.txt"
RESETPROP="/data/adb/modules/sahal_integrity_pro/bin/arm64-v8a/resetprop"
[ -x "$RESETPROP" ] || RESETPROP="resetprop"

mkdir -p /data/adb/sahal_pro 2>/dev/null
mkdir -p /sdcard/Download 2>/dev/null

generate_report() {
    echo "======================================================"
    echo "       🚀 SAHAL INTEGRITY PRO - DIAGNOSTIC REPORT     "
    echo "======================================================"
    echo "Tanggal / Waktu : $(date '+%Y-%m-%d %H:%M:%S')"
    echo "Perangkat       : $(getprop ro.product.model) ($(getprop ro.product.device))"
    echo "Kernel          : $(uname -r)"
    echo "OS / Android    : Android $(getprop ro.build.version.release) (API $(getprop ro.build.version.sdk))"
    echo " "

    echo "--- [1] STATUS SPOOFING PROPERTI KEAMANAN ---"
    echo "ro.boot.verifiedbootstate : $("$RESETPROP" ro.boot.verifiedbootstate 2>/dev/null || getprop ro.boot.verifiedbootstate)"
    echo "ro.boot.flash.locked      : $("$RESETPROP" ro.boot.flash.locked 2>/dev/null || getprop ro.boot.flash.locked)"
    echo "ro.build.type             : $("$RESETPROP" ro.build.type 2>/dev/null || getprop ro.build.type)"
    echo "ro.build.tags             : $("$RESETPROP" ro.build.tags 2>/dev/null || getprop ro.build.tags)"
    echo "ro.debuggable             : $("$RESETPROP" ro.debuggable 2>/dev/null || getprop ro.debuggable)"
    echo "Security Patch Terpasang  : $("$RESETPROP" ro.build.version.security_patch 2>/dev/null || getprop ro.build.version.security_patch)"
    echo "Fingerprint Aktif         : $("$RESETPROP" ro.build.fingerprint 2>/dev/null || getprop ro.build.fingerprint)"
    echo " "

    echo "--- [2] MODUL MAGISK YANG TERPASANG & AKTIF ---"
    for m in /data/adb/modules/*; do
        if [ -d "$m" ]; then
            mod_id=$(basename "$m")
            if [ -f "$m/disable" ]; then
                status="[NONAKTIF]"
            else
                status="[AKTIF]"
            fi
            echo "  * $mod_id : $status"
        fi
    done
    echo " "

    echo "--- [3] ISOLASI ROOT & SHAMIKO (ANTI-BOCOR) ---"
    check_leak() {
        pkg="$1"
        pid=$(pidof "$pkg" 2>/dev/null | awk '{print $1}')
        [ -n "$pid" ] || pid=$(pgrep -f "^$pkg" 2>/dev/null | head -n1)
        if [ -n "$pid" ] && [ -f "/proc/$pid/mounts" ]; then
            m_count=$(grep -c 'magisk' "/proc/$pid/mounts" 2>/dev/null)
            m_count=${m_count:-0}
            if [ "$m_count" -eq 0 ]; then
                echo "  * $pkg (PID $pid) : BERSIH (0 Magisk Mount) [✓]"
            else
                echo "  * $pkg (PID $pid) : BOCOR ($m_count Magisk Mount) [!]"
            fi
        else
            echo "  * $pkg : (Aplikasi sedang tidak berjalan)"
        fi
    }
    check_leak "com.android.vending"
    check_leak "com.google.android.gms"
    check_leak "com.shopee.id"
    check_leak "com.shopeepay.id"
    check_leak "com.reveny.nativecheck"
    echo " "

    echo "--- [4] LOG ATTESTATION GOOGLE PLAY (TERFILTER - BEBAS SAMPAH) ---"
    logcat -d 2>/dev/null | grep -iE 'playintegrity|integrity.api|TEESimulator' | tail -n 15
    echo " "
    echo "======================================================"
    echo "                AKHIR DARI LAPORAN DIAGNOSTIK          "
    echo "======================================================"
}

# Tulis laporan ke internal dan sdcard Download
TMP_REPORT="/data/local/tmp/sahal_report_$$.txt"
generate_report > "$TMP_REPORT"
cat "$TMP_REPORT"
cp -f "$TMP_REPORT" "$OUT_INTERNAL" 2>/dev/null
cp -f "$TMP_REPORT" "$OUT_SDCARD" 2>/dev/null
chmod 664 "$OUT_SDCARD" 2>/dev/null
rm -f "$TMP_REPORT" 2>/dev/null
exit 0
