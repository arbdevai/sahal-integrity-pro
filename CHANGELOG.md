# Changelog - Sahal Integrity Pro 🚀

Semua perubahan dan evolusi modul dicatat secara sistematis di sini.

## [v1.2.3-blossom] - 2026-11-27
### Fixed (Critical - 4 Bug TEESimulator Injection & Environment)
- **Bug #5 Fix - daemon missing MODDIR arg:** Skrip `daemon` tidak meneruskan `$MODDIR` sebagai argumen terakhir ke `org.matrix.TEESimulator.App`. Akibatnya `App.main()` tidak tahu di mana binary `inject` berada, injection selalu gagal dengan **exit code 127** (command not found).
- **Bug #6 Fix - inject symlink tidak dibuat otomatis:** Binary injector `lib/arm64-v8a/libinject.so` tidak pernah dibuat executable/symlink di root modul. `service.sh` kini membuat `$MODDIR/inject` → `lib/arm64-v8a/libinject.so` dan `chmod 755` sebelum daemon dijalankan.
- **Bug #7 Fix - libcertgen.so path salah:** TEESimulator mencari `libcertgen.so` di `$MODDIR/libcertgen.so` (saat MODDIR dipass) dan `/data/adb/tricky_store/libcertgen.so` (fallback). `service.sh` kini membuat symlink ke `lib/arm64-v8a/libcertgen.so` di semua lokasi yang dibutuhkan (`$MODDIR/`, `/data/adb/tricky_store/`, dan `/data/adb/modules/tricky_store/`), mengganti error `dlopen failed: library not found` dengan sukses load native cert generator.
- **Bug #8 Fix - Runtime abort BOOTCLASSPATH missing:** Mengatasi crash SIGABRT saat `app_process` dieksekusi dengan mendeteksi dan menginjeksi environment Android secara dinamis (`BOOTCLASSPATH`, `DEX2OATBOOTCLASSPATH`, `ANDROID_DATA`, `ANDROID_ROOT`) dari proses zygote64 aktif disertai fallback MediaTek MT6765G.
- **Keybox Recovery & Base64 Fix:** Mengatasi rantai sertifikat pendek (`certs=3`) dengan deployment keybox ECDSA 4-sertifikat yang telah di-decode dari upstream fetcher.

## [v1.2.2-blossom] - 2026-11-27
### Fixed
- **Fix Empty Labels & Uncertified Status:** Beralih ke profil certified software fallback (`DEVICE_INITIAL_SDK_INT=25`) sehingga Google Play Services langsung mengaktifkan Software Attestation tanpa bergantung pada chip hardware TEE atau keybox publik yang rentan diblokir.
- **Fix WebUI Dummy Data:** Menggantikan seluruh metrik statis di WebUI dengan `fetchLiveMetrics()` yang membaca properti aktual secara dinamis via Android bridge.
- **Fix Action Script Profile Overwrite:** Memastikan eksekusi Action di Magisk menerapkan profil stabil fallback tanpa menimpa konfigurasi.

## [v1.2.1-blossom] - 2026-11-27
### Added
- **Modern Cyber-Glass WebUI / UX:** Tampilan antarmuka WebUI baru berkonsep Glassmorphism futuristik, kartu status real-time, terminal diagnostik interaktif, dan tombol aksi 1-tap (Dump Diagnostik, Sync Fingerprint, Clear Play Services Cache, Cek Pembaruan GitHub).
- **Auto-Sync Live Module Files:** Sinkronisasi langsung WebUI ke path modul aktif `/data/adb/modules/playintegrityfix/webroot/`.

## [v1.2.0-blossom] - 2026-11-27
### Added
- **Dynamic Path Virtualization (Anti-Hardcode):** Skrip `post-fs-data.sh` dan `customize.sh` kini memiliki *Dynamic Symlink Resolver*. Modul dapat dipasang di perangkat mana saja dengan nama folder apa saja tanpa merusak path biner native C/C++ Zygisk.
- **Android System Notification Dialog:** Mengintegrasikan notifikasi visual status bar (`cmd notification post`) sehingga pengguna langsung mengetahui secara transparan jika modul sukses atau terjadi error di layar HP.
- **Enhanced Pre-Flight Self-Check:** Pengecekan otomatis berkas vital (`arm64-v8a.so`, `pif.prop`, `classes.dex`, dan `target.txt`) sebelum Zygote dieksekusi.

### Fixed
- **Fix Hardcoded Path Zygisk:** Memperbaiki bug biner precompiled `arm64-v8a.so` yang mencari `/data/adb/modules/playintegrityfix/pif.prop` dengan mekanisme aliasing otomatis.
- **Fix Missing Zygisk Library:** Memasukkan pustaka native `arm64-v8a.so` berukuran 293 KB ke dalam paket zip instalasi.
- **Fix GMS Spoof Fallback:** Mencegah Google Play Services membaca identitas asli bawaan ROM (`Redmi/angelica`).

---

## [v1.1.0-blossom] - 2026-11-27
### Added
- **Built-in Clean Diagnostic Engine (`diag.sh`):** Laporan 1-file otomatis di `/sdcard/Download/sahal_diagnostic.txt` yang menyaring data vital tanpa sampah logcat.
- **Magisk Action Trigger Integration:** Tombol Action di Magisk kini sekaligus menjalankan pembaruan fingerprint dan eksekusi diagnostik bersih.

---

## [v1.0.0-blossom] - 2026-11-26
### Initial Release
- Rilis perdana modul all-in-one khusus Redmi 9C (Helio G35 / MT6765G - Android 14 Blossom).
- Menyatukan fungsionalitas Play Integrity Fix dan TEE KeyStore redirection.
- Menghapus background loop `aswatcher` untuk menghemat RAM dan menjaga CPU 0% lag di prosesor hemat daya.
