// Daftar ikon yang bisa dipilih untuk kategori.
//
// Ikon disimpan di database sebagai teks (misal "makan"), lalu diubah
// menjadi ikon di sini. Kalau mau menambah pilihan ikon, cukup tambah
// baris baru di [ikonKategori].

import 'package:material_ui/material_ui.dart';

import '../database/app_database.dart';

const Map<String, IconData> ikonKategori = {
  'makan': Icons.ramen_dining_rounded,
  'transport': Icons.directions_bus_rounded,
  'belanja': Icons.shopping_bag_rounded,
  'tagihan': Icons.receipt_long_rounded,
  'cicilan': Icons.credit_card_rounded,
  'lainnya': Icons.category_rounded,
  'gaji': Icons.payments_rounded,
  'bonus': Icons.card_giftcard_rounded,
  'kopi': Icons.local_cafe_rounded,
  'jajan': Icons.icecream_rounded,
  'rumah': Icons.home_rounded,
  'kesehatan': Icons.medical_services_rounded,
  'pendidikan': Icons.school_rounded,
  'hiburan': Icons.movie_rounded,
  'game': Icons.sports_esports_rounded,
  'pulsa': Icons.phone_android_rounded,
  'listrik': Icons.bolt_rounded,
  'air': Icons.water_drop_rounded,
  'bensin': Icons.local_gas_station_rounded,
  'parkir': Icons.local_parking_rounded,
  'anak': Icons.child_care_rounded,
  'hadiah': Icons.redeem_rounded,
  'sedekah': Icons.volunteer_activism_rounded,
  'investasi': Icons.trending_up_rounded,
  'tabungan': Icons.savings_rounded,
  'hewan': Icons.pets_rounded,
  'olahraga': Icons.fitness_center_rounded,
  'kecantikan': Icons.spa_rounded,
  'pakaian': Icons.checkroom_rounded,
  'liburan': Icons.beach_access_rounded,
};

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
  0xFF757575,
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
        color: warna.withValues(alpha: 0.15),
        borderRadius: BorderRadius.circular(ukuran * 0.36),
      ),
      child: Icon(ikonKategori[kategori.ikon] ?? Icons.category_rounded, color: warna, size: ukuran * 0.55),
    );
  }
}

/// Pilihan kategori berbentuk kotak-kotak (grid) dengan ikon besar.
class GridKategori extends StatelessWidget {
  const GridKategori({super.key, required this.daftar, required this.dipilih, required this.onPilih, this.onTambah});

  final List<KategoriData> daftar;
  final int? dipilih;
  final ValueChanged<int> onPilih;
  final VoidCallback? onTambah;

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);
    Widget kotak({
      Key? key,
      required Widget ikon,
      required String label,
      required bool aktif,
      required Color warna,
      required VoidCallback onTap,
    }) {
      return Semantics(
        key: key,
        button: true,
        selected: aktif,
        child: InkWell(
          borderRadius: BorderRadius.circular(18),
          onTap: onTap,
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 150),
            padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 4),
            decoration: BoxDecoration(
              color: aktif ? warna.withValues(alpha: 0.14) : Colors.transparent,
              borderRadius: BorderRadius.circular(18),
              border: Border.all(color: aktif ? warna : Colors.transparent, width: 2),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                ikon,
                const SizedBox(height: 6),
                Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  textAlign: TextAlign.center,
                  style: tema.textTheme.labelMedium?.copyWith(fontWeight: aktif ? FontWeight.w700 : FontWeight.w500),
                ),
              ],
            ),
          ),
        ),
      );
    }

    // Tinggi kotak ikut ukuran huruf HP, supaya nama kategori tidak terpotong.
    final tinggiLabel = MediaQuery.textScalerOf(context).scale(tema.textTheme.labelMedium?.fontSize ?? 12) * 1.45;
    return GridView(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 4,
        mainAxisSpacing: 4,
        crossAxisSpacing: 4,
        // padding 16 + garis tepi 4 + ikon 44 + jarak 6 + label
        mainAxisExtent: 70 + tinggiLabel,
      ),
      children: [
        for (final k in daftar)
          kotak(
            key: ValueKey('kategori-${k.nama}'),
            ikon: IkonKategori(kategori: k, ukuran: 44),
            label: k.nama,
            aktif: dipilih == k.id,
            warna: Color(k.warna),
            onTap: () => onPilih(k.id),
          ),
        if (onTambah != null)
          kotak(
            ikon: Container(
              width: 44,
              height: 44,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: tema.colorScheme.outlineVariant, width: 1.5),
              ),
              child: Icon(Icons.add_rounded, color: tema.colorScheme.onSurfaceVariant),
            ),
            label: 'Baru',
            aktif: false,
            warna: tema.colorScheme.primary,
            onTap: onTambah!,
          ),
      ],
    );
  }
}
