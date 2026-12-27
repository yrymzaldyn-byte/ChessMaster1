import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

void main() {
  test('English and Arabic ARB files have identical message keys', () {
    final en = jsonDecode(
      File('lib/l10n/app_en.arb').readAsStringSync(),
    ) as Map<String, dynamic>;
    final ar = jsonDecode(
      File('lib/l10n/app_ar.arb').readAsStringSync(),
    ) as Map<String, dynamic>;

    final enKeys = en.keys.where((key) => !key.startsWith('@@')).toSet();
    final arKeys = ar.keys.where((key) => !key.startsWith('@@')).toSet();

    expect(arKeys.difference(enKeys), isEmpty);
    expect(enKeys.difference(arKeys), isEmpty);
    expect(en['@@locale'], 'en');
    expect(ar['@@locale'], 'ar');
  });
}
