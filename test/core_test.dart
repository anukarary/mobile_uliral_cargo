import 'package:flutter_test/flutter_test.dart';

import 'package:mobile_uliral_cargo/core/tariff.dart';
import 'package:mobile_uliral_cargo/core/cargo_rules.dart';
import 'package:mobile_uliral_cargo/core/validators.dart';
import 'package:mobile_uliral_cargo/core/access_rules.dart';
import 'package:mobile_uliral_cargo/models/cargo_status.dart';

void main() {
  group('Tariff tests', () {
    test('Student tariff is 2600', () {
      expect(Tariff.rate, 2600);
    });

    test('2.5 kg costs 6500', () {
      expect(Tariff.calculate(2.5), 6500);
    });

    test('Minimum price is 3000', () {
      expect(Tariff.calculate(0.5), 3000);
    });

    test('Price is rounded correctly', () {
      expect(Tariff.calculate(1.234), 3208);
    });

    test('Zero weight is invalid', () {
      expect(Tariff.isValidWeight(0), false);
    });

    test('Weight above 1000 is invalid', () {
      expect(Tariff.isValidWeight(1001), false);
    });

    test('Infinite and NaN weights are invalid', () {
      expect(
        Tariff.isValidWeight(double.infinity),
        false,
      );

      expect(
        Tariff.isValidWeight(double.nan),
        false,
      );
    });
  });

  group('Cargo status tests', () {
    test('Registered moves to warehouse', () {
      expect(
        CargoRules.nextStatus(CargoStatus.registered),
        CargoStatus.warehouse,
      );
    });

    test('Only warehouse cargo can be weighed', () {
      expect(
        CargoRules.canWeigh(CargoStatus.warehouse),
        true,
      );

      expect(
        CargoRules.canWeigh(CargoStatus.registered),
        false,
      );
    });

    test('Cargo without weight cannot enter transit', () {
      expect(
        CargoRules.canAdvance(
          CargoStatus.warehouse,
          null,
        ),
        false,
      );
    });

    test('Weighed cargo can enter transit', () {
      expect(
        CargoRules.canAdvance(
          CargoStatus.warehouse,
          2.5,
        ),
        true,
      );
    });

    test('Delivered cargo cannot advance', () {
      expect(
        CargoRules.nextStatus(CargoStatus.delivered),
        isNull,
      );

      expect(
        CargoRules.canAdvance(
          CargoStatus.delivered,
          2.5,
        ),
        false,
      );
    });
  });

  group('Validator tests', () {
    test('Valid phone number', () {
      expect(
        Validators.phone('99112233'),
        isNull,
      );
    });

    test('Invalid phone number', () {
      expect(
        Validators.phone('12345678'),
        isNotNull,
      );
    });

    test('Short password is invalid', () {
      expect(
        Validators.password('12345'),
        isNotNull,
      );
    });

    test('Valid tracking code', () {
      expect(
        Validators.trackingCode('CN23456879'),
        isNull,
      );
    });

    test('Tracking code cannot contain special characters', () {
      expect(
        Validators.trackingCode('CN23@45678'),
        isNotNull,
      );
    });
  });

  group('Role access tests', () {
    test('Guest cannot access admin page', () {
      expect(
        AccessRules.redirect(
          path: '/admin',
          isInitialized: true,
          isLoggedIn: false,
          isAdmin: false,
        ),
        '/login',
      );
    });

    test('Customer cannot access admin cargo page', () {
      expect(
        AccessRules.redirect(
          path: '/admin/cargo/123',
          isInitialized: true,
          isLoggedIn: true,
          isAdmin: false,
        ),
        '/customer',
      );
    });

    test('Admin cannot access customer page', () {
      expect(
        AccessRules.redirect(
          path: '/customer',
          isInitialized: true,
          isLoggedIn: true,
          isAdmin: true,
        ),
        '/admin',
      );
    });
  });
}