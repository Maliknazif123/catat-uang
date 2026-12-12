// Palet warna kategori (tanpa Flutter, supaya bisa dipakai juga oleh database).

/// Pilihan warna untuk kategori buatan sendiri.
const List<int> warnaKategori = [
  0xFFEF6C00,
  0xFF1E88E5,
  0xFF8E24AA,
  0xFFE53935,
  0xFF6D4C41,
  0xFF2E7D32,
  0xFF00897B,
  0xFFF9A825,
  0xFFD81B60,
  0xFF3949AB,
  0xFF546E7A,
  0xFF7CB342,
  0xFF00ACC1,
  0xFF5E35B1,
  0xFFC0CA33,
  0xFF757575,
];

/// Warna pertama dari [warnaKategori] yang belum dipakai kategori lain,
/// supaya warna di grafik tidak kembar.
int warnaBelumDipakai(Iterable<int> terpakai) {
  final dipakai = terpakai.toSet();
  return warnaKategori.firstWhere((w) => !dipakai.contains(w), orElse: () => warnaKategori.first);
}
