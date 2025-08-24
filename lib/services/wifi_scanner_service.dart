import 'dart:async';
import 'package:wifi_scan/wifi_scan.dart';
import 'package:permission_handler/permission_handler.dart';

class WiFiScannerService {
  static final WiFiScannerService _instance = WiFiScannerService._internal();
  factory WiFiScannerService() => _instance;
  WiFiScannerService._internal();

  Future<bool> canScan() async {
    // Check location permission first
    final locationStatus = await Permission.location.status;
    if (locationStatus.isDenied) {
      final result = await Permission.location.request();
      if (result.isDenied) {
        return false;
      }
    }
    
    final can = await WiFiScan.instance.canGetScannedResults(askPermissions: true);
    return can == CanGetScannedResults.yes;
  }

  Future<List<WiFiAccessPoint>> scanNetworks() async {
    try {
      final canScan = await this.canScan();
      if (!canScan) {
        throw Exception('Cannot scan for WiFi networks. Please grant location permissions.');
      }

      // Start scanning
      await WiFiScan.instance.startScan();
      
      // Wait a bit for scan to complete
      await Future.delayed(const Duration(seconds: 3));
      
      // Get results
      final accessPoints = await WiFiScan.instance.getScannedResults();
      
      // Remove duplicates and sort by signal strength
      final Map<String, WiFiAccessPoint> uniqueNetworks = {};
      for (final ap in accessPoints) {
        if (ap.ssid.isNotEmpty) {
          if (!uniqueNetworks.containsKey(ap.ssid) || 
              ap.level > uniqueNetworks[ap.ssid]!.level) {
            uniqueNetworks[ap.ssid] = ap;
          }
        }
      }
      
      final sortedNetworks = uniqueNetworks.values.toList()
        ..sort((a, b) => b.level.compareTo(a.level));
      
      return sortedNetworks;
    } catch (e) {
      throw Exception('Failed to scan WiFi networks: $e');
    }
  }

  String getSignalStrength(int level) {
    if (level >= -50) return 'Excellent';
    if (level >= -60) return 'Good';
    if (level >= -70) return 'Fair';
    if (level >= -80) return 'Poor';
    return 'Very Poor';
  }

  int getSignalBars(int level) {
    if (level >= -50) return 4;
    if (level >= -60) return 3;
    if (level >= -70) return 2;
    if (level >= -80) return 1;
    return 0;
  }
}