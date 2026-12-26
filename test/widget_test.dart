import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:mobile_uliral_cargo/models/cargo.dart';
import 'package:mobile_uliral_cargo/models/cargo_status.dart';
import 'package:mobile_uliral_cargo/widgets/cargo_card.dart';

void main() {
  testWidgets(
    'Cargo card displays cargo information',
    (WidgetTester tester) async {
      final cargo = Cargo(
        id: '1',
        userId: '1',
        trackingCode: 'CN23456879',
        description: 'Цамц',
        weight: 2.5,
        price: 6500,
        status: CargoStatus.warehouse,
        createdAt: DateTime(2026, 12, 27),
      );

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: CargoCard(cargo: cargo),
          ),
        ),
      );

      expect(
        find.text('CN23456879'),
        findsOneWidget,
      );

      expect(
        find.text('Цамц'),
        findsOneWidget,
      );

      expect(
        find.text(cargo.status.label),
        findsOneWidget,
      );
    },
  );
}