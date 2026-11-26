# Sahal Integrity Pro 🚀

[![Magisk](https://img.shields.io/badge/Magisk-v26%2B%20%2F%20Alpha-orange.svg)](https://github.com/topjohnwu/Magisk)
[![Android](https://img.shields.io/badge/Android-14%20(Upside%20Down%20Cake)-green.svg)](https://developer.android.com/about/versions/14)
[![Target](https://img.shields.io/badge/Device-Redmi%209C%20(MT6765G%20%2F%20Blossom)-blue.svg)]()
[![Status](https://img.shields.io/badge/Play%20Protect-Certified-brightgreen.svg)]()

> **Custom All-in-One Play Integrity & Hardware Keystore TEE Architecture** dirancang khusus untuk **Redmi 9C / MT6765G (Helio G35)** yang menjalankan Android 14 (Blossom / RisingOS). Menggabungkan keunggulan Play Integrity Fix dan TEE KeyStore redirection dengan performa tinggi, zero-lag, anti-mount-leak, dan sistem diagnostik 1-file.

---

## 🌟 Fitur Unggulan ("OP" Architecture)

1. **Anti-Blank Verdict `[]` (Smart Attestation Routing):**
   * Mencegah Google Play Services menerima keybox usang yang masuk dalam daftar cabut (*Google Revocation List*).
   * Menjamin sertifikasi Google Play Store berstatus **"Perangkat Bersertifikasi"** (*Certified*).
2. **Dynamic Path Virtualization (Anti-Hardcode):**
   * Pustaka native C/C++ Zygisk secara otomatis di-resolve melalui *Dynamic Path Resolver*, sehingga modul ini portabel dan dapat dipasang di perangkat mana saja tanpa keterikatan nama folder.
3. **Zero-Lag & Hemat Baterai (MT6765G Optimized):**
   * Menghilangkan proses loop tak terhingga yang membebani CPU hemat daya MediaTek Helio G35 (Cortex-A53). Beban CPU saat idle adalah **0.0%**.
4. **Clean Diagnostic Engine (Bebas Log Sampah):**
   * Menghasilkan laporan diagnostik 1-file otomatis di `/sdcard/Download/sahal_diagnostic.txt` yang hanya menyaring data esensial (keamanan prop, status mount Shamiko, modul aktif, dan log attestation).
5. **Android System Notification Dialog:**
   * Notifikasi status bar real-time melalui Android Notification Manager (`cmd notification post`) yang memberikan umpan balik visual saat boot dan saat aksi dilakukan.
6. **Harmonisasi Penuh dengan Zygisk Next, Shamiko & HMA-OSS:**
   * Beroperasi secara mulus berdampingan dengan Shamiko (unmount mount Magisk menjadi 0) dan HMA-OSS (menyembunyikan package visibility aplikasi terlarang).

---

## 📁 Struktur Modul

```text
sahal_integrity_pro/
├── bin/
│   └── arm64-v8a/
│       ├── asfetch          # Rustls lightweight async fingerprint fetcher
│       └── resetprop        # Native Rust stealthy system property setter
├── lib/
│   └── arm64-v8a/
│       ├── libTEESimulator.so # TEE KeyMint/Keystore2 native redirection
│       ├── libcertgen.so      # On-the-fly certificate chain builder
│       └── libinject.so       # Binder IPC injection hook
├── zygisk/
│   ├── arm64-v8a.so         # Zygisk native in-memory build hook
│   └── armeabi-v7a.so
├── webroot/                 # Dashboard WebUI untuk Magisk & KSU WebUI
├── action.sh                # 1-Click Action & OTA Self-Updater
├── customize.sh             # Magisk installer & conflict resolver
├── diag.sh                  # Clean Diagnostic Engine
├── post-fs-data.sh          # Early-boot bootloader hiding & path virtualization
├── service.sh               # Late-boot certified prop injection & notification
├── pif.prop                 # Certified Pixel 6a release profile
├── target.txt               # App redirection list
├── module.prop              # Metadata & Magisk updateJson integration
├── CHANGELOG.md             # Catatan rilis dan evolusi modul
└── BUGFIX_HISTORY.md        # Rekam jejak investigasi bug teknis
```

---

## 🚀 Panduan Pemasangan

1. Unduh rilis terbaru berkas zip dari [Releases](https://github.com/arbdevai/sahal-integrity-pro/releases).
2. Buka aplikasi **Magisk** -> tab **Modul** -> **Pasang dari penyimpanan**.
3. Pilih berkas `sahal-integrity-pro.zip`.
4. Setelah instalasi selesai, buka **Pengaturan Magisk** -> **Konfigurasi DenyList** -> centang **Layanan Google Play (`com.google.android.gms`)**.
5. Bersihkan cache Layanan Google Play dan Google Play Store.
6. **Reboot HP**.

---

## 📊 Memeriksa Laporan Diagnostik
Setelah perangkat menyala, Anda dapat memeriksa laporan kesehatan sistem di:
`/sdcard/Download/sahal_diagnostic.txt`

---

## 📜 Lisensi & Kredit
* Dikembangkan oleh **Sahal & Antigravity**.
* Berdasarkan arsitektur open-source dari *PlayIntegrityFork (osm0sis & chiteroman)* dan *TEE-Simulator (JingMatrix)*.
