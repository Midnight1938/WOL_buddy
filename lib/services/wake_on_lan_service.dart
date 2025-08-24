import 'dart:io';
import 'dart:typed_data';
import 'package:wolbuddy/models/wol_device.dart';

class WakeOnLanService {
  static Future<bool> sendWolPacket(WolDevice device) async {
    try {
      final packet = _createWolPacket(device.macAddress);
      final socket = await RawDatagramSocket.bind(InternetAddress.anyIPv4, 0);

      socket.broadcastEnabled = true;

      final address = InternetAddress(device.ipAddress);
      final result = socket.send(packet, address, device.port);

      socket.close();

      return result > 0;
    } catch (e) {
      print('Error sending WOL packet: $e');
      return false;
    }
  }

  static Future<bool> sendBroadcastWolPacket(WolDevice device) async {
    try {
      final packet = _createWolPacket(device.macAddress);
      final socket = await RawDatagramSocket.bind(InternetAddress.anyIPv4, 0);

      socket.broadcastEnabled = true;

      // Send to broadcast addresses
      final broadcastAddresses = _getBroadcastAddresses();
      bool anySent = false;

      for (final address in broadcastAddresses) {
        final result = socket.send(packet, address, device.port);
        if (result > 0) anySent = true;
      }

      socket.close();

      return anySent;
    } catch (e) {
      print('Error sending broadcast WOL packet: $e');
      return false;
    }
  }

  static Uint8List _createWolPacket(String macAddress) {
    // Remove separators and convert to bytes
    final cleanMac = macAddress.replaceAll(RegExp(r'[:-]'), '').toLowerCase();
    final macBytes = Uint8List(6);

    for (int i = 0; i < 6; i++) {
      macBytes[i] = int.parse(cleanMac.substring(i * 2, i * 2 + 2), radix: 16);
    }

    // Create WOL packet: 6 bytes of 0xFF followed by 16 repetitions of MAC
    final packet = Uint8List(102); // 6 + (6 * 16) = 102 bytes

    // Fill first 6 bytes with 0xFF
    for (int i = 0; i < 6; i++) {
      packet[i] = 0xFF;
    }

    // Repeat MAC address 16 times
    for (int i = 0; i < 16; i++) {
      for (int j = 0; j < 6; j++) {
        packet[6 + i * 6 + j] = macBytes[j];
      }
    }

    return packet;
  }

  static List<InternetAddress> _getBroadcastAddresses() {
    return [
      InternetAddress('255.255.255.255'), // Limited broadcast
      InternetAddress('192.168.1.255'), // Common subnet broadcast
      InternetAddress('192.168.0.255'), // Common subnet broadcast
      InternetAddress('10.0.0.255'), // Common subnet broadcast
    ];
  }

  static bool isValidMacAddress(String mac) {
    final regex = RegExp(r'^([0-9A-Fa-f]{2}[:-]){5}([0-9A-Fa-f]{2})$');
    return regex.hasMatch(mac);
  }

  static String formatMacAddress(String mac) {
    final clean = mac.replaceAll(RegExp(r'[:-]'), '').toUpperCase();
    if (clean.length != 12) return mac;

    return '${clean.substring(0, 2)}:${clean.substring(2, 4)}:'
        '${clean.substring(4, 6)}:${clean.substring(6, 8)}:'
        '${clean.substring(8, 10)}:${clean.substring(10, 12)}';
  }
}
