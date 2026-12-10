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

/// Barang yang dipakai Koko, mengikuti cuaca dan waktu.
enum AksesoriKoko { tidakAda, payung, kacamata, topiTidur }

class Koko extends StatelessWidget {
  const Koko({super.key, this.ukuran = 56, this.ekspresi = EkspresiKoko.senang, this.aksesori = AksesoriKoko.tidakAda});

  final double ukuran;
  final EkspresiKoko ekspresi;
  final AksesoriKoko aksesori;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: 'Koko si Koin',
      image: true,
      child: SizedBox.square(
        dimension: ukuran,
        child: CustomPaint(painter: _PelukisKoko(ekspresi, aksesori)),
      ),
    );
  }
}

class _PelukisKoko extends CustomPainter {
  _PelukisKoko(this.ekspresi, this.aksesori);
  final EkspresiKoko ekspresi;
  final AksesoriKoko aksesori;

  static const _tepi = Color(0xFFE9A313);
  static const _dalam = Color(0xFFFFD465);
  static const _tinta = Color(0xFF5B3A00);
  static const _pipi = Color(0x66FF7A8A);

  @override
  void paint(Canvas canvas, Size size) {
    final s = size.width;
    final c = Offset(s / 2, s / 2);
    final r = s * 0.46;

    if (aksesori == AksesoriKoko.payung) _gagangPayung(canvas, s);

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
    if (aksesori == AksesoriKoko.kacamata) {
      _kacamata(canvas, s, c, mataX, mataY);
    } else if (ekspresi == EkspresiKoko.senang) {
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
        canvas.drawCircle(Offset(c.dx + dx + s * 0.012, mataY - s * 0.012), s * 0.011, Paint()..color = Colors.white);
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

    switch (aksesori) {
      case AksesoriKoko.payung:
        _kanopiPayung(canvas, s);
      case AksesoriKoko.topiTidur:
        _topiTidur(canvas, s);
      case AksesoriKoko.kacamata:
      case AksesoriKoko.tidakAda:
        break;
    }
  }

  // ---------- Aksesori ----------

  static const _merahPayung = Color(0xFFFF6B81);
  static const _merahTua = Color(0xFFE04862);

  /// Tongkat payung digambar di belakang koin, kailnya muncul di kanan bawah.
  void _gagangPayung(Canvas canvas, double s) {
    final cat = Paint()
      ..color = const Color(0xFF6D4C41)
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeWidth = s * 0.05;
    final p = Path()
      ..moveTo(s * 0.58, s * 0.08)
      ..lineTo(s * 0.84, s * 0.88)
      ..arcToPoint(Offset(s * 0.98, s * 0.86), radius: Radius.circular(s * 0.07), clockwise: false);
    canvas.drawPath(p, cat);
  }

  /// Kanopi payung menaungi kepala, sedikit miring.
  void _kanopiPayung(Canvas canvas, double s) {
    canvas.save();
    // Tegak lurus dengan tongkat (kemiringan tongkat ~0,32 radian).
    canvas.translate(s * 0.58, s * 0.08);
    canvas.rotate(0.32);
    final r = s * 0.54;
    // Bagian bawah kanopi bergelombang (4 lengkungan).
    final kanopi = Path()..moveTo(-r, 0);
    kanopi.arcToPoint(Offset(r, 0), radius: Radius.circular(r));
    const n = 4;
    final lebar = 2 * r / n;
    for (var k = 0; k < n; k++) {
      final x = r - k * lebar;
      kanopi.arcToPoint(Offset(x - lebar, 0), radius: Radius.circular(lebar / 2), clockwise: false);
    }
    kanopi.close();
    canvas.drawPath(kanopi, Paint()..color = _merahPayung);
    // Garis rusuk
    final rusuk = Paint()
      ..color = _merahTua
      ..style = PaintingStyle.stroke
      ..strokeWidth = s * 0.02;
    for (final x in [-r / 2, 0.0, r / 2]) {
      canvas.drawLine(Offset(0, -r), Offset(x, 0), rusuk);
    }
    // Kilau
    canvas.drawArc(
      Rect.fromCircle(center: Offset.zero, radius: r * 0.78),
      math.pi * 1.15,
      math.pi * 0.25,
      false,
      Paint()
        ..color = Colors.white.withValues(alpha: 0.55)
        ..style = PaintingStyle.stroke
        ..strokeCap = StrokeCap.round
        ..strokeWidth = s * 0.035,
    );
    // Ujung atas
    canvas.drawCircle(Offset(0, -r - s * 0.02), s * 0.03, Paint()..color = _merahTua);
    canvas.restore();
  }

  /// Kacamata hitam untuk siang yang terik.
  void _kacamata(Canvas canvas, double s, Offset c, double mataX, double mataY) {
    final hitam = Paint()..color = const Color(0xFF263238);
    for (final dx in [-mataX, mataX]) {
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromCenter(center: Offset(c.dx + dx, mataY + s * 0.005), width: s * 0.2, height: s * 0.13),
          Radius.circular(s * 0.05),
        ),
        hitam,
      );
      // Kilau lensa
      canvas.drawLine(
        Offset(c.dx + dx - s * 0.06, mataY - s * 0.01),
        Offset(c.dx + dx - s * 0.02, mataY - s * 0.035),
        Paint()
          ..color = Colors.white.withValues(alpha: 0.7)
          ..strokeWidth = s * 0.02
          ..strokeCap = StrokeCap.round,
      );
    }
    canvas.drawLine(
      Offset(c.dx - mataX + s * 0.1, mataY - s * 0.01),
      Offset(c.dx + mataX - s * 0.1, mataY - s * 0.01),
      hitam
        ..strokeWidth = s * 0.025
        ..style = PaintingStyle.stroke,
    );
  }

  /// Topi tidur biru dengan bola bulu di ujung, untuk malam hari.
  void _topiTidur(Canvas canvas, double s) {
    const biru = Color(0xFF5C6BC0);
    final topi = Path()
      ..moveTo(s * 0.18, s * 0.2)
      ..quadraticBezierTo(s * 0.42, -s * 0.2, s * 0.98, s * 0.02)
      ..quadraticBezierTo(s * 0.7, s * 0.05, s * 0.8, s * 0.2)
      ..close();
    canvas.drawPath(topi, Paint()..color = biru);
    // Lipatan putih di pangkal topi
    canvas.drawRRect(
      RRect.fromRectAndRadius(Rect.fromLTRB(s * 0.14, s * 0.14, s * 0.84, s * 0.25), Radius.circular(s * 0.055)),
      Paint()..color = Colors.white,
    );
    // Bola bulu
    canvas.drawCircle(Offset(s * 0.98, s * 0.04), s * 0.075, Paint()..color = Colors.white);
  }

  @override
  bool shouldRepaint(_PelukisKoko old) => old.ekspresi != ekspresi || old.aksesori != aksesori;
}
