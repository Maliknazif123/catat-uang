// Membuat bingkai-bingkai animasi latar langit untuk pratinjau GIF:
//   flutter test --run-skipped test/tangkapan/animasi_test.dart
@Tags(['tangkapan'])
library;

import 'dart:io';
import 'dart:ui' as ui;

import 'package:catat_uang/core/theme/app_theme.dart';
import 'package:catat_uang/core/widgets/rayakan.dart';
import 'package:catat_uang/features/beranda/ui/langit.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

Future<void> _muatFont() async {
  final loader = FontLoader('PlusJakartaSans');
  for (final w in ['Regular', 'Medium', 'SemiBold', 'Bold']) {
    loader.addFont(Future.value(ByteData.sublistView(File('assets/fonts/PlusJakartaSans-$w.ttf').readAsBytesSync())));
  }
  await loader.load();
  final root = Platform.environment['FLUTTER_ROOT'] ?? '/home/user/flutter';
  final ikon = FontLoader('MaterialIcons')
    ..addFont(
      Future.value(
        ByteData.sublistView(
          File('$root/bin/cache/artifacts/material_fonts/MaterialIcons-Regular.otf').readAsBytesSync(),
        ),
      ),
    );
  await ikon.load();
}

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

  for (final (nama, teks, meriah) in [('tercatat', 'Tercatat! ✨', false), ('lunas', 'Lunas! 🎉', true)]) {
    testWidgets('bingkai rayakan $nama', (tester) async {
      await tester.runAsync(_muatFont);
      debugDisableShadows = false;
      addTearDown(() => debugDisableShadows = true);
      tester.view.physicalSize = const Size(360 * 2, 520 * 2);
      tester.view.devicePixelRatio = 2;
      addTearDown(tester.view.reset);
      final kunci = GlobalKey();
      late BuildContext ctx;
      await tester.pumpWidget(
        RepaintBoundary(
          key: kunci,
          child: MaterialApp(
            debugShowCheckedModeBanner: false,
            theme: buatTema(Brightness.light, TemaWarna.mint),
            home: Scaffold(
              body: Builder(
                builder: (c) {
                  ctx = c;
                  return const SizedBox.expand();
                },
              ),
            ),
          ),
        ),
      );
      rayakan(ctx, teks: teks, meriah: meriah);
      final folder = Directory('test/tangkapan/gambar/animasi/rayakan-$nama')..createSync(recursive: true);
      for (var i = 0; i < 24; i++) {
        await tester.pump(const Duration(milliseconds: 80));
        final batas = kunci.currentContext!.findRenderObject()! as RenderRepaintBoundary;
        await tester.runAsync(() async {
          final gambar = await batas.toImage(pixelRatio: 1);
          final data = await gambar.toByteData(format: ui.ImageByteFormat.png);
          File('${folder.path}/${i.toString().padLeft(3, '0')}.png').writeAsBytesSync(data!.buffer.asUint8List());
        });
      }
      await tester.pumpAndSettle();
    });
  }
}
