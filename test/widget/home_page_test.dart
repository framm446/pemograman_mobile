import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:apk_farhan/models/user.dart';
import 'package:apk_farhan/pages/home_page.dart';
import 'package:apk_farhan/state/account_state.dart';
import 'package:apk_farhan/state/theme_state.dart';

import '../helpers/fakes.dart';

Finder inDrawer(String text) =>
    find.descendant(of: find.byType(Drawer), matching: find.text(text));

void main() {
  late FakeAuthService auth;
  late AccountState account;

  setUp(() async {
    auth = FakeAuthService();
    final profiles = FakeProfileService();
    profiles.store['uid-budi@mail.com'] = const User(
      name: 'Budi Santoso',
      nim: '22A0000001',
      email: 'budi@mail.com',
      age: 20,
      role: 'Mahasiswa',
    );
    account = makeAccount(auth: auth, profiles: profiles);
    await account.login('budi@mail.com', 'rahasia1');
  });

  Future<void> openHome(WidgetTester tester) async {
    tester.view.physicalSize = const Size(800, 1600);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      buildTestApp(home: const HomePage(), account: account),
    );
  }

  Future<void> openDrawer(WidgetTester tester) async {
    await tester.tap(find.byTooltip('Open navigation menu'));
    await tester.pumpAndSettle();
  }

  testWidgets('menampilkan data pengguna dari state', (tester) async {
    await openHome(tester);
    expect(find.text('Hello, Budi Santoso!'), findsOneWidget);
    expect(find.text('22A0000001'), findsOneWidget);
    expect(find.text('budi@mail.com'), findsOneWidget);
  });

  testWidgets('Drawer menampilkan seluruh menu', (tester) async {
    await openHome(tester);
    await openDrawer(tester);
    expect(inDrawer('Home'), findsOneWidget);
    expect(inDrawer('Edit Profil'), findsOneWidget);
    expect(inDrawer('Riwayat Aktivitas'), findsOneWidget);
    expect(inDrawer('Data Cloud'), findsOneWidget);
    expect(inDrawer('Catatan Penting'), findsOneWidget);
    expect(inDrawer('Mode Gelap'), findsOneWidget);
    expect(inDrawer('Keluar'), findsOneWidget);
    expect(inDrawer('Pengaturan'), findsOneWidget);
  });

  testWidgets('Batal pada dialog tidak melakukan logout', (tester) async {
    await openHome(tester);
    await openDrawer(tester);
    await tester.tap(find.text('Keluar'));
    await tester.pumpAndSettle();
    expect(find.text('Konfirmasi Keluar'), findsOneWidget);
    await tester.tap(find.text('Batal'));
    await tester.pumpAndSettle();
    expect(find.text('Konfirmasi Keluar'), findsNothing);
    expect(account.isLoggedIn, isTrue);
    expect(auth.logoutCalls, 0);
  });
  testWidgets('Switch Mode Gelap mengubah ThemeState dan menyimpan', (
    tester,
  ) async {
    final storage = FakeSettingsStorage();
    final theme = ThemeState(storage);
    await tester.pumpWidget(
      buildTestApp(home: const HomePage(), account: account, theme: theme),
    );
    await tester.tap(find.byTooltip('Open navigation menu'));
    await tester.pumpAndSettle();
    expect(
      tester.widget<SwitchListTile>(find.byType(SwitchListTile)).value,
      isFalse,
    );
    await tester.tap(find.byType(SwitchListTile));
    await tester.pumpAndSettle();
    expect(theme.isDark, isTrue);
    expect(storage.dark, isTrue);
    expect(
      tester.widget<SwitchListTile>(find.byType(SwitchListTile)).value,
      isTrue,
    );
  });
  testWidgets('Keluar pada dialog memanggil logout', (tester) async {
    await openHome(tester);
    await openDrawer(tester);
    await tester.tap(find.text('Keluar'));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(ElevatedButton, 'Keluar'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));
    expect(auth.logoutCalls, 1);
    expect(account.isLoggedIn, isFalse);
  });
}
