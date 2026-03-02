import 'package:flutter/foundation.dart';
import '../models/chat_config.dart';
import '../services/storage_service.dart';

class ConfigProvider with ChangeNotifier {
  final StorageService _storageService = StorageService();
  Map<String, ChatConfig> _configs = {};
  String? _activeVendor;

  Map<String, ChatConfig> get configs => _configs;
  String? get activeVendor => _activeVendor;
  ChatConfig? get activeConfig => _activeVendor != null ? _configs[_activeVendor] : null;

  ConfigProvider() {
    _loadConfigs();
  }

  Future<void> _loadConfigs() async {
    _configs = await _storageService.getConfigs();
    _activeVendor = await _storageService.getActiveVendor();
    notifyListeners();
  }

  Future<void> saveConfig(ChatConfig config) async {
    _configs[config.vendor] = config;
    await _storageService.saveConfigs(_configs);
    notifyListeners();
  }

  Future<void> setActiveVendor(String vendor) async {
    _activeVendor = vendor;
    await _storageService.setActiveVendor(vendor);
    notifyListeners();
  }

  Future<void> removeConfig(String vendor) async {
    _configs.remove(vendor);
    await _storageService.saveConfigs(_configs);
    if (_activeVendor == vendor) {
      _activeVendor = null;
    }
    notifyListeners();
  }
}
