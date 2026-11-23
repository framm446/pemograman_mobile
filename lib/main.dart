import 'package:flutter/material.dart';

import 'models/user.dart';
import 'pages/welcome_page.dart';

import 'package:apk_farhan/utils/app_colors.dart';

import 'state/account_state.dart';

import 'package:provider/provider.dart';

import 'state/theme_state.dart';
import 'storage/settings_storage.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final account = AccountState(seedAccount: MyApp.sampleUser);
  final theme = ThemeState(SettingsStorage());
  await Future.wait([account.load(), theme.load()]);
  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider.value(value: account),
        ChangeNotifierProvider.value(value: theme),
      ],
      child: const MyApp(),
    ),
  );
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});
  static const sampleUser = User(
    name: 'Farhan',
    email: 'farhan@gmail.com',
    nim: '241011044',
    password: 'flutter123',
    phone: '089604252886',
    age: 20,
    role: 'Mahasiswa',
  );
  @override
  Widget build(BuildContext context) {
    final themeMode = context.select<ThemeState, ThemeMode>((s) => s.mode);
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Profil Mahasiswa',
      theme: ThemeData(
        fontFamily: 'Poppins',
        colorScheme: ColorScheme.fromSeed(seedColor: AppColors.primary),
        inputDecorationTheme: const InputDecorationTheme(
          border: OutlineInputBorder(),
          filled: true,
        ),
        useMaterial3: true,
      ),
      darkTheme: ThemeData(
        brightness: Brightness.dark,
        useMaterial3: true,
        colorSchemeSeed: AppColors.primary,
      ), // Konfigurasi tema gelap
      themeMode: themeMode,
      home: const WelcomePage(),
    );
  }
}
