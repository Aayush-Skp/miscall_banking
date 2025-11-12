import 'package:shared_preferences/shared_preferences.dart';

class SharedConfig {
  static const String _keyTitle = 'app_title';
  static const String _keyPhone = 'app_phone';

  static Future<void> setTitle(String title) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_keyTitle, title);
  }

  static Future<void> setPhone(String phone) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_keyPhone, phone);
  }

  static Future<String> getTitle() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_keyTitle) ?? '';
  }

  static Future<String> getPhone() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_keyPhone) ?? '';
  }

  static Future<void> clear() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_keyTitle);
    await prefs.remove(_keyPhone);
  }
}
