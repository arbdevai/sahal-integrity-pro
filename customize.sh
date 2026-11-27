SKIPUNZIP=1

ui_print "**********************************************"
ui_print "          SAHAL INTEGRITY PRO 🚀              "
ui_print "    Custom All-in-One Play Integrity & TEE    "
ui_print "    Version: v1.2.3-blossom (Anti-Hardcode)   "
ui_print "**********************************************"

ui_print "- Mengekstrak berkas modul..."
unzip -o "$ZIPFILE" -x 'META-INF/*' -d "$MODPATH" >/dev/null 2>&1

# Setup permissions
chmod 755 "$MODPATH/daemon" 2>/dev/null
chmod 755 "$MODPATH/bin/arm64-v8a/"* 2>/dev/null
chmod 755 "$MODPATH"/*.sh 2>/dev/null
chmod 644 "$MODPATH/lib/arm64-v8a/"* 2>/dev/null
chmod 755 "$MODPATH/lib/arm64-v8a/libinject.so" 2>/dev/null
chmod 644 "$MODPATH/zygisk/"* 2>/dev/null

# Anti-Hardcode Path Resolver (Membuat symlink otomatis jika ID berbeda)
MODNAME=$(basename "$MODPATH")
if [ "$MODNAME" != "playintegrityfix" ]; then
    ui_print "- Menerapkan Dynamic Path Virtualization..."
    rm -rf /data/adb/modules/playintegrityfix 2>/dev/null
    ln -sf "$MODPATH" /data/adb/modules/playintegrityfix 2>/dev/null
fi

# Nonaktifkan modul-modul lama yang bentrok
CONFLICTS="teesim tricky_store AlwaysStrong playintegrityfork"
for mod in $CONFLICTS; do
    if [ -d "/data/adb/modules/$mod" ] && [ "$mod" != "$MODNAME" ]; then
        ui_print "  ! Menonaktifkan modul lama: $mod"
        touch "/data/adb/modules/$mod/disable" 2>/dev/null
        touch "/data/adb/modules/$mod/remove" 2>/dev/null
    fi
done

# Bersihkan cache lama agar GMS memuat profil baru saat boot
ui_print "- Membersihkan cache lama Google Play Services..."
rm -rf /data/data/com.google.android.gms/app_dg_cache/* 2>/dev/null
rm -rf /data/data/com.android.vending/cache/* 2>/dev/null

ui_print " "
ui_print "  [✓] Instalasi Sahal Integrity Pro Berhasil!"
ui_print "  [✓] Catatan: Dokumentasi lengkap ada di CHANGELOG.md"
ui_print "  [✓] Silakan Reboot HP Anda."
ui_print "**********************************************"
