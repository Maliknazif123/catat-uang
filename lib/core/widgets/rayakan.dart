// Animasi kecil + getar halus saat sesuatu berhasil (catatan tersimpan,
// tagihan dibayar). Muncul sebentar di tengah layar lalu hilang sendiri,
// dan tidak menghalangi sentuhan.

import 'dart:math' as math;

import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../theme/app_theme.dart';
import 'koko.dart';

/// [meriah] = ada hujan koin (untuk cicilan lunas).
void rayakan(BuildContext context, {required String teks, bool meriah = false}) {
  if (meriah) {
    HapticFeedback.mediumImpact();
  } else {
    HapticFeedback.lightImpact();
  }
  // Hormati setelan "Hapus animasi" di HP.
  if (MediaQuery.maybeDisableAnimationsOf(context) ?? false) return;
  final overlay = Overlay.maybeOf(context, rootOverlay: true);
  if (overlay == null) return;
  late final OverlayEntry entri;
  entri = OverlayEntry(
    builder: (_) => _Perayaan(teks: teks, meriah: meriah, onSelesai: () => entri.remove()),
  );
  overlay.insert(entri);
}

class _Perayaan extends StatefulWidget {
  const _Perayaan({required this.teks, required this.meriah, required this.onSelesai});
  final String teks;
  final bool meriah;
  final VoidCallback onSelesai;

  @override
  State<_Perayaan> createState() => _PerayaanState();
}

class _PerayaanState extends State<_Perayaan> with SingleTickerProviderStateMixin {
  late final _c = AnimationController(
    vsync: this,
    duration: Duration(milliseconds: widget.meriah ? 1800 : 1300),
  )..forward().whenComplete(widget.onSelesai);

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);
    // 0-20%: membesar memantul, 20-75%: diam, 75-100%: memudar.
    final skala = CurvedAnimation(
      parent: _c,
      curve: const Interval(0, 0.25, curve: Curves.elasticOut),
    );
    final pudar = Tween(begin: 1.0, end: 0.0).animate(CurvedAnimation(parent: _c, curve: const Interval(0.75, 1)));
    return IgnorePointer(
      child: AnimatedBuilder(
        animation: _c,
        builder: (context, _) => Stack(
          children: [
            Center(
              child: Opacity(
                opacity: pudar.value,
                child: Transform.scale(
                  scale: 0.4 + 0.6 * skala.value,
                  child: Container(
                    padding: const EdgeInsets.fromLTRB(20, 18, 20, 16),
                    decoration: BoxDecoration(
                      color: tema.colorScheme.surfaceContainerHigh,
                      borderRadius: BorderRadius.circular(28),
                      boxShadow: const [BoxShadow(color: Color(0x33000000), blurRadius: 24, offset: Offset(0, 8))],
                    ),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Stack(
                          clipBehavior: Clip.none,
                          children: [
                            const Koko(ukuran: 72),
                            Positioned(
                              right: -6,
                              bottom: -2,
                              child: Container(
                                padding: const EdgeInsets.all(3),
                                decoration: BoxDecoration(
                                  color: tema.colorScheme.primary,
                                  shape: BoxShape.circle,
                                  border: Border.all(color: tema.colorScheme.surfaceContainerHigh, width: 2),
                                ),
                                child: Icon(Icons.check_rounded, size: 18, color: tema.colorScheme.onPrimary),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 10),
                        ConstrainedBox(
                          constraints: const BoxConstraints(maxWidth: 220),
                          child: Text(
                            widget.teks,
                            textAlign: TextAlign.center,
                            style: tema.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
            // Koin memancar di atas kartu.
            if (widget.meriah) Positioned.fill(child: CustomPaint(painter: _HujanKoin(_c.value))),
          ],
        ),
      ),
    );
  }
}

/// Koin-koin kecil yang memancar dari tengah lalu jatuh.
class _HujanKoin extends CustomPainter {
  _HujanKoin(this.t);
  final double t;

  @override
  void paint(Canvas canvas, Size size) {
    final acak = math.Random(11);
    final pusat = size.center(Offset.zero);
    final alpha = (1 - t).clamp(0.0, 1.0);
    for (var i = 0; i < 26; i++) {
      final sudut = acak.nextDouble() * 2 * math.pi;
      final laju = 180 + acak.nextDouble() * 260;
      final p = pusat + Offset(math.cos(sudut) * laju * t, math.sin(sudut) * laju * t - 160 * t + 520 * t * t);
      final r = 6 + acak.nextDouble() * 5;
      canvas.drawCircle(p, r, Paint()..color = const Color(0xFFE9A313).withValues(alpha: alpha));
      canvas.drawCircle(p, r * 0.72, Paint()..color = warnaKoin.withValues(alpha: alpha));
    }
  }

  @override
  bool shouldRepaint(_HujanKoin lama) => lama.t != t;
}
