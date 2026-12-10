# Catat Uang

Aplikasi Android sederhana untuk mencatat keuangan pribadi: pemasukan, pengeluaran,
tagihan, dan cicilan. Semua data tersimpan di HP (tanpa login, tanpa server).

## Cara menjalankan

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
    beranda/             Ringkasan bulan ini
    transaksi/           Catatan pemasukan & pengeluaran
    kategori/            Kelola kategori
    tagihan/             Tagihan & cicilan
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
