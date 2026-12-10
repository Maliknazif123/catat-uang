// Daftar ikon yang bisa dipilih untuk kategori.
//
// Ikon disimpan di database sebagai teks (misal "makan"), lalu diubah
// menjadi ikon di sini. Kalau mau menambah pilihan ikon, cukup tambah
// baris baru di [ikonKategori].

import 'package:material_ui/material_ui.dart';

import '../database/app_database.dart';

const Map<String, IconData> ikonKategori = {
  'makan': Icons.restaurant,
  'transport': Icons.directions_bus,
  'belanja': Icons.shopping_bag,
  'tagihan': Icons.receipt_long,
  'cicilan': Icons.credit_card,
  'lainnya': Icons.category,
  'gaji': Icons.payments,
  'bonus': Icons.card_giftcard,
  'kopi': Icons.local_cafe,
  'rumah': Icons.home,
  'kesehatan': Icons.medical_services,
  'pendidikan': Icons.school,
  'hiburan': Icons.movie,
  'pulsa': Icons.phone_android,
  'listrik': Icons.bolt,
  'air': Icons.water_drop,
  'bensin': Icons.local_gas_station,
  'anak': Icons.child_care,
  'hadiah': Icons.redeem,
  'sedekah': Icons.volunteer_activism,
  'investasi': Icons.trending_up,
  'hewan': Icons.pets,
};

/// Pilihan warna untuk kategori buatan sendiri.
const List<int> warnaKategori = [
  0xFFEF6C00, 0xFF1E88E5, 0xFF8E24AA, 0xFFE53935, 0xFF6D4C41,
  0xFF2E7D32, 0xFF00897B, 0xFFF9A825, 0xFFD81B60, 0xFF3949AB,
  0xFF546E7A, 0xFF757575,
];

/// Kotak bersudut bulat berwarna berisi ikon kategori.
class IkonKategori extends StatelessWidget {
  const IkonKategori({super.key, required this.kategori, this.ukuran = 40});

  final KategoriData kategori;
  final double ukuran;

  @override
  Widget build(BuildContext context) {
    var warna = Color(kategori.warna);
    // Di mode gelap, warna dibuat lebih terang supaya ikon tetap jelas.
    if (Theme.of(context).brightness == Brightness.dark) {
      warna = Color.lerp(warna, Colors.white, 0.35)!;
    }
    return Container(
      width: ukuran,
      height: ukuran,
      decoration: BoxDecoration(
        color: warna.withValues(alpha: 0.16),
        borderRadius: BorderRadius.circular(ukuran * 0.32),
      ),
      child: Icon(
        ikonKategori[kategori.ikon] ?? Icons.category,
        color: warna,
        size: ukuran * 0.55,
      ),
    );
  }
}
