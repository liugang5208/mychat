import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/chat_config.dart';

class StorageService {
  static const String _configKey = 'chat_config';
  static const String _activeConfigKey = 'active_vendor';

  Future<void> saveConfigs(Map<String, ChatConfig> configs) async {
    final prefs = await SharedPreferences.getInstance();
    final jsonConfigs = configs.map((k, v) => MapEntry(k, v.toJson()));
    await prefs.setString(_configKey, jsonEncode(jsonConfigs));
  }

  Future<Map<String, ChatConfig>> getConfigs() async {
    final prefs = await SharedPreferences.getInstance();
    final jsonString = prefs.getString(_configKey);
    if (jsonString == null) return {};
    final decoded = jsonDecode(jsonString) as Map<String, dynamic>;
    return decoded.map((k, v) => MapEntry(k, ChatConfig.fromJson(v)));
  }

  Future<void> setActiveVendor(String vendor) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_activeConfigKey, vendor);
  }

  Future<String?> getActiveVendor() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_activeConfigKey);
  }
}
