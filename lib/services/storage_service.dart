import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:wolbuddy/models/wol_device.dart';
import 'package:wolbuddy/models/activity_log.dart';

class StorageService {
  static const String _targetSsidKey = 'target_ssid';
  static const String _wolDeviceKey = 'wol_device';
  static const String _activityLogsKey = 'activity_logs';
  static const String _isMonitoringKey = 'is_monitoring';
  static const String _lastKnownStatusKey = 'last_known_status';
  static const String _pingIntervalKey = 'ping_interval';

  static SharedPreferences? _prefs;

  static Future<void> init() async {
    _prefs ??= await SharedPreferences.getInstance();
  }

  // Target WiFi SSID
  static Future<void> setTargetSsid(String ssid) async {
    await _prefs?.setString(_targetSsidKey, ssid);
  }

  static String? getTargetSsid() {
    return _prefs?.getString(_targetSsidKey);
  }

  // WOL Device
  static Future<void> setWolDevice(WolDevice device) async {
    await _prefs?.setString(_wolDeviceKey, jsonEncode(device.toJson()));
  }

  static WolDevice? getWolDevice() {
    final deviceJson = _prefs?.getString(_wolDeviceKey);
    if (deviceJson == null) return null;
    try {
      return WolDevice.fromJson(jsonDecode(deviceJson));
    } catch (e) {
      return null;
    }
  }

  // Monitoring State
  static Future<void> setMonitoring(bool isMonitoring) async {
    await _prefs?.setBool(_isMonitoringKey, isMonitoring);
  }

  static bool getMonitoring() {
    return _prefs?.getBool(_isMonitoringKey) ?? false;
  }

  // Activity Logs
  static Future<void> addActivityLog(ActivityLog log) async {
    final logs = getActivityLogs();
    logs.insert(0, log);

    // Keep only last 50 logs
    if (logs.length > 50) {
      logs.removeRange(50, logs.length);
    }

    final logsJson = logs.map((log) => log.toJson()).toList();
    await _prefs?.setString(_activityLogsKey, jsonEncode(logsJson));
  }

  static List<ActivityLog> getActivityLogs() {
    final logsJson = _prefs?.getString(_activityLogsKey);
    if (logsJson == null) return [];

    try {
      final List<dynamic> decoded = jsonDecode(logsJson);
      return decoded.map((json) => ActivityLog.fromJson(json)).toList();
    } catch (e) {
      return [];
    }
  }

  static Future<void> clearActivityLogs() async {
    await _prefs?.remove(_activityLogsKey);
  }

  // Last Known Status
  static Future<void> setLastKnownStatus(String status) async {
    await _prefs?.setString(_lastKnownStatusKey, status);
  }

  static String? getLastKnownStatus() {
    return _prefs?.getString(_lastKnownStatusKey);
  }

  // Ping Interval
  static Future<void> setPingInterval(int minutes) async {
    await _prefs?.setInt(_pingIntervalKey, minutes);
  }

  static int getPingInterval() {
    return _prefs?.getInt(_pingIntervalKey) ?? 2;
  }

  // Ping Enabled
  static const String _pingEnabledKey = 'ping_enabled';

  // store and retrieve the ping enabled state
  static Future<void> setPingEnabled(bool enabled) async {
    await _prefs?.setBool(_pingEnabledKey, enabled);
  }

  static bool getPingEnabled() {
    return _prefs?.getBool(_pingEnabledKey) ?? false; // Default to true for backward compatibility
  }


  // Clear all data
  static Future<void> clearAll() async {
    await _prefs?.clear();
  }
}
