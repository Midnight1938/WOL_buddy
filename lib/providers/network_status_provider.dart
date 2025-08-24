import 'dart:async';
import 'package:flutter/material.dart';
import 'package:wolbuddy/models/wifi_status.dart';
import 'package:wolbuddy/models/activity_log.dart';
import 'package:wolbuddy/models/wol_device.dart';
import 'package:wolbuddy/services/wifi_monitor_service.dart';
import 'package:wolbuddy/services/wake_on_lan_service.dart';
import 'package:wolbuddy/services/storage_service.dart';
import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:permission_handler/permission_handler.dart';

class NetworkStatusProvider extends ChangeNotifier {
  WifiStatus _currentStatus = WifiStatus(
    status: ConnectionStatus.disconnected,
    timestamp: DateTime.now(),
  );

  List<ActivityLog> _activityLogs = [];
  bool _isMonitoring = false;
  StreamSubscription<WifiStatus>? _statusSubscription;
  String? _targetSsid;
  WolDevice? _wolDevice;
  Timer? _pingTimer;
  int _pingInterval = 30;
  bool _deviceWasOnline = true;
  bool _pingEnabled = false;

  WifiStatus get currentStatus => _currentStatus;
  List<ActivityLog> get activityLogs => List.unmodifiable(_activityLogs);
  bool get isMonitoring => _isMonitoring;
  String? get targetSsid => _targetSsid;
  WolDevice? get wolDevice => _wolDevice;
  bool get isConfigured => _targetSsid != null && _wolDevice?.isValid == true;
  int get pingInterval => _pingInterval;
  bool get pingEnabled => _pingEnabled;

  Future<void> initialize() async {
    await StorageService.init();
    _loadSettings();
    _loadActivityLogs();
    _pingInterval = StorageService.getPingInterval();
    _pingEnabled = StorageService.getPingEnabled();
    if (_targetSsid != null) {
      await _startMonitoring();
    }
  }

  // --- Private helpers moved up to avoid forward reference errors ---
  void _loadSettings() {
    _targetSsid = StorageService.getTargetSsid();
    _wolDevice = StorageService.getWolDevice();
    _isMonitoring = StorageService.getMonitoring() && isConfigured;
    notifyListeners();
  }

  void _loadActivityLogs() {
    _activityLogs = StorageService.getActivityLogs();
    notifyListeners();
  }

  void _startPingTimer() {
    _pingTimer?.cancel();
    _pingTimer =
        Timer.periodic(Duration(seconds: _pingInterval * 60), (_) async {
      await _pingServer();
    });
  }

  Future<void> setPingEnabled(bool enabled) async {
    _pingEnabled = enabled;
    await StorageService.setPingEnabled(enabled);
    if (_isMonitoring) {
      if (enabled) {
        _startPingTimer();
      } else {
        _pingTimer?.cancel();
      }
    }
    notifyListeners();
  }

  Future<void> _pingServer() async {
    if (_wolDevice?.ipAddress == null || _wolDevice!.ipAddress.isEmpty) return;
    final port = _wolDevice?.pingPort ?? 80;
    try {
      final result = await _ping(_wolDevice!.ipAddress, port: port);
      if (result) {
        if (!_deviceWasOnline) {
          // Device came back online
        }
        _deviceWasOnline = true;
        await _addActivityLog(
            ActivityLog.ping(_wolDevice!.ipAddress, success: true));
      } else {
        // Always send WOL on failed ping
        await _sendWolPacket();
        _deviceWasOnline = false;
        await _addActivityLog(ActivityLog.ping(_wolDevice!.ipAddress,
            success: false, error: 'TCP port $port unreachable'));
      }
    } catch (e) {
      // Always send WOL on ping error
      await _sendWolPacket();
      _deviceWasOnline = false;
      await _addActivityLog(ActivityLog.ping(_wolDevice!.ipAddress,
          success: false, error: e.toString()));
    }
  }

  Future<bool> _ping(String ip, {int port = 80}) async {
    // Use TCP port check to see if the server is running
    // Optionally use netcat if available (Linux only)
    if (!Platform.isLinux) {
      try {
        debugPrint('Attempting Socket.connect to: $ip:$port');
        final socket =
            await Socket.connect(ip, port, timeout: const Duration(seconds: 2));
        socket.destroy();
        debugPrint('Socket.connect succeeded to: $ip:$port');
        return true;
      } catch (e) {
        debugPrint('Socket.connect failed to: $ip:$port error: $e');
        return false;
      }
    } else {
      try {
        debugPrint('Attempting Process.run nc to: $ip:$port');
        final result = await Process.run('nc', ['-zvw2', ip, port.toString()]);
        debugPrint(
            'Process.run nc exitCode: ${result.exitCode} stdout: ${result.stdout} stderr: ${result.stderr}');
        return result.exitCode == 0;
      } catch (e) {
        debugPrint('Process.run nc failed: $e');
        return false;
      }
    }
  }

