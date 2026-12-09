import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import '../state/account_state.dart';
import '../utils/app_colors.dart';

class EditProfilePage extends StatefulWidget {
  const EditProfilePage({super.key});

  @override
  State<EditProfilePage> createState() => _EditProfilePageState();
}

class _EditProfilePageState extends State<EditProfilePage> {
  final formKey = GlobalKey<FormState>();
  late final TextEditingController nameController;
  late final TextEditingController ageController;
  bool _isSaving = false;

  @override
  void initState() {
    super.initState();
    final user = context.read<AccountState>().currentUser;
    nameController = TextEditingController(text: user?.name ?? '');
    ageController = TextEditingController(text: '${user?.age ?? ''}');
  }

  @override
  void dispose() {
    nameController.dispose();
    ageController.dispose();
    super.dispose();
  }

  String? validateName(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Nama wajib diisi';
    }
    return null;
  }

  String? validateAge(String? value) {
    final text = value?.trim() ?? '';
    if (text.isEmpty) return 'Usia wajib diisi';
    final age = int.tryParse(text);
    if (age == null) return 'Usia harus berupa angka';
    if (age < 17 || age > 100) return 'Usia harus antara 17 dan 100';
    return null;
  }

  Future<void> save() async {
    if (_isSaving) return;
    if (!formKey.currentState!.validate()) return;

    final account = context.read<AccountState>();
    final messenger = ScaffoldMessenger.of(context);
    final navigator = Navigator.of(context);

    setState(() => _isSaving = true);
    try {
      // SESUAIKAN: nama method & parameter dengan AccountState milikmu.
      account.updateProfile(
        name: nameController.text.trim(),
        age: int.parse(ageController.text.trim()),
      );
    } catch (e) {
      if (!mounted) return;
      setState(() => _isSaving = false);
      messenger.showSnackBar(
        const SnackBar(content: Text('Gagal menyimpan profil')),
      );
      return;
    }
    if (!mounted) return;
    setState(() => _isSaving = false);
    navigator.pop();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Edit Profil')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Form(
          key: formKey,
          child: Column(
            children: [
              TextFormField(
                key: const Key('edit_name'),
                controller: nameController,
                decoration: const InputDecoration(labelText: 'Nama Lengkap'),
                validator: validateName,
              ),
              const SizedBox(height: 12),
              TextFormField(
                key: const Key('edit_age'),
                controller: ageController,
                decoration: const InputDecoration(labelText: 'Usia'),
                keyboardType: TextInputType.text,
                inputFormatters: [LengthLimitingTextInputFormatter(3)],
                validator: validateAge,
              ),
              const SizedBox(height: 24),
              SizedBox(
                width: double.infinity,
                height: 48,
                child: ElevatedButton(
                  key: const Key('edit_save'),
                  onPressed: _isSaving ? null : save,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primary,
                    foregroundColor: AppColors.background,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),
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
