import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart' as fb; //baru
import 'package:provider/provider.dart';

import '../utils/app_colors.dart';
import '../utils/validators.dart';
import '../services/auth_service.dart';
import '../state/account_state.dart';
import '../storage/settings_storage.dart';
import 'register_page.dart';

class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final formKey = GlobalKey<FormState>();
  final emailController = TextEditingController();
  final passwordController = TextEditingController();

  bool obscurePassword = true;
  bool loginSuccess = false;
  String message = '';
  int failedAttempts = 0;
  bool _isLoading = false;

  //ini kurang
  // Method submitLogin disesuaikan dengan Provider (Kode 8.6)
  Future<void> submitLogin() async {
    final isValid = formKey.currentState!.validate();
    if (!isValid) {
      setState(() {
        loginSuccess = false;
        message = '';
      });
      return;
    }

    final account = context.read<AccountState>();
    final email = emailController.text.trim();

    setState(() => _isLoading = true);

    final error = await account.login(email, passwordController.text);

    if (!mounted) return;

    setState(() {
      _isLoading = false;
      loginSuccess = error == null;
      message = error ?? '';
    });
    if (error != null) return;

    await SettingsStorage().setLastEmail(email);

    if (!mounted) return;

    Navigator.popUntil(context, (route) => route.isFirst);
  }

  Future<void> _sendPasswordReset() async {
    final email = emailController.text.trim();
    if (email.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Masukkan email terlebih dahulu.')),
      );
      return;
    }
    if (!email.contains('@')) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Format email tidak valid.')),
      );
      return;
    }

    try {
      await AuthService().sendPasswordReset(email);

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Tautan pengaturan ulang kata sandi telah dikirim ke email.',
          ),
        ),
      );
    } on fb.FirebaseAuthException catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(AuthService.messageFor(e))));
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text('Terjadi kesalahan: $e')));
    }
  }

  @override
  void dispose() {
    emailController.dispose();
    passwordController.dispose();
    super.dispose();
  }

  void resetLogin() {
    formKey.currentState?.reset();
    emailController.clear();
    passwordController.clear();

    setState(() {
      message = '';
      loginSuccess = false;
      failedAttempts = 0;
      obscurePassword = true;
    });
  }

  @override
  void initState() {
    super.initState();
    _loadLastEmail();
  }

  Future<void> _loadLastEmail() async {
    final email = await SettingsStorage().getLastEmail();
    if (!mounted || email == null) return;
    emailController.text = email;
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
                      //login
                      const SizedBox(height: 16),
                      Text(
                        'Masuk ke Akun',
                        style: Theme.of(context).textTheme.headlineSmall,
                      ),
                      //email
                      const SizedBox(height: 24),
                      TextFormField(
                        controller: emailController,
                        keyboardType: TextInputType.emailAddress,
                        decoration: const InputDecoration(
                          labelText: 'Email',
                          prefixIcon: Icon(Icons.person),
                        ),
                        validator: (value) {
                          final text = value?.trim() ?? '';
                          if (text.isEmpty) {
                            return 'Email wajib diisi';
                          }
                          if (!text.contains('@')) {
                            return 'Format email tidak valid';
                          }
                          return null;
                        },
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
                      Align(
                        alignment: .centerRight,
                        child: TextButton(
                          onPressed: _sendPasswordReset,
                          child: const Text(
                            'lupa kata sandi',
                            style: TextStyle(color: AppColors.primary),
                          ),
                        ),
                      ),
                      //tombol login
                      const SizedBox(height: 24),
                      SizedBox(
                        width: double.infinity,
                        child: ElevatedButton(
                          onPressed: _isLoading ? null : submitLogin,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AppColors.primary,
                            foregroundColor: AppColors.background,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(14),
                            ),
                          ),
                          child: _isLoading
                              ? const CircularProgressIndicator()
                              : const Text(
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
                      if (failedAttempts > 0)
                        Padding(
                          padding: const EdgeInsets.only(top: 8),
                          child: Text(
                            'Percobaan gagal: $failedAttempts',
                            style: const TextStyle(color: Colors.red),
                          ),
                        ),
                      const SizedBox(height: 8),
                      TextButton.icon(
                        onPressed: resetLogin,
                        icon: const Icon(Icons.refresh),
                        label: const Text('Reset Form'),
                        style: TextButton.styleFrom(
                          foregroundColor: AppColors.primary,
                        ),
                      ),
                      const SizedBox(height: 16),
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
                              if (!context.mounted || registered != true) {
                                return;
                              }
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
