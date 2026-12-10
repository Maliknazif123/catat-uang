import 'package:catat_uang/core/format/rupiah.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';

void main() {
  setUpAll(() => initializeDateFormatting('id_ID'));

  test('format rupiah', () {
    expect(rupiah(1250000), 'Rp1.250.000');
    expect(rupiah(0), 'Rp0');
    expect(angka(15000), '15.000');
  });

  test('baca nominal', () {
    expect(bacaNominal('1.250.000'), 1250000);
    expect(bacaNominal(''), isNull);
  });

  test('pemisah ribuan saat mengetik', () {
    final f = PemisahRibuanFormatter();
    TextEditingValue ketik(String s) =>
        f.formatEditUpdate(TextEditingValue.empty, TextEditingValue(text: s));
    expect(ketik('1250000').text, '1.250.000');
    expect(ketik('0005').text, '5');
    expect(ketik('').text, '');
  });
}
