class AccessRules {
  static String? redirect({
    required String path,
    required bool isInitialized,
    required bool isLoggedIn,
    required bool isAdmin,
  }) {
    if (!isInitialized) {
      return path == '/loading' ? null : '/loading';
    }

    if (!isLoggedIn) {
      if (path == '/login' || path == '/register') {
        return null;
      }

      return '/login';
    }

    final home = isAdmin ? '/admin' : '/customer';

    if (path != home && !path.startsWith('$home/')) {
      return home;
    }

    return null;
  }
}