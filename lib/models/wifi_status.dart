enum ConnectionStatus {
  disconnected,
  connected,
  monitoring,
  reconnected,
}

class WifiStatus {
  final ConnectionStatus status;
  final String? ssid;
  final String? bssid;
  final DateTime timestamp;
  final String? ipAddress;

  const WifiStatus({
    required this.status,
    this.ssid,
    this.bssid,
    required this.timestamp,
    this.ipAddress,
  });

  WifiStatus copyWith({
    ConnectionStatus? status,
    String? ssid,
    String? bssid,
    DateTime? timestamp,
    String? ipAddress,
  }) {
    return WifiStatus(
      status: status ?? this.status,
      ssid: ssid ?? this.ssid,
      bssid: bssid ?? this.bssid,
      timestamp: timestamp ?? this.timestamp,
      ipAddress: ipAddress ?? this.ipAddress,
    );
  }

  Map<String, dynamic> toJson() => {
    'status': status.index,
    'ssid': ssid,
    'bssid': bssid,
    'timestamp': timestamp.millisecondsSinceEpoch,
    'ipAddress': ipAddress,
  };

  factory WifiStatus.fromJson(Map<String, dynamic> json) => WifiStatus(
    status: ConnectionStatus.values[json['status']],
    ssid: json['ssid'],
    bssid: json['bssid'],
    timestamp: DateTime.fromMillisecondsSinceEpoch(json['timestamp']),
    ipAddress: json['ipAddress'],
  );
}