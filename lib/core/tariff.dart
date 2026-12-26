import 'dart:math';

class Tariff {
  static const String studentCode = '23B1NUM1791';

  static const int minimumPrice = 3000;

  static int get rate {
    final lastDigit = int.parse(
      studentCode[studentCode.length - 1],
    );

    return 2500 + lastDigit * 100;
  }

  static bool isValidWeight(double weight) {
    return weight.isFinite &&
        weight > 0 &&
        weight <= 1000;
  }

  static int calculate(double weight) {
    if (!isValidWeight(weight)) {
      throw ArgumentError('Жин 0-1000 кг хооронд байна.');
    }

    return max(minimumPrice, (weight * rate).round());
  }
}