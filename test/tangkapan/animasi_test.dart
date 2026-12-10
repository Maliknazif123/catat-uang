// Membuat bingkai-bingkai animasi latar langit untuk pratinjau GIF:
//   flutter test --run-skipped test/tangkapan/animasi_test.dart
@Tags(['tangkapan'])
library;

import 'dart:io';
import 'dart:ui' as ui;

import 'package:catat_uang/core/theme/app_theme.dart';
import 'package:catat_uang/features/beranda/ui/langit.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  for (final (nama, waktu, cuaca) in [
    ('malam-hujan', WaktuHari.malam, Cuaca.hujan),
    ('malam-berawan', WaktuHari.malam, Cuaca.berawan),
    ('pagi-cerah', WaktuHari.pagi, Cuaca.cerah),
  ]) {
    testWidgets('bingkai $nama', (tester) async {
      tester.view.physicalSize = const Size(400 * 2, 240 * 2);
      tester.view.devicePixelRatio = 2;
      addTearDown(tester.view.reset);
      final kunci = GlobalKey();
      final gradasi = gradasiWaktu(
        LinearGradient(begin: Alignment.topLeft, end: Alignment.bottomRight, colors: TemaWarna.mint.gradasi),
        waktu,
        cuaca,
      );
      await tester.pumpWidget(
        RepaintBoundary(
          key: kunci,
          child: DecoratedBox(
            decoration: BoxDecoration(gradient: gradasi),
            child: LatarLangit(waktu: waktu, cuaca: cuaca),
          ),
        ),
      );
      final folder = Directory('test/tangkapan/gambar/animasi/$nama')..createSync(recursive: true);
      for (var i = 0; i < 40; i++) {
        await tester.pump(const Duration(milliseconds: 100));
        final batas = kunci.currentContext!.findRenderObject()! as RenderRepaintBoundary;
        await tester.runAsync(() async {
          final gambar = await batas.toImage(pixelRatio: 2);
          final data = await gambar.toByteData(format: ui.ImageByteFormat.png);
          File('${folder.path}/${i.toString().padLeft(3, '0')}.png').writeAsBytesSync(data!.buffer.asUint8List());
        });
      }
      await tester.pumpWidget(const SizedBox());
    });
  }
}
