# Panduan rilis ke Play Store (AAB bertanda tangan)

Play Store meminta file **AAB** (Android App Bundle) yang sudah **ditandatangani**.
Tanda tangan ini membuktikan bahwa pembaruan aplikasi benar-benar dari Anda.

## 1. Buat keystore (sekali saja)

*Keystore* adalah file berisi kunci tanda tangan Anda. Anggap seperti stempel resmi.

1. Buat folder di luar proyek, misalnya `C:\Users\Administrator\keystore`.
   Jangan taruh di dalam folder proyek supaya tidak ikut ter-upload.
2. Buka PowerShell, lalu jalankan (satu baris):

   ```
   & "C:\Program Files\Android\Android Studio\jbr\bin\keytool.exe" -genkey -v -keystore C:\Users\Administrator\keystore\catat-uang-upload.jks -keyalg RSA -keysize 2048 -validity 10000 -alias upload
   ```

3. Anda akan ditanya:
   - **Password keystore** — buat password kuat, catat.
   - Nama, organisasi, kota, dll. — boleh diisi seadanya.
   - Terakhir ketik `yes`.

## 2. Hubungkan keystore ke proyek

1. Di folder `android`, salin `key.properties.contoh` menjadi `key.properties`.
2. Isi password dan lokasi file `.jks` tadi.
3. `key.properties` sudah otomatis diabaikan Git, jadi tidak akan ikut ke GitHub.

## 3. Simpan dengan aman (PENTING!)

- Simpan **file .jks + password** di **minimal dua tempat**, misalnya:
  pengelola password (Bitwarden/1Password/Google Password Manager) **dan**
  flashdisk atau Google Drive pribadi.
- **Jangan** kirim lewat chat, jangan unggah ke GitHub, jangan screenshot password.
- Aktifkan **Play App Signing** saat pertama kali unggah (bawaan Play Console).
  Dengan ini, kunci Anda hanya berfungsi sebagai *upload key*. Kalau suatu hari
  hilang, Anda bisa minta reset lewat Play Console, aplikasi tidak hilang.

## 4. Build AAB

Sebelum build, naikkan versi di `pubspec.yaml`, misalnya `version: 1.0.1+2`
(angka setelah `+` wajib naik setiap unggahan ke Play Store).

```
flutter build appbundle
```

Hasilnya ada di `build\app\outputs\bundle\release\app-release.aab`.
File inilah yang diunggah ke Play Console.

## 5. Sebelum rilis pertama

- **ID aplikasi** (`applicationId` di `android/app/build.gradle.kts`) adalah
  `id.catatuang.app`. ID ini **tidak bisa diganti** setelah rilis. Kalau saat
  unggah Play Console bilang ID sudah dipakai orang lain, ganti sedikit
  (misal `id.catatuang.harian`) sebelum rilis pertama. Ganti juga
  `targetPackage` dan `targetClass` di `android/app/src/main/res/xml/pintasan.xml`.
- Target SDK sudah **36 (Android 16)**, sesuai syarat Play Store sejak 31 Agustus 2026.
- Aplikasi **tidak** meminta izin *exact alarm*, jadi tidak perlu mengisi formulir
  izin khusus. Izin yang dipakai: notifikasi, "jalan setelah HP dinyalakan ulang"
  (untuk menjadwalkan ulang pengingat), serta internet dan lokasi perkiraan
  (khusus fitur "Latar ikut cuaca", bawaan mati).
- Formulir **Keamanan Data** di Play Console: karena fitur cuaca mengirim lokasi
  perkiraan ke Open-Meteo, isi:
  - Data dikumpulkan: **Lokasi → Lokasi perkiraan**.
  - Diproses sementara (*ephemeral*): **Ya**. Opsional: **Ya** (pengguna bisa memilih).
  - Tujuan: **Fungsi aplikasi**. Dibagikan: **Tidak** (Open-Meteo hanya penyedia layanan).
  - Data dienkripsi saat dikirim: **Ya** (HTTPS).
  - Data keuangan: **tidak** dikumpulkan (tetap di HP).
  Baca ulang petunjuk resmi di Play Console saat mengisi, karena aturannya bisa berubah.

## Kebijakan privasi

Play Console meminta **link kebijakan privasi** (menu *Konten aplikasi → Kebijakan privasi*).
Isi halamannya ada di [docs/kebijakan-privasi.html](kebijakan-privasi.html). Halaman ini harus
bisa dibuka publik, misalnya lewat Google Sites, GitHub Pages (repo publik), atau
artefak Claude yang dibagikan secara publik.

## Ikon dan layar pembuka

Gambar sumber ada di `assets/ikon/`. Setelah menggantinya, jalankan:

```
dart run flutter_launcher_icons
dart run flutter_native_splash:create
```
