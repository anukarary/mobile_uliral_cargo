import '../models/cargo_status.dart';

class CargoRules {
  static CargoStatus? nextStatus(CargoStatus status) {
    if (status == CargoStatus.delivered) {
      return null;
    }

    return CargoStatus.values[status.index + 1];
  }

  static bool canWeigh(CargoStatus status) {
    return status == CargoStatus.warehouse;
  }

  static bool canAdvance(
    CargoStatus status,
    double? weight,
  ) {
    if (status == CargoStatus.delivered) {
      return false;
    }

    if (status == CargoStatus.warehouse) {
      return weight != null &&
          weight.isFinite &&
          weight > 0 &&
          weight <= 1000;
    }

    return true;
  }
}