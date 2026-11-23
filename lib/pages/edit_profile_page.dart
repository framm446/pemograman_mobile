import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../state/account_state.dart';

class EditProfilePage extends StatefulWidget {
  const EditProfilePage({super.key});
  @override
  State<EditProfilePage> createState() => _EditProfilePageState();
}

class _EditProfilePageState extends State<EditProfilePage> {
  final formKey = GlobalKey<FormState>();
  late final String nim;
  late final TextEditingController nameController;
  late final TextEditingController emailController;
  late final TextEditingController ageController;
  @override
  void initState() {
    super.initState();
    final user = context.read<AccountState>().currentUser!;
    nim = user.nim;
    nameController = TextEditingController(text: user.name);
    emailController = TextEditingController(text: user.email);
    ageController = TextEditingController(text: user.age.toString());
  }

  @override
  void dispose() {
    nameController.dispose();
    emailController.dispose();
    ageController.dispose();
    super.dispose();
  }

  Future<void> saveProfile() async {
    if (!formKey.currentState!.validate()) return;
    final account = context.read<AccountState>();
    final messenger = ScaffoldMessenger.of(context);
    final navigator = Navigator.of(context);
    await account.updateProfile(
      name: nameController.text.trim(),
      email: emailController.text.trim(),
      age: int.parse(ageController.text.trim()),
    );
    if (!mounted) return;
    messenger.showSnackBar(
      const SnackBar(content: Text('Profil berhasil diperbarui')),
    );
    navigator.pop();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Edit Profil')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: formKey,
          child: Column(
            children: [
              TextFormField(
                initialValue: nim,
                enabled: false,
                decoration: const InputDecoration(
                  labelText: 'NIM',
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: nameController,
                decoration: const InputDecoration(
                  labelText: 'Nama Lengkap',
                  border: OutlineInputBorder(),
                ),
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'Nama wajib diisi';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: emailController,
                keyboardType: TextInputType.emailAddress,
                decoration: const InputDecoration(
                  labelText: 'Email',
                  border: OutlineInputBorder(),
                ),
                validator: (value) {
                  final text = value?.trim() ?? '';
                  if (text.isEmpty) return 'Email wajib diisi';
                  if (!text.contains('@')) return 'Format email tidak valid';
                  return null;
                },
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: ageController,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(
                  labelText: 'Usia',
                  border: OutlineInputBorder(),
                ),
                validator: (value) {
                  final age = int.tryParse(value?.trim() ?? '');
                  if (age == null) return 'Usia harus berupa angka';
                  if (age < 17 || age > 100) {
                    return 'Usia harus antara 17 dan 100';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 24),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: saveProfile,
                  child: const Text('Simpan'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
