// Format tanggal berbahasa Indonesia.

import 'package:intl/intl.dart';

/// Kamis, 10 Des 2026
String tanggalPanjang(DateTime t) => DateFormat('EEEE, d MMM y', 'id_ID').format(t);

/// 10 Des 2026
String tanggalPendek(DateTime t) => DateFormat('d MMM y', 'id_ID').format(t);

/// Desember 2026
String bulanTahun(DateTime t) => DateFormat('MMMM y', 'id_ID').format(t);

/// Hanya tanggalnya (jam dibuang), supaya mudah dibandingkan.
DateTime hariSaja(DateTime t) => DateTime(t.year, t.month, t.day);

/// "Hari ini", "Kemarin", atau tanggal panjang.
String labelHari(DateTime t, {DateTime? sekarang}) {
  final hariIni = hariSaja(sekarang ?? DateTime.now());
  final selisih = hariIni.difference(hariSaja(t)).inDays;
  if (selisih == 0) return 'Hari ini';
  if (selisih == 1) return 'Kemarin';
  return tanggalPanjang(t);
}
