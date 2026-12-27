import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class CloudAuthRepository {
  final _auth = FirebaseAuth.instance;
  final _firestore = FirebaseFirestore.instance;

  String emailFromPhone(String phone) {
    return '${phone.trim()}@cargoflow.example';
  }

  Future<Map<String, dynamic>> register({
    required String name,
    required String phone,
    required String password,
  }) async {
    final credential =
        await _auth.createUserWithEmailAndPassword(
      email: emailFromPhone(phone),
      password: password,
    );

    final user = credential.user!;

    final profile = <String, dynamic>{
      'name': name.trim(),
      'phone': phone.trim(),
      'role': 'customer',
    };

    try {
      await _firestore
          .collection('users')
          .doc(user.uid)
          .set(profile);

      return {
        'uid': user.uid,
        ...profile,
      };
    } catch (_) {
      try {
        await user.delete();
      } finally {
        await _auth.signOut();
      }

      rethrow;
    }
  }

  Future<Map<String, dynamic>> login({
    required String phone,
    required String password,
  }) async {
    await _auth.signInWithEmailAndPassword(
      email: emailFromPhone(phone),
      password: password,
    );

    try {
      final profile = await getCurrentProfile();

      if (profile == null) {
        throw Exception('Firestore users collection-д хэрэглэгчийн мэдээлэл байхгүй байна.');
      }

      return profile;
    } catch (_) {
      await _auth.signOut();
      rethrow;
    }
  }

  Future<Map<String, dynamic>?> getCurrentProfile() async {
    final user = _auth.currentUser;

    if (user == null) return null;

    final document = await _firestore
        .collection('users')
        .doc(user.uid)
        .get(const GetOptions(source: Source.server));

    final data = document.data();

    if (data == null) return null;

    return {
      ...data,
      'uid': user.uid,
    };
  }

  String? get currentUid => _auth.currentUser?.uid;

  Future<void> logout() async {
    await _auth.signOut();
  }
}