import 'package:shared_preferences/shared_preferences.dart';
class SettingsStorage {
 final SharedPreferencesAsync _prefs = SharedPreferencesAsync();
 Future<void> setDarkMode(bool value) => _prefs.setBool('dark_mode', value);
 Future<bool> getDarkMode() async {
 return await _prefs.getBool('dark_mode') ?? false;
 }
 Future<void> setLastNim(String nim) => _prefs.setString('last_nim', nim);
 Future<String?> getLastNim() => _prefs.getString('last_nim');
 Future<void> clearLastNim() => _prefs.remove('last_nim');
}
