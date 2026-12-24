enum CargoStatus {
  registered,
  warehouse,
  inTransit,
  arrived,
  delivered,
}

extension CargoStatusExtension on CargoStatus {
  String get label {
    switch (this) {
      case CargoStatus.registered:
        return 'Бүртгүүлсэн';
      case CargoStatus.warehouse:
        return 'Агуулахад ирсэн';
      case CargoStatus.inTransit:
        return 'Тээвэрлэж байна';
      case CargoStatus.arrived:
        return 'УБ-д ирсэн';
      case CargoStatus.delivered:
        return 'Олгосон';
    }
  }
}