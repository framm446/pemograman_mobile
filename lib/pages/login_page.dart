import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../state/account_state.dart';
import '../utils/app_colors.dart';
import '../utils/validators.dart';
import 'home_page.dart';
import 'register_page.dart';

import 'package:provider/provider.dart';

import '../storage/settings_storage.dart';

class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final formKey = GlobalKey<FormState>();
  final nimController = TextEditingController();
  final passwordController = TextEditingController();

  bool obscurePassword = true;
  bool loginSuccess = false;
  String message = '';
  int failedAttempts = 0;

  void submitLogin() {
    final isValid = formKey.currentState!.validate();
    SettingsStorage().setLastNim(nimController.text.trim());
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(builder: (context) => const HomePage()),
    );

    if (!isValid) {
      setState(() {
        loginSuccess = false;
        message = '';
      });
      return;
    }

    final success = context.read<AccountState>().login(
      nimController.text.trim(),
      passwordController.text,
    );

    if (!success) {
      setState(() {
        loginSuccess = false;
        message = 'NIM atau kata sandi salah';
        failedAttempts++;
      });
      return;
    }

    Navigator.pushReplacement(
      context,
      MaterialPageRoute(builder: (context) => const HomePage()),
    );
  }

  void resetLogin() {
    formKey.currentState?.reset();
    nimController.clear();
    passwordController.clear();

    setState(() {
      message = '';
      loginSuccess = false;
      failedAttempts = 0;
      obscurePassword = true;
    });
  }

  @override
  void dispose() {
    nimController.dispose();
    passwordController.dispose();
    super.dispose();
  }

  @override
  void initState() {
    super.initState();
    _loadLastNim();
  }

  Future<void> _loadLastNim() async {
    final nim = await SettingsStorage().getLastNim();
    if (!mounted || nim == null) return;
    nimController.text = nim;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Login')),
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 480),
            child: Card(
              elevation: 2,
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Form(
                  key: formKey,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(
                        Icons.login,
                        size: 64,
                        color: AppColors.primary,
                      ),
                      const SizedBox(height: 16),
                      Text(
                        'Masuk ke Akun',
                        style: Theme.of(context).textTheme.headlineSmall,
                      ),
                      const SizedBox(height: 24),
                      TextFormField(
                        controller: nimController,
                        keyboardType: TextInputType.number,
                        inputFormatters: [
                          FilteringTextInputFormatter.digitsOnly,
                        ],
                        decoration: const InputDecoration(
                          labelText: 'NIM',
                          prefixIcon: Icon(Icons.person),
                        ),
                        validator: validateNimInput,
                      ),
                      const SizedBox(height: 16),
                      TextFormField(
                        controller: passwordController,
                        obscureText: obscurePassword,
                        decoration: InputDecoration(
                          labelText: 'Kata Sandi',
                          prefixIcon: const Icon(Icons.lock),
                          suffixIcon: IconButton(
                            onPressed: () {
                              setState(() {
                                obscurePassword = !obscurePassword;
                              });
                            },
                            icon: Icon(
                              obscurePassword
                                  ? Icons.visibility
                                  : Icons.visibility_off,
                            ),
                          ),
                        ),
                        validator: validatePasswordInput,
                      ),
                      const SizedBox(height: 24),
                      SizedBox(
                        width: double.infinity,
                        child: ElevatedButton(
                          onPressed: submitLogin,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AppColors.primary,
                            foregroundColor: AppColors.background,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(14),
                            ),
                          ),
                          child: const Text(
                            'Masuk',
                            style: TextStyle(
                              color: Color.fromARGB(255, 251, 249, 247),
                            ),
                          ),
                        ),
                      ),
                      if (message.isNotEmpty)
                        Padding(
                          padding: const EdgeInsets.only(top: 16),
                          child: Text(
                            message,
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              color: loginSuccess ? Colors.green : Colors.red,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      // 6.5.3: tampil hanya jika ada percobaan gagal
                      if (failedAttempts > 0)
                        Padding(
                          padding: const EdgeInsets.only(top: 8),
                          child: Text(
                            'Percobaan gagal: $failedAttempts',
                            style: const TextStyle(color: Colors.red),
                          ),
                        ),
                      // 6.5.4: tombol Reset Login
                      const SizedBox(height: 8),
                      TextButton.icon(
                        onPressed: resetLogin,
                        icon: const Icon(
                          Icons.refresh,
                          color: AppColors.primary,
                        ),
                        label: const Text(
                          'Reset Login',
                          style: TextStyle(color: AppColors.primary),
                        ),
                      ),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const Text('Belum memiliki akun?'),
                          TextButton(
                            onPressed: () async {
                              final registered = await Navigator.push<bool>(
                                context,
                                MaterialPageRoute(
                                  builder: (context) => const RegisterPage(),
                                ),
                              );

                              if (!context.mounted || registered != true)
                                return;

                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(
                                  content: Text(
                                    'Registrasi berhasil. Silakan masuk dengan akun baru.',
                                  ),
                                ),
                              );
                            },
                            child: const Text(
                              'Daftar',
                              style: TextStyle(color: AppColors.primary),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
