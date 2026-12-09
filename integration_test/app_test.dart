// ignore_for_file: deprecated_member_use

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:apk_farhan/pages/home_page.dart';
import 'package:apk_farhan/pages/welcome_page.dart';
import 'package:apk_farhan/state/account_state.dart';
import 'package:apk_farhan/state/theme_state.dart';
import 'package:provider/provider.dart';
import '../test/helpers/fakes.dart';

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('alur registrasi, Home, dan logout berjalan end-to-end', (
    tester,
  ) async {
    final account = makeAccount();
    await tester.pumpWidget(
      MultiProvider(
        providers: [
          ChangeNotifierProvider.value(value: account),
          ChangeNotifierProvider.value(
            value: ThemeState(FakeSettingsStorage()),
          ),
        ],
        child: MaterialApp(
          home: Consumer<AccountState>(
            builder: (context, state, child) {
              return state.isLoggedIn ? const HomePage() : const WelcomePage();
            },
          ),
        ),
      ),
    );
    // 1. Welcome -> Register
    await tester.tap(find.byKey(const Key('welcome_register')));
    await tester.pumpAndSettle();
    // 2. Isi form dan daftar
    await _enterText(tester, const Key('register_name'), 'Budi Santoso');
    await _enterText(tester, const Key('register_nim'), '22A0000001');
    await _enterText(tester, const Key('register_email'), 'budi@mail.com');
    await _enterText(tester, const Key('register_password'), 'Rahasia123');
    await _enterText(
      tester,
      const Key('register_confirm_password'),
      'Rahasia123',
    );
    final submitButton = find.byKey(const Key('register_submit'));
    await tester.ensureVisible(submitButton);
    await tester.pumpAndSettle();
    await tester.tap(submitButton);
    await tester.pumpAndSettle();
    // 3. Home menampilkan data hasil registrasi
    expect(find.text('Hello, Budi Santoso!'), findsOneWidget);
    // 4. Logout melalui Drawer
    await tester.tap(find.byTooltip('Open navigation menu'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Keluar'));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(ElevatedButton, 'Keluar'));
    await tester.pumpAndSettle();
    // 5. Kembali ke Welcome
    expect(find.byKey(const Key('welcome_register')), findsOneWidget);
  });
}

Future<void> _enterText(WidgetTester tester, Key key, String value) async {
  final field = find.byKey(key);
  await tester.ensureVisible(field);
  await tester.pumpAndSettle();
  await tester.enterText(field, value);
}
