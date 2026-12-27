import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';

import 'package:mobile_uliral_cargo/core/app_mode.dart';
import 'package:mobile_uliral_cargo/providers/auth_provider.dart';
import 'package:mobile_uliral_cargo/widgets/auth_form.dart';

void main() {
  testWidgets('Login shows both storage modes', (tester) async {
    AppMode.setFirebaseAvailability(false);
    await tester.pumpWidget(
      ChangeNotifierProvider(
        create: (_) => AuthProvider(),
        child: const MaterialApp(home: AuthForm(isRegister: false)),
      ),
    );
    expect(find.text('Local (SQLite)'), findsOneWidget);
    expect(find.text('Firebase'), findsOneWidget);
    expect(find.text('Утасны дугаар'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
