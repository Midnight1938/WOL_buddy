import 'package:flutter/material.dart';
import 'package:wolbuddy/models/wol_device.dart';
import 'package:wolbuddy/services/storage_service.dart';

class SettingsProvider extends ChangeNotifier {
  String? _targetSsid;
  WolDevice? _wolDevice;
  bool _isDarkMode = false;

  String? get targetSsid => _targetSsid;
  WolDevice? get wolDevice => _wolDevice;
  bool get isDarkMode => _isDarkMode;
  bool get isConfigured => _targetSsid != null && _wolDevice?.isValid == true;

  Future<void> initialize() async {
    await StorageService.init();
    _loadSettings();
  }

  void _loadSettings() {
    _targetSsid = StorageService.getTargetSsid();
    _wolDevice = StorageService.getWolDevice();
    notifyListeners();
  }

  Future<void> setTargetSsid(String ssid) async {
    _targetSsid = ssid;
    await StorageService.setTargetSsid(ssid);
    notifyListeners();
  }

  Future<void> setWolDevice(WolDevice device) async {
    _wolDevice = device;
    await StorageService.setWolDevice(device);
    notifyListeners();
  }

  Future<void> clearTargetSsid() async {
    _targetSsid = null;
    await StorageService.setTargetSsid('');
    notifyListeners();
  }

  Future<void> clearWolDevice() async {
    _wolDevice = null;
    await StorageService.setWolDevice(const WolDevice(
      name: '',
      macAddress: '',
      ipAddress: '',
    ));
    notifyListeners();
  }

  Future<void> clearAllSettings() async {
    _targetSsid = null;
    _wolDevice = null;
    await StorageService.clearAll();
    notifyListeners();
  }

  void setDarkMode(bool darkMode) {
    _isDarkMode = darkMode;
    notifyListeners();
  }

  WolDevice getDefaultDevice() {
    return const WolDevice(
      name: 'My Computer',
      macAddress: '00:00:00:00:00:00',
      ipAddress: '192.168.1.100',
      port: 9,
    );
  }
}
