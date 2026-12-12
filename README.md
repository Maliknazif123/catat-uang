# Catat Uang

Aplikasi Android untuk mencatat keuangan pribadi dalam Rupiah: pemasukan, pengeluaran,
tagihan, cicilan, dan anggaran. Semua data tersimpan di HP, tanpa daftar akun dan
tanpa server. Ditemani **Koko si Koin** 🪙

**[🌐 Halaman web Catat Uang](https://maliknazif123.github.io/catat-uang/)** · **[▶ Coba demo langsung di browser](https://maliknazif123.github.io/catat-uang/demo/)**
(tidak perlu memasang apa pun; buka di HP atau laptop)

<p align="center">
  <img src="docs/media/demo.gif" width="300" alt="Video demo Catat Uang">
</p>

Video versi lebih tajam: [docs/media/demo.mp4](docs/media/demo.mp4)

## Download & coba di HP

| HP | Caranya |
|---|---|
| **Android** | **[⬇ Download CatatUang.apk](https://github.com/Maliknazif123/catat-uang/releases/download/apk-terbaru/CatatUang.apk)** (versi uji, sekitar 65 MB) |
| **iPhone** | Buka [demo web](https://maliknazif123.github.io/catat-uang/demo/) di Safari, ketuk **Bagikan → Tambahkan ke Layar Utama**. Muncul seperti aplikasi biasa. |

Cara pasang APK di Android:
1. Buka link download di atas lewat Chrome di HP, lalu ketuk **Download**.
2. Setelah selesai, ketuk berkasnya. Kalau muncul peringatan, pilih **Setelan → Izinkan dari sumber ini**.
3. Ketuk **Instal**. Kalau Play Protect bertanya, pilih **Tetap instal** (wajar untuk aplikasi
   yang belum ada di Play Store).

APK ini dibuat otomatis oleh GitHub Actions setiap ada perubahan di `main`
([halaman rilis](https://github.com/Maliknazif123/catat-uang/releases/tag/apk-terbaru)).
Ini versi uji: kalau nanti memasang versi Play Store, hapus dulu versi uji ini (cadangkan data
lewat menu Lainnya kalau perlu). Versi App Store belum ada karena butuh Mac dan akun Apple Developer.

## Video tutorial (1 menit)

<p align="center">
  <a href="docs/media/tutorial.mp4"><img src="docs/media/tutorial-sampul.jpg" width="260" alt="Video tutorial Catat Uang"></a>
</p>

Ketuk gambar di atas untuk memutar [video tutorial](docs/media/tutorial.mp4).
Suara narator dibuat dengan ElevenLabs.

## Tampilan

| Beranda | Mode gelap | Catat cepat | Tagihan |
|---|---|---|---|
| <img src="docs/media/beranda-terang.jpg" width="180"> | <img src="docs/media/beranda-gelap.jpg" width="180"> | <img src="docs/media/form-catat.jpg" width="180"> | <img src="docs/media/tagihan-terang.jpg" width="180"> |

| Anggaran | Rekap | Tema pink | Perkenalan |
|---|---|---|---|
| <img src="docs/media/anggaran-terang.jpg" width="180"> | <img src="docs/media/rekap.jpg" width="180"> | <img src="docs/media/beranda-pink.jpg" width="180"> | <img src="docs/media/perkenalan-1.jpg" width="180"> |

## Fitur

- **Catatan harian** dalam 3 ketukan: nominal → kategori → Simpan. Ada tombol nominal cepat (+5rb, +10rb, …).
- **Kategori** bawaan (Makan, Transport, Belanja, Tagihan, Cicilan, Lainnya) dan bisa tambah sendiri.
- **Tagihan & cicilan** bulanan/mingguan/sekali, lengkap dengan sisa tenor (misal 4 dari 6).
  Tombol **Sudah bayar** otomatis mencatat pengeluaran dan memajukan jatuh tempo.
- **Pengingat** H-3, H-1, dan hari H sekitar jam 08.00.
- **Beranda**: sisa uang bulan ini, grafik per kategori dan per minggu, tagihan terdekat,
  hari beruntun 🔥, dan perbandingan dengan bulan lalu.
- **Anggaran** per kategori dengan peringatan kalau hampir habis.
- **Rekap** bulanan per kategori.
- **Ekspor CSV** (Excel/Google Sheets) serta **backup & pulihkan**.
- Mode gelap, 4 pilihan warna tema, latar langit ikut jam/cuaca (opsional), widget layar utama.

## Tutorial singkat

1. **Pertama buka**: geser 3 layar perkenalan, lalu pilih *Nyalakan pengingat & mulai*
   supaya pengingat tagihan bisa muncul.
2. **Mencatat pengeluaran**: tekan tombol **+ Catat** → ketik nominal (atau tekan +10rb, +20rb)
   → pilih kategori → **Simpan**. Koko akan muncul bilang *Tercatat!* ✨
3. **Mencatat pemasukan**: di lembar yang sama, pilih tab **Pemasukan** di atas.
4. **Mengubah/menghapus catatan**: buka tab **Catatan**, ketuk catatannya untuk mengubah,
   atau geser ke kiri untuk menghapus (bisa dibatalkan).
5. **Menambah tagihan/cicilan**: tab **Tagihan** → **+ Tagihan** → isi nama, nominal, tanggal
   jatuh tempo, dan (untuk cicilan) jumlah tenor. Saat sudah dibayar, tekan **Sudah bayar**.
6. **Membuat anggaran**: tab **Anggaran** → pilih kategori di *Tambah anggaran* → isi batas per bulan.
7. **Melihat ke mana uang pergi**: di Beranda, tekan **Rekap**.
8. **Menyimpan data dengan aman**: tab **Lainnya** → **Buat backup**, lalu simpan file-nya
   ke Google Drive. Kalau ganti HP, pakai **Pulihkan dari backup**.
9. **Mengganti tampilan**: tab **Lainnya** → pilih Otomatis/Terang/Gelap dan warna tema.

> Versi demo di browser menyimpan data di browser itu saja. Notifikasi, widget, dan
> backup ke file hanya ada di aplikasi Android.

## Cara menjalankan (untuk pengembang)

1. Pastikan `flutter doctor` sudah hijau untuk Flutter dan Android.
2. Buka emulator dari Android Studio (Device Manager → tombol ▶), atau colok HP
   Android dengan *USB debugging* aktif.
3. Buka PowerShell di folder proyek ini, lalu jalankan:

   ```
   flutter pub get
   flutter run
   ```

Selama `flutter run` berjalan, tekan `r` untuk *hot reload* (perubahan kode langsung
tampil) dan `q` untuk berhenti.

## Menjalankan tes

```
flutter test
```

## Susunan folder

```
lib/
  main.dart              Titik awal aplikasi
  app.dart               Tema, bahasa, dan menu bawah
  core/                  Bagian yang dipakai bersama
    database/            Tabel & database (Drift/SQLite)
    format/              Format Rupiah dan tanggal
    theme/               Warna terang/gelap
    widgets/             Komponen tampilan kecil (ikon kategori, dll.)
  features/              Satu folder per fitur
    beranda/             Saldo bulan ini & grafik
    transaksi/           Catatan pemasukan & pengeluaran
    kategori/            Kelola kategori
    tagihan/             Tagihan & cicilan
    pengingat/           Notifikasi H-3, H-1, hari H
    anggaran/            Anggaran bulanan per kategori
    cadangan/            Ekspor CSV, backup & restore
    cuaca/               Latar ikut cuaca (opsional)
    perkenalan/          Layar perkenalan pertama kali
    demo/                Data contoh untuk versi web
    pengaturan/          Tema dan pengaturan lain
test/                    Tes otomatis
```

Setiap fitur dibagi menjadi:
- `data/`   cara menyimpan & membaca data (repository)
- `domain/` aturan/perhitungan murni (misal jadwal jatuh tempo)
- `ui/`     halaman dan tampilan

## Setelah mengubah tabel database

Kalau `lib/core/database/tables.dart` diubah, buat ulang kode database dengan:

```
dart run build_runner build
```

Lalu naikkan `schemaVersion` di `app_database.dart` dan tambahkan langkah migrasi.

## Rilis ke Play Store

Lihat [docs/RILIS.md](docs/RILIS.md) untuk membuat keystore dan build AAB.

## Demo web otomatis

Setiap perubahan yang di-*push* ke branch `main` otomatis dites dan diterbitkan ke
[halaman web](https://maliknazif123.github.io/catat-uang/) (sumbernya folder `situs/`), [demo](https://maliknazif123.github.io/catat-uang/demo/), dan [kebijakan privasi](https://maliknazif123.github.io/catat-uang/privasi/) lewat GitHub Actions
(`.github/workflows/web.yml`). Statusnya bisa dilihat di tab **Actions** di GitHub.

Mencoba versi web di komputer sendiri: `flutter run -d chrome`

## Gambar pratinjau desain

```
flutter test --run-skipped test/tangkapan --update-goldens
```

Gambar tersimpan di `test/tangkapan/gambar/`.

## Hak cipta

© 2026 Maliknazif123. Kode ini boleh dilihat dan dipelajari, tetapi tidak boleh disalin
untuk diterbitkan ulang sebagai aplikasi lain tanpa izin.
