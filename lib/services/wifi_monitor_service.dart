import 'dart:async';
import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:network_info_plus/network_info_plus.dart';
import 'package:wolbuddy/models/wifi_status.dart';

class WifiMonitorService {
  static final Connectivity _connectivity = Connectivity();
  static final NetworkInfo _networkInfo = NetworkInfo();
  static StreamSubscription<List<ConnectivityResult>>? _subscription;
  static final StreamController<WifiStatus> _statusController =
      StreamController<WifiStatus>.broadcast();

  static Stream<WifiStatus> get statusStream => _statusController.stream;
  static WifiStatus? _lastStatus;
  static String? _targetSsid;
  static bool _wasConnectedToTarget = false;

  static Future<void> initialize({String? targetSsid}) async {
    _targetSsid = targetSsid;
    await _updateStatus();
    _startMonitoring();
  }

  static void setTargetSsid(String ssid) {
    _targetSsid = ssid;
    _wasConnectedToTarget = false;
  }

  static void _startMonitoring() {
    _subscription?.cancel();
    _subscription =
        _connectivity.onConnectivityChanged.listen(_handleConnectivityChange);
  }

  static Future<void> _handleConnectivityChange(
      List<ConnectivityResult> results) async {
    await _updateStatus();
  }

  static Future<void> _updateStatus() async {
    try {
      final connectivityResults = await _connectivity.checkConnectivity();
      final isWifiConnected =
          connectivityResults.contains(ConnectivityResult.wifi);

      if (!isWifiConnected) {
        final newStatus = WifiStatus(
          status: ConnectionStatus.disconnected,
          timestamp: DateTime.now(),
        );

        if (_wasConnectedToTarget) {
          _wasConnectedToTarget = false;
          // This represents a disconnection from our target network
          _emitStatus(newStatus);
        } else {
          _emitStatus(newStatus);
        }
        return;
      }

      // Get current WiFi info
      final ssid = await _networkInfo.getWifiName();
      final bssid = await _networkInfo.getWifiBSSID();
      final ip = await _networkInfo.getWifiIP();

      // Clean up SSID (remove quotes if present)
      final cleanSsid = ssid?.replaceAll('"', '') ?? 'Unknown';

      ConnectionStatus status;
      if (_targetSsid != null && cleanSsid == _targetSsid) {
        if (!_wasConnectedToTarget) {
          // Just connected to target network
          status = ConnectionStatus.reconnected;
          _wasConnectedToTarget = true;
        } else {
          // Already connected to target network
          status = ConnectionStatus.connected;
        }
      } else {
        // Connected to different network
        status = ConnectionStatus.connected;
        _wasConnectedToTarget = false;
      }

      final newStatus = WifiStatus(
        status: status,
        ssid: cleanSsid,
        bssid: bssid,
        ipAddress: ip,
        timestamp: DateTime.now(),
      );

      _emitStatus(newStatus);
    } catch (e) {
      print('Error updating WiFi status: $e');
      _emitStatus(WifiStatus(
        status: ConnectionStatus.disconnected,
        timestamp: DateTime.now(),
      ));
    }
  }

  static void _emitStatus(WifiStatus status) {
    _lastStatus = status;
    _statusController.add(status);
  }

  static Future<WifiStatus> getCurrentStatus() async {
    await _updateStatus();
    return _lastStatus ??
        WifiStatus(
          status: ConnectionStatus.disconnected,
          timestamp: DateTime.now(),
        );
  }

  static WifiStatus? getLastKnownStatus() => _lastStatus;

  static Future<List<String>> scanAvailableNetworks() async {
    // Note: WiFi scanning requires additional permissions and platform-specific code
    // For this implementation, we'll return the current network if connected
    try {
      final ssid = await _networkInfo.getWifiName();
      final cleanSsid = ssid?.replaceAll('"', '') ?? '';
      return cleanSsid.isNotEmpty ? [cleanSsid] : [];
    } catch (e) {
      return [];
    }
  }

  static void dispose() {
    _subscription?.cancel();
    _statusController.close();
  }

  static bool isMonitoringTarget() => _targetSsid != null;
  static String? get targetSsid => _targetSsid;
}
