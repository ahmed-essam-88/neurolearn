import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:neurolearn/auth.dart';
import 'package:neurolearn/main.dart';
import 'package:neurolearn/screens/auth_screen.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  test('firebase error codes map to stable keys', () {
    expect(AuthService.friendly('EMAIL_EXISTS'), 'exists');
    expect(AuthService.friendly('INVALID_LOGIN_CREDENTIALS'), 'invalid');
    expect(AuthService.friendly('WEAK_PASSWORD : Password should be at least 6 characters'), 'weak');
    expect(AuthService.friendly('SOMETHING_NEW'), 'unknown');
  });

  test('session persists and signs out', () async {
    SharedPreferences.setMockInitialValues({'auth_email': 'a@b.co', 'auth_id': 'tok', 'auth_refresh': 'r', 'auth_ver': true});
    final a = AuthService();
    await a.load();
    expect(a.signedIn, true);
    expect(a.emailVerified, true);
    await a.signOut();
    final b = AuthService();
    await b.load();
    expect(b.signedIn, false);
  });

  testWidgets('auth screen validates input without network', (t) async {
    SharedPreferences.setMockInitialValues({});
    await auth.signOut();
    await t.pumpWidget(const MaterialApp(home: AuthScreen()));
    await t.enterText(find.byType(TextField).first, 'notanemail');
    await t.tap(find.widgetWithText(FilledButton, 'Sign in'));
    await t.pump();
    expect(find.text('That email address looks wrong.'), findsOneWidget);
    await t.enterText(find.byType(TextField).first, 'a@b.co');
    await t.enterText(find.byType(TextField).last, '123');
    await t.tap(find.widgetWithText(FilledButton, 'Sign in'));
    await t.pump();
    expect(find.text('Password must be at least 6 characters.'), findsOneWidget);
  });
}
