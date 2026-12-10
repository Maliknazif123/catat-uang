// Koko si Koin: maskot aplikasi Catat Uang.
//
// Digambar langsung dengan kode (CustomPainter), jadi tidak perlu file
// gambar dan tetap tajam di semua ukuran layar.

import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../theme/app_theme.dart';

/// Ekspresi wajah Koko.
enum EkspresiKoko {
  /// Senyum dengan mata tertutup bahagia (^ ^).
  senang,

  /// Senyum biasa dengan mata bulat.
  biasa,

  /// Khawatir: mulut datar dan setetes keringat.
  khawatir,

  /// Kaget: mulut bulat (dipakai kalau anggaran terlampaui).
  kaget,
}

class Koko extends StatelessWidget {
  const Koko({super.key, this.ukuran = 56, this.ekspresi = EkspresiKoko.senang});

  final double ukuran;
  final EkspresiKoko ekspresi;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: 'Koko si Koin',
      image: true,
      child: SizedBox.square(
        dimension: ukuran,
        child: CustomPaint(painter: _PelukisKoko(ekspresi)),
      ),
    );
  }
}

class _PelukisKoko extends CustomPainter {
  _PelukisKoko(this.ekspresi);
  final EkspresiKoko ekspresi;

  static const _tepi = Color(0xFFE9A313);
  static const _dalam = Color(0xFFFFD465);
  static const _tinta = Color(0xFF5B3A00);
  static const _pipi = Color(0x66FF7A8A);

  @override
  void paint(Canvas canvas, Size size) {
    final s = size.width;
    final c = Offset(s / 2, s / 2);
    final r = s * 0.46;

    // Bayangan lembut di bawah.
    canvas.drawOval(
      Rect.fromCenter(center: Offset(c.dx, s * 0.97), width: s * 0.6, height: s * 0.07),
      Paint()..color = const Color(0x22000000),
    );
    // Badan koin: lingkaran luar, dalam, dan kilau.
    canvas.drawCircle(c, r, Paint()..color = _tepi);
    canvas.drawCircle(c.translate(0, -s * 0.015), r * 0.9, Paint()..color = warnaKoin);
    canvas.drawCircle(
      c.translate(0, -s * 0.015),
      r * 0.76,
      Paint()
        ..color = _dalam
        ..style = PaintingStyle.stroke
        ..strokeWidth = s * 0.025,
    );
    canvas.drawArc(
      Rect.fromCircle(center: c.translate(0, -s * 0.015), radius: r * 0.62),
      math.pi * 1.1,
      math.pi * 0.35,
      false,
      Paint()
        ..color = Colors.white.withValues(alpha: 0.7)
        ..style = PaintingStyle.stroke
        ..strokeCap = StrokeCap.round
        ..strokeWidth = s * 0.045,
    );

    final tinta = Paint()
      ..color = _tinta
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeWidth = s * 0.04;
    final mataY = s * 0.47;
    final mataX = s * 0.13;

    // Mata
    if (ekspresi == EkspresiKoko.senang) {
      for (final dx in [-mataX, mataX]) {
        final p = Path()
          ..moveTo(c.dx + dx - s * 0.05, mataY + s * 0.015)
          ..quadraticBezierTo(c.dx + dx, mataY - s * 0.05, c.dx + dx + s * 0.05, mataY + s * 0.015);
        canvas.drawPath(p, tinta);
      }
    } else {
      final isi = Paint()..color = _tinta;
      for (final dx in [-mataX, mataX]) {
        canvas.drawCircle(Offset(c.dx + dx, mataY), s * 0.035, isi);
        canvas.drawCircle(Offset(c.dx + dx + s * 0.012, mataY - s * 0.012), s * 0.011,
            Paint()..color = Colors.white);
      }
    }

    // Pipi merona
    for (final dx in [-s * 0.22, s * 0.22]) {
      canvas.drawOval(
        Rect.fromCenter(center: Offset(c.dx + dx, s * 0.58), width: s * 0.12, height: s * 0.07),
        Paint()..color = _pipi,
      );
    }

    // Mulut
    final mulutY = s * 0.6;
    switch (ekspresi) {
      case EkspresiKoko.senang:
      case EkspresiKoko.biasa:
        final p = Path()
          ..moveTo(c.dx - s * 0.08, mulutY)
          ..quadraticBezierTo(c.dx, mulutY + s * 0.09, c.dx + s * 0.08, mulutY);
        canvas.drawPath(p, tinta);
      case EkspresiKoko.khawatir:
        final p = Path()
          ..moveTo(c.dx - s * 0.07, mulutY + s * 0.03)
          ..quadraticBezierTo(c.dx - s * 0.035, mulutY, c.dx, mulutY + s * 0.03)
          ..quadraticBezierTo(c.dx + s * 0.035, mulutY + s * 0.06, c.dx + s * 0.07, mulutY + s * 0.03);
        canvas.drawPath(p, tinta);
        // Tetes keringat
        final tetes = Path()
          ..moveTo(s * 0.8, s * 0.22)
          ..quadraticBezierTo(s * 0.86, s * 0.32, s * 0.8, s * 0.35)
          ..quadraticBezierTo(s * 0.74, s * 0.32, s * 0.8, s * 0.22);
        canvas.drawPath(tetes, Paint()..color = const Color(0xFF7CC8FF));
      case EkspresiKoko.kaget:
        canvas.drawOval(
          Rect.fromCenter(center: Offset(c.dx, mulutY + s * 0.025), width: s * 0.08, height: s * 0.1),
          Paint()..color = _tinta,
        );
    }
  }

  @override
  bool shouldRepaint(_PelukisKoko old) => old.ekspresi != ekspresi;
}
