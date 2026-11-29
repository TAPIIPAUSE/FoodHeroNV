import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:foodhero/pages/inventory/inventory.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  testWidgets('inventory renders without overflow at phone sizes',
      (tester) async {
    SharedPreferences.setMockInitialValues({});
    const phoneSizes = [
      Size(320, 568),
      Size(375, 667),
      Size(430, 932),
      Size(844, 390),
    ];

    for (final size in phoneSizes) {
      await tester.binding.setSurfaceSize(size);
      await tester.pumpWidget(
        const MaterialApp(home: Inventory()),
      );
      await tester.pumpAndSettle();

      expect(tester.takeException(), isNull, reason: 'Screen size: $size');
    }

    await tester.binding.setSurfaceSize(null);
  });
}
