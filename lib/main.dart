import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:firebase_core/firebase_core.dart';

import 'firebase_options.dart';
import 'app.dart';
import 'core/app_mode.dart';
import 'data/local/app_database.dart';
import 'providers/auth_provider.dart';

export 'app.dart' show MyApp;

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await AppMode.initialize();

  try {
    await Firebase.initializeApp(
      options: DefaultFirebaseOptions.currentPlatform,
    );
    AppMode.setFirebaseAvailability(true);
  } catch (error) {
    // A Firebase configuration failure must not block the SQLite demo.
    AppMode.setFirebaseAvailability(false);
    debugPrint('Firebase initialization unavailable: $error');
  }

  await AppDatabase.instance.database;
  runApp(
    ChangeNotifierProvider(
      create: (_) => AuthProvider()..initialize(),
      child: const MyApp(),
    ),
  );
}
