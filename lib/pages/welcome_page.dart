import 'package:flutter/material.dart';
import '../utils/app_colors.dart';
import 'login_page.dart';
import 'register_page.dart';
import '../state/account_state.dart';
import 'package:provider/provider.dart';

class WelcomePage extends StatelessWidget {
  const WelcomePage({super.key});

  // Method openLogin disesuaikan tanpa parameter account karena menggunakan state terpusat
void openLogin(BuildContext context) {
  Navigator.push(
    context,
    MaterialPageRoute(
      builder: (context) => const LoginPage(),
    ),
  );
}

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        width: double.infinity,
        padding: const EdgeInsets.all(24),
        child: SafeArea(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Image.asset('assets/images/ITH.jpg', width: 110),
              const SizedBox(height: 24),
              const Text(
                'Aplikasi Profil Mahasiswa',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontWeight: FontWeight.w600,
                  color: Color.fromARGB(255, 232, 18, 18),
                ),
              ),
              const SizedBox(height: 12),
              const Text(
                'Kelola informasi profil mahasiswa dengan mudah dan aman.',
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 32),
              SizedBox(
                width: double.infinity,
                height: 48,
                child: ElevatedButton(
                  onPressed: () => openLogin(context),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primary,
                    foregroundColor: AppColors.background,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),
                  child: const Text(
                    'Masuk',
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                  ),
                ),
              ),
              const SizedBox(height: 14), 
              SizedBox( 
                width: double.infinity, 
                height: 48, 
                child: OutlinedButton( 
                  onPressed: () async {
                    final registered = await Navigator.push<bool>(
                      context,
                      MaterialPageRoute(
                        builder: (context) => const RegisterPage(),
                      ),
                    );
                    if (!context.mounted || registered != true) return;
                    openLogin(context);
                  },
                  style: OutlinedButton.styleFrom( 
                    foregroundColor: AppColors.primary, 
                    side: const BorderSide( 
                      color: AppColors.primary, 
                      width: 1.5, 
                    ), 
                    shape: RoundedRectangleBorder( 
                      borderRadius: BorderRadius.circular(14), 
                    ), 
                  ), 
                  child: const Text( 
                    'Daftar', 
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold), 
                  ), 
                ), 
              ), 
              const SizedBox(height: 16),
              // Contoh penggunaan context.watch untuk memantau jumlah akun terdaftar
              Text(
                'Akun terdaftar: ${context.watch<AccountState>().accounts.length}',
              ),
            ],
          ),
        ),
      ),
    );
  }
}
