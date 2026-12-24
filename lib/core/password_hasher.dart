import 'dart:convert';
import 'dart:math';
import 'package:crypto/crypto.dart';
import 'package:flutter/foundation.dart';

class PasswordHasher {
  static String createSalt() {
    final random = Random.secure();

    return base64Encode(
      List.generate(16, (_) => random.nextInt(256)),
    );
  }

  static Future<String> hashPassword(
    String password,
    String salt,
  ) {
    return compute(_hash, (password, salt));
  }
}

String _hash((String, String) input) {
  final hmac = Hmac(sha256, utf8.encode(input.$1));
  final salt = base64Decode(input.$2);

  var u = hmac.convert([...salt, 0, 0, 0, 1]).bytes;
  final result = List<int>.of(u);

  for (int i = 1; i < 120000; i++) {
    u = hmac.convert(u).bytes;

    for (int j = 0; j < result.length; j++) {
      result[j] ^= u[j];
    }
  }

  return base64Encode(result);
}