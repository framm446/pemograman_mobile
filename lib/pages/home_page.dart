
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/user.dart';
import '../state/account_state.dart';
import '../utils/app_colors.dart';

import 'edit_profile_page.dart';
import 'history_page.dart';
import '../state/theme_state.dart';
import 'posts_page.dart';
import '../pages/settings_pages.dart';
import 'note_page.dart';

class HomePage extends StatelessWidget {
  const HomePage({super.key});

  // =========================
  // KONFIRMASI LOGOUT
  // =========================
  Future<void> confirmLogout(BuildContext context) async {
    final account = context.read<AccountState>();

    final shouldLogout = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text('Konfirmasi Keluar'),
          content: const Text(
            'Apakah Anda yakin ingin keluar dari akun?',
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(dialogContext, false);
              },
              child: const Text('Batal'),
            ),
            ElevatedButton(
              onPressed: () {
                Navigator.pop(dialogContext, true);
              },
              child: const Text('Keluar'),
            ),
          ],
        );
      },
    );

    if (shouldLogout != true || !context.mounted) return;

    // Logout melalui AccountState / Firebase
    await account.logout();
  }

  // =========================
  // BUILD HOME PAGE
  // =========================
  @override
  Widget build(BuildContext context) {
    final user = context.select<AccountState, User?>(
      (s) => s.currentUser,
    );

    if (user == null) {
      return const Scaffold(
        body: Center(
          child: CircularProgressIndicator(),
        ),
      );
    }

    return Scaffold(
      // =========================
      // APP BAR
      // =========================
      appBar: AppBar(
        title: const Text('Home'),
        actions: [
          // RIWAYAT AKTIVITAS
          Selector<AccountState, int>(
            selector: (context, s) => s.activities.length,
            builder: (context, count, child) {
              return Padding(
                padding: const EdgeInsets.symmetric(horizontal: 4),
                child: Chip(
                  avatar: const Icon(
                    Icons.history,
                    size: 16,
                  ),
                  label: Text('$count'),
                  visualDensity: VisualDensity.compact,
                ),
              );
            },
          ),

          // LOGO ITH
          Padding(
            padding: const EdgeInsets.only(
              right: 12,
              left: 4,
            ),
            child: Center(
              child: ClipRRect(
                borderRadius: BorderRadius.circular(8),
                child: Image.asset(
                  'assets/images/logo_ith.jpg',
                  width: 36,
                  height: 36,
                  fit: BoxFit.cover,
                ),
              ),
            ),
          ),
        ],
      ),

      // =========================
      // DRAWER
      // =========================
      drawer: Drawer(
        child: ListView(
          padding: EdgeInsets.zero,
          children: [
            // HEADER PROFIL
            UserAccountsDrawerHeader(
              decoration: const BoxDecoration(
                color: AppColors.primary,
              ),
              accountName: Text(user.name),
              accountEmail: Text(
                '${user.nim} | ${user.email}',
              ),
            ),

            // HOME
            ListTile(
              leading: const Icon(Icons.home),
              title: const Text('Home'),
              onTap: () {
                Navigator.pop(context);
              },
            ),

            // EDIT PROFIL
            ListTile(
              leading: const Icon(Icons.edit),
              title: const Text('Edit Profil'),
              onTap: () {
                Navigator.pop(context);

                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) =>
                        const EditProfilePage(),
                  ),
                );
              },
            ),

            // RIWAYAT
            ListTile(
              leading: const Icon(Icons.history),
              title: const Text('Riwayat Aktivitas'),
              onTap: () {
                Navigator.pop(context);

                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) =>
                        const HistoryPage(),
                  ),
                );
              },
            ),

            // DATA CLOUD
            ListTile(
              leading: const Icon(Icons.cloud),
              title: const Text('Data Cloud'),
              onTap: () {
                Navigator.pop(context);

                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) =>
                        const PostsPage(),
                  ),
                );
              },
            ),
            //CATATAN CLOUD
            // CATATAN CLOUD
