import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:apk_farhan/pages/register_page.dart';

import '../helpers/fakes.dart';

Future<void> fillForm(WidgetTester tester) async {
  await tester.enterText(
    find.byKey(const Key('register_name')),
    'Budi Santoso',
  );
  await tester.enterText(find.byKey(const Key('register_nim')), '22A0000001');
  await tester.enterText(
    find.byKey(const Key('register_email')),
    'budi@mail.com',
  );
  await tester.enterText(
    find.byKey(const Key('register_password')),
    'Rahasia123',
  );
  await tester.enterText(
    find.byKey(const Key('register_confirm_password')),
    'Rahasia123',
  );
}

Future<void> submit(WidgetTester tester) async {
  final btn = find.byKey(const Key('register_submit'));
  await tester.ensureVisible(btn);
  await tester.pumpAndSettle();
  await tester.tap(btn);
  await tester.pumpAndSettle();
}

void main() {
  late FakeAuthService auth;
  late FakeProfileService profiles;

  setUp(() {
    auth = FakeAuthService();
    profiles = FakeProfileService();
  });

  Future<void> openRegister(WidgetTester tester) async {
    tester.view.physicalSize = const Size(800, 1600);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final account = makeAccount(auth: auth, profiles: profiles);
    await tester.pumpWidget(
      buildTestApp(home: launcher(const RegisterPage()), account: account),
    );
    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();
  }

  testWidgets('form kosong gagal validasi dan tidak mendaftar', (tester) async {
    await openRegister(tester);
    await submit(tester);
    final form = tester.state<FormState>(find.byType(Form));
    expect(form.validate(), isFalse);
    expect(find.byType(RegisterPage), findsOneWidget);
    expect(auth.signedIn, isNull);
  });

  testWidgets('data valid mendaftar dan menutup halaman', (tester) async {
    await openRegister(tester);
    await fillForm(tester);
    await submit(tester);
    expect(auth.signedIn?.email, 'budi@mail.com');
    expect(profiles.store['uid-budi@mail.com']?.name, 'Budi Santoso');
    expect(find.byType(RegisterPage), findsNothing);
  });

  testWidgets('email sudah terdaftar menampilkan pesan', (tester) async {
    auth.errorCode = 'email-already-in-use';
    await openRegister(tester);
    await fillForm(tester);
    await submit(tester);
    expect(find.text('Email sudah terdaftar'), findsOneWidget);
    expect(find.byType(RegisterPage), findsOneWidget);
  });
}   