// Jenis cuaca yang digambar di latar beranda.

enum Cuaca { cerah, berawan, hujan }

/// Mengubah kode cuaca WMO (dipakai Open-Meteo) menjadi 3 jenis sederhana.
/// https://open-meteo.com/en/docs (bagian "WMO Weather interpretation codes")
Cuaca cuacaDariKode(int kode) {
  if (kode <= 1) return Cuaca.cerah; // 0 cerah, 1 hampir cerah
  if ((kode >= 51 && kode <= 67) || (kode >= 80 && kode <= 82) || kode >= 95) return Cuaca.hujan;
  return Cuaca.berawan; // 2-3 berawan, 45-48 kabut, salju, dll.
}