ListTile(
  leading: const Icon(Icons.cloud_done),
  title: const Text('Catatan Penting'),
  onTap: () {
    Navigator.pop(context);

    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => const NotesPage(),
      ),
    );
  },
),
    
            // MODE GELAP
            Consumer<ThemeState>(
              builder: (context, theme, child) {
                return SwitchListTile(
                  secondary: const Icon(Icons.dark_mode),
                  title: const Text('Mode Gelap'),
                  value: theme.isDark,
                  onChanged: (value) {
                    context.read<ThemeState>().setDark(value);
                  },
                );
              },
            ),

            // LOGOUT
            ListTile(
              leading: const Icon(Icons.logout),
              title: const Text('Keluar'),
              onTap: () {
                Navigator.pop(context);
                confirmLogout(context);
              },
            ),

            // PENGATURAN
            ListTile(
              leading: const Icon(Icons.settings),
              title: const Text('Pengaturan'),
              onTap: () {
                Navigator.pop(context);

                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) =>
                        const SettingsPage(),
                  ),
                );
              },
            ),
          ],
        ),
      ),

      // =========================
      // BODY HOME
      // =========================
      body: ListView(
        padding: const EdgeInsets.all(24),
        children: [
          // HEADER PROFIL
          Row(
            children: [
              Container(
                width: 72,
                height: 72,
                decoration: BoxDecoration(
                  color: AppColors.primary.withValues(
                    alpha: 0.2,
                  ),
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.person,
                  size: 40,
                  color: AppColors.primary,
                ),
              ),

              const SizedBox(width: 16),

              Expanded(
                child: Column(
                  crossAxisAlignment:
                      CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Hello, ${user.name}!',
                      style: const TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.bold,
                      ),
                    ),

                    const SizedBox(height: 4),

                    Text(
                      user.role,
                      style: TextStyle(
                        fontSize: 16,
                        color: Colors.grey[700],
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),

          const SizedBox(height: 24),

          // KARTU INFORMASI PROFIL
          Card(
            elevation: 1,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
            ),
            child: Padding(
              padding: const EdgeInsets.symmetric(
                vertical: 8,
              ),
              child: Column(
                children: [
                  // NIM
                  ListTile(
                    leading: const Icon(
                      Icons.badge,
                      color: AppColors.primary,
                    ),
                    title: const Text(
                      'NIM',
                      style: TextStyle(
                        fontSize: 12,
                        color: Colors.grey,
                      ),
                    ),
                    subtitle: Text(
                      user.nim,
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w500,
                        color: Colors.black87,
                      ),
                    ),
                  ),

                  const Divider(height: 1),

                  // EMAIL
                  ListTile(
                    leading: const Icon(
                      Icons.email,
                      color: AppColors.primary,
                    ),
                    title: const Text(
                      'Email',
                      style: TextStyle(
                        fontSize: 12,
                        color: Colors.grey,
                      ),
                    ),
                    subtitle: Text(
                      user.email,
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w500,
                        color: Colors.black87,
                      ),
                    ),
                  ),

                  const Divider(height: 1),

                  // USIA
                  ListTile(
                    leading: const Icon(
                      Icons.cake,
                      color: AppColors.primary,
                    ),
                    title: const Text(
                      'Usia',
                      style: TextStyle(
                        fontSize: 12,
                        color: Colors.grey,
                      ),
                    ),
                    subtitle: Text(
                      '${user.age} tahun',
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w500,
                        color: Colors.black87,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),

          const SizedBox(height: 24),

          // TOMBOL EDIT PROFIL
          SizedBox(
            width: double.infinity,
            height: 48,
            child: ElevatedButton.icon(
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) =>
                        const EditProfilePage(),
                  ),
                );
              },
              icon: const Icon(
                Icons.edit,
                color: Colors.white,
              ),
              label: const Text(
                'Edit Profil',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
              ),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primary,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
