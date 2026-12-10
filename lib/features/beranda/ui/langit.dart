// Latar langit di header beranda: berubah mengikuti jam (pagi, siang, sore,
// malam) dan cuaca (cerah, berawan, hujan) kalau fitur cuaca dinyalakan.

import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../../cuaca/domain/cuaca.dart';

export '../../cuaca/domain/cuaca.dart';

enum WaktuHari { pagi, siang, sore, malam }

WaktuHari waktuHari(DateTime s) {
  if (s.hour >= 5 && s.hour < 11) return WaktuHari.pagi;
  if (s.hour >= 11 && s.hour < 15) return WaktuHari.siang;
  if (s.hour >= 15 && s.hour < 18) return WaktuHari.sore;
  return WaktuHari.malam;
}

/// Gradasi tema digeser sedikit sesuai waktu: sore lebih hangat, malam lebih gelap.
LinearGradient gradasiWaktu(LinearGradient dasar, WaktuHari waktu, Cuaca cuaca) {
  Color campur(Color c) {
    var hasil = switch (waktu) {
      WaktuHari.malam => Color.lerp(c, const Color(0xFF0E1433), 0.72)!,
      WaktuHari.sore => Color.lerp(c, const Color(0xFFFF8A4C), 0.28)!,
      _ => c,
    };
    if (cuaca != Cuaca.cerah) {
      hasil = Color.lerp(hasil, const Color(0xFF5B6878), cuaca == Cuaca.hujan ? 0.35 : 0.2)!;
    }
    return hasil;
  }

  return LinearGradient(
    begin: dasar.begin,
    end: dasar.end,
    stops: dasar.stops,
    colors: [for (final c in dasar.colors) campur(c)],
  );
}

/// Gambar langit yang bergerak pelan (awan bergeser, hujan turun, bintang
/// berkelip). Animasi berhenti sendiri saat beranda tidak terlihat atau
/// saat "Hapus animasi" di setelan aksesibilitas HP dinyalakan.
class LatarLangit extends StatefulWidget {
  const LatarLangit({super.key, required this.waktu, this.cuaca = Cuaca.cerah, this.animasi = true});
  final WaktuHari waktu;
  final Cuaca cuaca;
  final bool animasi;

  @override
  State<LatarLangit> createState() => _LatarLangitState();
}

class _LatarLangitState extends State<LatarLangit> with SingleTickerProviderStateMixin {
  // Satu putaran = 60 detik, lalu mulus mengulang dari awal.
  late final _gerak = AnimationController(vsync: this, duration: const Duration(seconds: 60));

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _atur();
  }

  @override
  void didUpdateWidget(LatarLangit lama) {
    super.didUpdateWidget(lama);
    _atur();
  }

  void _atur() {
    final boleh = widget.animasi && !MediaQuery.disableAnimationsOf(context);
    if (boleh && !_gerak.isAnimating) {
      _gerak.repeat();
    } else if (!boleh && _gerak.isAnimating) {
      _gerak.stop();
    }
  }

  @override
  void dispose() {
    _gerak.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) =>
      RepaintBoundary(child: CustomPaint(painter: _PelukisLangit(widget.waktu, widget.cuaca, _gerak)));
}

class _PelukisLangit extends CustomPainter {
  _PelukisLangit(this.waktu, this.cuaca, this.fase) : super(repaint: fase);
  final WaktuHari waktu;
  final Cuaca cuaca;

  /// 0..1, satu putaran animasi.
  final Animation<double> fase;
  double get _t => fase.value;

  /// Goyangan halus yang mulus mengulang (k = berapa kali per putaran).
  double _ayun(int k, [double geser = 0]) => math.sin(2 * math.pi * (_t * k + geser));

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final pusat = Offset(w - 62, 52);
    final malam = waktu == WaktuHari.malam;

    if (malam) _bintang(canvas, size);

    if (cuaca != Cuaca.hujan) {
      if (malam) {
        _bulan(canvas, pusat);
      } else {
        // Matahari pagi/sore lebih rendah, siang paling tinggi.
        final y = switch (waktu) {
          WaktuHari.siang => 34.0,
          WaktuHari.pagi => 56.0,
          _ => 64.0,
        };
        _matahari(canvas, Offset(w - 62, y), waktu == WaktuHari.sore);
      }
    }

