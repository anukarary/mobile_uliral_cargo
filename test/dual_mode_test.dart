import 'package:flutter_test/flutter_test.dart';

import 'package:mobile_uliral_cargo/core/app_mode.dart';
import 'package:mobile_uliral_cargo/core/formatters.dart';
import 'package:mobile_uliral_cargo/core/cargo_rules.dart';
import 'package:mobile_uliral_cargo/core/validators.dart';
import 'package:mobile_uliral_cargo/models/cargo_status.dart';

void main() {
  test('First launch uses Local', () {
    expect(AppMode.parseMode(null), DataMode.local);
  });

  test('Saved Firebase preference is recognized', () {
    expect(AppMode.parseMode('firebase'), DataMode.firebase);
  });

  test('Invalid preference falls back to Local', () {
    expect(AppMode.parseMode('unknown'), DataMode.local);
  });

  test('Firebase cannot be selected if initialization failed', () async {
    AppMode.setFirebaseAvailability(false);
    await expectLater(AppMode.select(DataMode.firebase), throwsException);
    expect(AppMode.current, DataMode.local);
  });

  test('Money is grouped for display', () {
    expect(Formatters.money(6500), '6,500 ₮');
    expect(Formatters.money(2600000), '2,600,000 ₮');
    expect(Formatters.money(0), '0 ₮');
  });

  test('All statuses advance in order', () {
    for (var i = 0; i < CargoStatus.values.length - 1; i++) {
      expect(
        CargoRules.nextStatus(CargoStatus.values[i]),
        CargoStatus.values[i + 1],
      );
    }
    expect(CargoRules.nextStatus(CargoStatus.delivered), isNull);
  });

  test('Oversized inputs are rejected in both modes', () {
    expect(Validators.name(List.filled(101, 'a').join()), isNotNull);
    expect(Validators.description(List.filled(1001, 'a').join()), isNotNull);
  });
}
