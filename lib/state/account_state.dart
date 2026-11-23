import 'package:flutter/foundation.dart';

import '../models/user.dart';
import '../storage/database_helper.dart';

class AccountState extends ChangeNotifier {
  AccountState({required User seedAccount, DatabaseHelper? db})
    : _seed = seedAccount,
      _db = db ?? DatabaseHelper.instance;

  final User _seed;
  final DatabaseHelper _db;

  final List<User> _accounts = [];
  final List<String> _activities = [];
  User? _currentUser;

  User? get currentUser => _currentUser;
  bool get isLoggedIn => _currentUser != null;
  List<User> get accounts => List.unmodifiable(_accounts);
  List<String> get activities => List.unmodifiable(_activities);

  Future<void> load() async {
    var users = await _db.getUsers();
    if (!users.any((u) => u.nim == _seed.nim)) {
      await _db.insertUser(_seed);
      users = await _db.getUsers();
    }
    _accounts
      ..clear()
      ..addAll(users);
  }

  Future<bool> register(User user) async {
    final exists = _accounts.any((a) => a.nim == user.nim);
    if (exists) return false;

    await _db.insertUser(user);
    _accounts.add(user);
    _addActivity('Registrasi akun baru (NIM ${user.nim})');
    notifyListeners();
    return true;
  }

  bool login(String nim, String password) {
    final index = _accounts.indexWhere(
      (a) => a.nim == nim && a.password == password,
    );
    if (index == -1) return false;
    _currentUser = _accounts[index];
    _addActivity('Login berhasil (NIM $nim)');
    notifyListeners();
    return true;
  }

  void logout() {
    final current = _currentUser;
    if (current == null) return;
    _addActivity('Logout (NIM ${current.nim})');
    _currentUser = null;
    notifyListeners();
  }

  Future<void> updateProfile({
    required String name,
    required String email,
    required int age,
  }) async {
    final current = _currentUser;
    if (current == null) return;
    final updated = current.copyWith(name: name, email: email, age: age);
    await _db.updateUser(updated);
    final index = _accounts.indexWhere((a) => a.nim == current.nim);
    if (index != -1) _accounts[index] = updated;
    _currentUser = updated;
    _addActivity('Profil diperbarui');
    notifyListeners();
  }

  void _addActivity(String message) {
    final now = DateTime.now();
    final hh = now.hour.toString().padLeft(2, '0');
    final mm = now.minute.toString().padLeft(2, '0');
    _activities.insert(0, '[$hh:$mm] $message');
    if (_activities.length > 20) _activities.removeLast();
  }

  void recordActivity(String message) {
    _addActivity(message);
    notifyListeners();
  }
}
