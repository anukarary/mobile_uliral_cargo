class Validators {
  static String? name(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Нэрээ оруулна уу';
    }
    return null;
  }

  static String? phone(String? value) {
    if (value == null ||
        !RegExp(r'^[6-9][0-9]{7}$').hasMatch(value.trim())) {
      return 'Утасны дугаар буруу байна';
    }
    return null;
  }

  static String? password(String? value) {
    if (value == null || value.length < 6) {
      return 'Нууц үг 6-аас багагүй тэмдэгттэй байна';
    }
    return null;
  }
}