  Future<void> _startMonitoring() async {
    _statusSubscription?.cancel();

    if (!isConfigured) return;
    _isMonitoring = true;

    if (_pingEnabled) {
      _startPingTimer();
    }

    await WifiMonitorService.initialize(targetSsid: _targetSsid);
    _statusSubscription =
        WifiMonitorService.statusStream.listen(_handleStatusChange);

    // Get initial status
    _currentStatus = await WifiMonitorService.getCurrentStatus();
    notifyListeners();
  }

  Future<void> _handleStatusChange(WifiStatus status) async {
    final previousStatus = _currentStatus;
    _currentStatus = status;

    // Only monitor WiFi when disconnected
    if (status.status == ConnectionStatus.disconnected) {
      await _startMonitoring();
    } else {
      _statusSubscription?.cancel();
    }

    // Handle disconnection
    if (previousStatus.status != ConnectionStatus.disconnected &&
        status.status == ConnectionStatus.disconnected) {
      await _addActivityLog(
          ActivityLog.disconnected(previousStatus.ssid ?? 'Unknown'));
    }
    // Handle connection
    if (status.status == ConnectionStatus.connected && status.ssid != null) {
      await _addActivityLog(ActivityLog.connected(status.ssid!));
    }
    // Handle reconnection to target network - send WOL if device is offline
    if (status.status == ConnectionStatus.reconnected &&
        status.ssid == _targetSsid &&
        _wolDevice?.isValid == true) {
      final result =
          await _ping(_wolDevice!.ipAddress, port: _wolDevice!.pingPort);
      if (!result) {
        await _sendWolPacket();
      }
    }
    notifyListeners();
  }

  Future<void> _sendWolPacket() async {
    if (_wolDevice?.isValid != true) return;

    try {
      final success =
          await WakeOnLanService.sendBroadcastWolPacket(_wolDevice!);

      if (success) {
        await _addActivityLog(ActivityLog.wolSent(_wolDevice!.name));
      } else {
        await _addActivityLog(
            ActivityLog.wolFailed(_wolDevice!.name, 'Failed to send packet'));
      }
    } catch (e) {
      await _addActivityLog(
          ActivityLog.wolFailed(_wolDevice!.name, e.toString()));
    }
  }

  Future<void> sendManualWol() async {
    if (_wolDevice?.isValid == true) {
      await _sendWolPacket();
    }
  }

  Future<void> _addActivityLog(ActivityLog log) async {
    _activityLogs.insert(0, log);
    if (_activityLogs.length > 50) {
      _activityLogs.removeRange(50, _activityLogs.length);
    }
    await StorageService.addActivityLog(log);
    notifyListeners();
  }

  Future<void> clearActivityLogs() async {
    _activityLogs.clear();
    await StorageService.clearActivityLogs();
    notifyListeners();
  }

  Future<void> refreshStatus() async {
    _currentStatus = await WifiMonitorService.getCurrentStatus();
    notifyListeners();
  }

  Future<void> setPingInterval(int minutes) async {
    _pingInterval = minutes;
    await StorageService.setPingInterval(minutes);
    if (_isMonitoring) {
      _startPingTimer();
    }
    notifyListeners();
  }

  Future<void> setTargetSsid(String ssid) async {
    _targetSsid = ssid;
    await StorageService.setTargetSsid(ssid);
    WifiMonitorService.setTargetSsid(ssid);

    if (isConfigured && _isMonitoring) {
      await _addActivityLog(ActivityLog.monitoring(ssid));
    }

    notifyListeners();
  }

  Future<void> setWolDevice(WolDevice device) async {
    _wolDevice = device;
    await StorageService.setWolDevice(device);
    notifyListeners();
  }

  Future<void> _requestNotificationPermission() async {
    if (Platform.isAndroid) {
      final status = await Permission.notification.status;
      if (!status.isGranted) {
        await Permission.notification.request();
      }
    }
  }

  Future<void> requestBatteryOptimizationExemption(BuildContext context) async {
    if (Platform.isAndroid) {
      final status = await Permission.ignoreBatteryOptimizations.request();
      if (status.isGranted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
              content: Text('Battery optimization exemption granted.')),
        );
      } else {
        // Fallback: open battery optimization settings
        await openAppSettings();
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
              content: Text(
                  'Please allow unrestricted background activity in system settings.')),
        );
      }
    }
  }

  Future<void> startMonitoring() async {
    if (!isConfigured) return;
    _isMonitoring = true;
    await StorageService.setMonitoring(true);
    await _startMonitoring();

    if (_pingEnabled) {
      _startPingTimer();
    }

    // Just basic Android permissions, no foreground service
    if (!kIsWeb && Platform.isAndroid) {
      await _requestNotificationPermission();
    }

    await _addActivityLog(ActivityLog.monitoring(_targetSsid!));
    notifyListeners();
  }

  Future<void> stopMonitoring() async {
    _isMonitoring = false;
    await StorageService.setMonitoring(false);
    _statusSubscription?.cancel();
    _pingTimer?.cancel();
    notifyListeners();
  }

  @override
  void dispose() {
    _statusSubscription?.cancel();
    _pingTimer?.cancel();
    WifiMonitorService.dispose();
    super.dispose();
  }
}
