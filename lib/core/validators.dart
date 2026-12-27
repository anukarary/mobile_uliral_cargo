class Validators {
  static String? name(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Нэрээ оруулна уу';
    }
    if (value.trim().length > 100) return 'Нэр 100 тэмдэгтээс хэтрэхгүй.';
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
  
  static String? trackingCode(String? value) {
    if (value == null ||
        !RegExp(r'^[A-Za-z0-9]{8,20}$')
            .hasMatch(value.trim())) {
      return 'Трак код 8–20 латин үсэг, тоотой байна';
    }
    return null;
  }

  static String? description(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Барааны тайлбар оруулна уу';
    }
    if (value.trim().length > 1000) return 'Тайлбар 1000 тэмдэгтээс хэтрэхгүй.';
    return null;
  }
}