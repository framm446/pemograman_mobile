import 'package:flutter/material.dart';
import 'models/user.dart';
import 'pages/welcome_page.dart';
import 'package:apk_farhan/utils/app_colors.dart';
import 'state/account_state.dart';
import 'auth_gate.dart';
import 'package:provider/provider.dart';
import 'firebase_options.dart';
import 'messaging/messaging_service.dart';
import 'state/theme_state.dart';
import 'storage/settings_storage.dart';
import 'package:firebase_core/firebase_core.dart';

final GlobalKey<ScaffoldMessengerState> messengerKey =
    GlobalKey<ScaffoldMessengerState>();

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  final account = AccountState();
  final theme = ThemeState(SettingsStorage());
  await Future.wait([account.restoreSession(), theme.load()]);
  setupMessaging(
    onForegroundMessage: (message) {
      final title = message.notification?.title ?? 'Pesan baru';
      messengerKey.currentState?.showSnackBar(SnackBar(content: Text(title)));
    },
  );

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
    //password: 'flutter123',
    phone: '089604252886',
    age: 20,
    role: 'Mahasiswa',
  );
   @override
  Widget build(BuildContext context) {
    final themeMode = context.select<ThemeState, ThemeMode>((s) => s.mode);
    return MaterialApp(
      routes: {'/welcome': (context) => const WelcomePage()},
      debugShowCheckedModeBanner: false,
      title: 'Profil Mahasiswa',
      theme: ThemeData(
        fontFamily: 'Poppins',
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.indigo),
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
      home: const AuthGate(),
    );
  }
}
