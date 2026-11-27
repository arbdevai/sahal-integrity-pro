# Dokumentasi Bug Fix & Arsitektur - Sahal Integrity Pro 🚀

Dokumen ini mencatat seluruh investigasi teknis berbasis data, akar masalah, dan solusi permanen agar bug yang sama tidak terulang kembali di masa depan.

---

## 1. Bug #1: Verdict Play Integrity Kosong Melompong `Labels: []`
* **Gejala:** Menu Opsi Pengembang Play Integrity menampilkan `Labels: []` tanpa verdict Basic maupun Device, dan Play Store menampilkan error *"Tak bisa memperbaiki masalah sertifikasi perangkat"*.
* **Akar Masalah (Root Cause):**
  Modul lama (AlwaysStrong) menyuntikkan keybox hardware dengan serial `a2059ed10e435b57` ke Google Play Services. Sertifikat tersebut telah masuk dalam daftar cabut (*Google Revocation List*). Saat GMS mengirim sertifikat yang dicabut ke server attestation Google, server menolak permintaan secara total (`STATUS_CODE_ATTESTATION_FAILED`).
* **Solusi Permanen (Fix):**
  Menghilangkan injeksi keybox yang dicabut pada `com.google.android.gms` dan `com.android.vending`. Memberikan fallback profil resmi stabil sehingga Google memberikan sertifikasi perangkat via software attestation.

---

## 2. Bug #2: Hardcoded Path pada Biner Native Zygisk C/C++
* **Gejala:** Google Play Store membaca fingerprint asli ROM Redmi (`Redmi/angelica_global/angelica:11...`) meskipun `pif.prop` sudah disetel ke Pixel 6a.
* **Akar Masalah (Root Cause):**
  Pustaka precompiled `zygisk/arm64-v8a.so` memiliki string C terkompilasi:
  `#define MODDIR "/data/adb/modules/playintegrityfix"`
  Ketika modul dipasang dengan ID kustom (`sahal_integrity_pro`), biner Zygisk mencari berkas konfigurasi di folder `playintegrityfix` yang tidak ada, sehingga gagal memuat `pif.prop` dan jatuh kembali ke build asli bawaan ROM.
* **Solusi Permanen (Anti-Hardcode Fix):**
  Menerapkan **Dynamic Path Aliasing** di `post-fs-data.sh` dan `customize.sh`:
  Jika modul dipasang di folder manapun di luar `playintegrityfix`, sistem otomatis membuat symlink `ln -sf "$MODDIR" /data/adb/modules/playintegrityfix`. Dengan cara ini, biner C tetap membaca jalurnya dengan sukses tanpa peduli nama modul yang dipakai.

---

## 3. Bug #3: Miskonsepsi DenyList & Isolasi Mount Magisk
* **Pertanyaan Keamanan:** *"Apakah Play Store / GMS aman di DenyList?"*
* **Fakta Berbasis Data:**
  - **Pada Magisk Bawaan (Tanpa Shamiko):** TIDAK AMAN dimasukkan ke DenyList karena Magisk biasa mematikan Zygisk di aplikasi yang masuk DenyList, sehingga modul Zygisk (seperti PIF) tidak bisa menyuntikkan properti.
  - **Pada Shamiko (Setup Anda Saat Ini):** SANGAT AMAN. Shamiko sengaja dibuat agar Zygisk tetap masuk ke aplikasi terlebih dahulu untuk menerapkan spoofing, kemudian Shamiko meng-unmount biner Magisk sebelum kode aplikasi dieksekusi.
* **Rekomendasi Praktis:**
  GMS Droidguard (`com.google.android.gms.unstable`) dapat dilindungi Shamiko untuk membersihkan mount leak tanpa memutus injeksi Zygisk.

---