    switch (cuaca) {
      case Cuaca.cerah:
        _awan(canvas, Offset(w - 175 + 16 * _ayun(2), 150), 0.7, malam ? 0.10 : 0.18);
        _awan(canvas, Offset(w * 0.28 + 12 * _ayun(3, 0.3), 40), 0.5, malam ? 0.06 : 0.12);
      case Cuaca.berawan:
        // Awan menutupi sebagian bulan/matahari, bergeser pelan bolak-balik.
        _awan(canvas, pusat + Offset(-10 + 14 * _ayun(2), 24), 1.15, 0.55);
        _awan(canvas, Offset(w - 190 + 18 * _ayun(3, 0.5), 140), 0.8, 0.30);
        _awan(canvas, Offset(w * 0.3 + 12 * _ayun(2, 0.25), 44), 0.6, 0.18);
      case Cuaca.hujan:
        _hujan(canvas, size);
        _awan(canvas, pusat + Offset(-20 + 10 * _ayun(2), 4), 1.3, 0.5);
        _awan(canvas, Offset(w - 200 + 14 * _ayun(3, 0.4), 120), 0.9, 0.35);
    }
  }

  void _matahari(Canvas canvas, Offset p, bool sore) {
    final warna = sore ? const Color(0xFFFFB347) : const Color(0xFFFFD54F);
    for (final (r, a) in [(78.0, 0.10), (60.0, 0.16), (46.0, 0.24)]) {
      canvas.drawCircle(p, r, Paint()..color = warna.withValues(alpha: a));
    }
    // Sinar
    final sinar = Paint()
      ..color = warna.withValues(alpha: 0.45)
      ..strokeWidth = 4
      ..strokeCap = StrokeCap.round;
    for (var i = 0; i < 8; i++) {
      final s = i * math.pi / 4 + _t * 2 * math.pi;
      final arah = Offset(math.cos(s), math.sin(s));
      canvas.drawLine(p + arah * 40, p + arah * (50 + 3 * _ayun(30, i / 8)), sinar);
    }
    canvas.drawCircle(p, 30, Paint()..color = warna.withValues(alpha: 0.9));
  }

  void _bulan(Canvas canvas, Offset p) {
    const warna = Color(0xFFFFF3C4);
    for (final (r, a) in [(64.0, 0.06), (48.0, 0.10)]) {
      canvas.drawCircle(p, r, Paint()..color = warna.withValues(alpha: a));
    }
    // Bulan sabit: lingkaran dikurangi lingkaran yang bergeser.
    final sabit = Path.combine(
      PathOperation.difference,
      Path()..addOval(Rect.fromCircle(center: p, radius: 28)),
      Path()..addOval(Rect.fromCircle(center: p + const Offset(13, -9), radius: 24)),
    );
    canvas.drawPath(sabit, Paint()..color = warna.withValues(alpha: 0.92));
  }

  void _bintang(Canvas canvas, Size size) {
    final acak = math.Random(7); // tetap sama setiap digambar
    final cat = Paint()..color = Colors.white;
    for (var i = 0; i < 26; i++) {
      final o = Offset(acak.nextDouble() * size.width, acak.nextDouble() * size.height * 0.75);
      final r = 0.8 + acak.nextDouble() * 1.4;
      final dasar = 0.25 + acak.nextDouble() * 0.45;
      final kelip = 0.65 + 0.35 * _ayun(12 + i % 7, acak.nextDouble());
      canvas.drawCircle(o, r, cat..color = Colors.white.withValues(alpha: dasar * kelip));
    }
  }

  void _awan(Canvas canvas, Offset p, double s, double alpha) {
    final cat = Paint()..color = Colors.white.withValues(alpha: alpha);
    final bentuk = Path()
      ..addRRect(RRect.fromRectAndRadius(Rect.fromLTWH(p.dx - 50 * s, p.dy, 100 * s, 26 * s), Radius.circular(13 * s)))
      ..addOval(Rect.fromCircle(center: p + Offset(-18 * s, 2 * s), radius: 20 * s))
      ..addOval(Rect.fromCircle(center: p + Offset(14 * s, -4 * s), radius: 27 * s));
    canvas.drawPath(bentuk, cat);
  }

  void _hujan(Canvas canvas, Size size) {
    final acak = math.Random(3);
    final cat = Paint()
      ..strokeWidth = 2
      ..strokeCap = StrokeCap.round;
    for (var i = 0; i < 34; i++) {
      // 90 kali jatuh per putaran (sekitar 1,5 tinggi header per detik).
      final tinggi = size.height + 20;
      final y = (acak.nextDouble() * tinggi + _t * tinggi * 90) % tinggi - 20;
      final x = acak.nextDouble() * size.width + (y / tinggi) * -10;
      cat.color = Colors.white.withValues(alpha: 0.15 + acak.nextDouble() * 0.2);
      canvas.drawLine(Offset(x, y), Offset(x - 5, y + 14), cat);
    }
  }

  @override
  bool shouldRepaint(_PelukisLangit lama) => lama.waktu != waktu || lama.cuaca != cuaca || lama.fase != fase;
}
