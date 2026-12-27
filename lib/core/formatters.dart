class Formatters {
  static String money(int value) {
    final digits = value.toString();
    return '${digits.replaceAllMapped(
      RegExp(r'\B(?=(\d{3})+(?!\d))'),
      (_) => ',',
    )} ₮';
  }
}
