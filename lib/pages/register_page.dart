import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../models/user.dart';
import '../utils/app_colors.dart';
import '../utils/validators.dart';
import 'package:provider/provider.dart';
import '../state/account_state.dart';

class RegisterPage extends StatefulWidget {
  const RegisterPage({super.key});

  @override
  State<RegisterPage> createState() => _RegisterPageState();
}

class _RegisterPageState extends State<RegisterPage> {
  final formKey = GlobalKey<FormState>();

  final nameController = TextEditingController();
  final nimController = TextEditingController();
  final emailController = TextEditingController();
  final phoneController = TextEditingController();
  final passwordController = TextEditingController();
  final confirmPasswordController = TextEditingController();

  bool obscurePassword = true;
  bool obscureConfirmPassword = true;
  bool _isLoading = false;
  User? registeredUser;

  Future<void> submitRegistration() async {
    if (_isLoading) return;
    if (!formKey.currentState!.validate()) return;
    final account = context.read<AccountState>();
    final user = User(
      name: nameController.text.trim(),
      nim: nimController.text.trim(),
      email: emailController.text.trim(),
      phone: phoneController.text.trim(),
      age: 18,
      role: 'Mahasiswa',
    );

    setState(() => _isLoading = true);
    final error = await account.register(user, passwordController.text);
    if (!mounted) return;
    setState(() => _isLoading = false);
    if (error != null) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(error)));
      return;
    }
    Navigator.popUntil(context, (route) => route.isFirst);
  }

  void resetRegistration() {
    formKey.currentState?.reset();
    nameController.clear();
    nimController.clear();
    emailController.clear();
    phoneController.clear();
    passwordController.clear();
    confirmPasswordController.clear();

    setState(() {
      registeredUser = null;
      obscurePassword = true;
      obscureConfirmPassword = true;
    });
  }

  @override
  void dispose() {
    nameController.dispose();
    nimController.dispose();
    emailController.dispose();
    phoneController.dispose();
    passwordController.dispose();
    confirmPasswordController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Registrasi')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Form(
          key: formKey,
          child: Column(
            children: [
              const Icon(Icons.person_add, size: 64, color: AppColors.primary),
              const SizedBox(height: 16),

              Text(
                'Buat Akun',
                style: Theme.of(context).textTheme.headlineSmall,
              ),
              const SizedBox(height: 8),

              Text(
                'Lengkapi data berikut untuk membuat akun.',
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.bodyMedium,
              ),
              const SizedBox(height: 24),

              TextFormField(
                key: const Key('register_name'),
                controller: nameController,
                decoration: const InputDecoration(labelText: 'Nama Lengkap'),
                validator: validateNameInput,
              ),
              const SizedBox(height: 12),

              TextFormField(
                key: const Key('register_nim'),
                controller: nimController,
                keyboardType: TextInputType.number,
                inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                decoration: const InputDecoration(labelText: 'NIM'),
                validator: validateNimInput,
              ),
              const SizedBox(height: 12),

              TextFormField(
                key: const Key('register_email'),
                controller: emailController,
                keyboardType: TextInputType.emailAddress,
                decoration: const InputDecoration(labelText: 'Email'),
                validator: validateEmailInput,
              ),
              const SizedBox(height: 12),

              TextFormField(
                key: const Key('register_password'),
                controller: passwordController,
                obscureText: obscurePassword,
                decoration: InputDecoration(
                  labelText: 'Kata Sandi',
                  suffixIcon: IconButton(
                    onPressed: () {
                      setState(() {
                        obscurePassword = !obscurePassword;
                      });
                    },
                    icon: Icon(
                      obscurePassword ? Icons.visibility : Icons.visibility_off,
                    ),
                  ),
                ),
                validator: validatePasswordInput,
              ),
              const SizedBox(height: 12),

              TextFormField(
                key: const Key('register_confirm_password'),
                controller: confirmPasswordController,
                obscureText: obscureConfirmPassword,
                decoration: InputDecoration(
                  labelText: 'Konfirmasi Kata Sandi',
                  suffixIcon: IconButton(
                    onPressed: () {
                      setState(() {
                        obscureConfirmPassword = !obscureConfirmPassword;
                      });
                    },
                    icon: Icon(
                      obscureConfirmPassword
                          ? Icons.visibility
                          : Icons.visibility_off,
                    ),
                  ),
                ),
                validator: (value) {
                  return validateConfirmPassword(
                    value,
                    passwordController.text,
                  );
                },
              ),
              const SizedBox(height: 24),

              ElevatedButton(
                key: const Key('register_submit'),
                onPressed: submitRegistration,
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primary,
                  foregroundColor: AppColors.background,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                ),
                child: const Text('Daftar'),
              ),

              const SizedBox(height: 8),
              TextButton.icon(
                key: const Key('register_reset'),
                onPressed: resetRegistration,
                icon: const Icon(Icons.refresh),
                label: const Text('Reset Form'),
              ),

              if (registeredUser != null) ...[
                const SizedBox(height: 16),
                Card(
                  color: AppColors.primary.withValues(alpha: 0.12),
                  child: ListTile(
                    leading: const Icon(
                      Icons.check_circle,
                      color: Colors.green,
                    ),
                    title: Text('Registrasi berhasil: ${registeredUser!.name}'),
                    subtitle: Text(
                      'NIM: ${registeredUser!.nim}\n'
                      'Email: ${registeredUser!.email}',
                    ),
                  ),
                ),
              ],

              const SizedBox(height: 16),

              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Text('Sudah punya akun?'),
                  TextButton(
                    onPressed: () {
                      Navigator.pop(context);
                    },
                    child: const Text(
                      'Login',
                      style: TextStyle(color: AppColors.primary),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