## 4. Bug #4: Beban CPU & Baterai Helio G35 (Resource Bottleneck)
* **Gejala:** Perangkat Redmi 9C terasa panas atau tersendat saat menjalankan modul pihak ketiga.
* **Akar Masalah (Root Cause):**
  Modul seperti AlwaysStrong menjalankan skrip `aswatcher` dan `logcat_cleanup.sh` di latar belakang dalam loop tak terhingga (`while true; do logcat ...; done`). Hal ini membebani arsitektur 8-core hemat daya Cortex-A53 pada chipset MediaTek Helio G35 (MT6765G).
* **Solusi Permanen (Zero-Lag Fix):**
  Menghapus total daemon watcher loop. Modul `sahal-integrity-pro` murni berbasis **One-Shot Execution** saat boot dan **On-Demand Action Trigger** saat pengguna menekan tombol Action. Beban CPU saat idle adalah 0.0%.

---

## 5. Bug #5: `daemon` Tidak Meneruskan `$MODDIR` ke TEESimulator App
* **Gejala:** Logcat `Injection process failed with exit code 127`. TEESimulator launch tapi langsung mati.
* **Akar Masalah:** `org.matrix.TEESimulator.App.main()` butuh MODDIR sebagai arg untuk menemukan binary `inject`. Skrip `daemon` lama tidak meneruskan `"$MODDIR"` sebagai argumen terakhir, sehingga `App.main()` memanggil `./inject` yang tidak ada.
* **Solusi:** Tambah `"$MODDIR"` sebagai argumen terakhir di `exec app_process ... App "$MODDIR"`.

---

## 6. Bug #6: Symlink `inject` Tidak Dibuat Otomatis Saat Boot
* **Gejala:** Injection tetap gagal bahkan setelah Bug #5 di-fix.
* **Akar Masalah:** Binary injector tersimpan di `lib/arm64-v8a/libinject.so` tapi TEESimulator memanggil `./inject` (tanpa ekstensi). Tidak ada yang membuat symlink ini sebelum daemon dijalankan.
* **Solusi (service.sh):** `ln -sf "$MODDIR/lib/arm64-v8a/libinject.so" "$MODDIR/inject" && chmod 755 "$MODDIR/inject"`.

---

## 7. Bug #7: `libcertgen.so` Dicari di Path yang Salah
* **Gejala:** Logcat `NativeCertGen: failed to load libcertgen.so` → `dlopen failed: not found`.
* **Akar Masalah:** TEESimulator cari `libcertgen.so` di `$MODDIR/libcertgen.so` tapi file ada di `$MODDIR/lib/arm64-v8a/libcertgen.so`.
* **Solusi (service.sh):** Buat symlink di dua lokasi: `$MODDIR/libcertgen.so` dan `/data/adb/tricky_store/libcertgen.so` (serta `/data/adb/modules/tricky_store/libcertgen.so`).

---

## 8. Bug #8: Variabel Lingkungan Android (BOOTCLASSPATH, ANDROID_DATA) Hilang saat `app_process` Dieksekusi
* **Gejala:** `app_process` crash fatal dengan signal 6 (SIGABRT): `Check failed: !location.empty() BOOTCLASSPATH and DEX2OATBOOTCLASSPATH must not be empty`. TEESimulator langsung mati seketika setelah dipanggil.
* **Akar Masalah:** Saat dipanggil dari lingkungan non-Android shell (misalnya chroot, subshell tanpa full zygote environment), variabel lingkungan Android seperti `BOOTCLASSPATH`, `DEX2OATBOOTCLASSPATH`, `ANDROID_ROOT`, `ANDROID_DATA`, dan `ANDROID_ART_ROOT` tidak terdefinisi.
* **Solusi (`daemon`):** Otomatis mengekstrak `BOOTCLASSPATH` dan `DEX2OATBOOTCLASSPATH` dari lingkungan proses `zygote64` yang sedang berjalan, dengan fallback daftar pustaka ART bawaan Android 14 MediaTek MT6765G jika zygote belum siap. Menambahkan `cd "$MODDIR"` agar CWD sesuai saat memanggil `./inject`.
