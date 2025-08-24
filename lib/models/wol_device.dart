class WolDevice {
  final String name;
  final String macAddress;
  final String ipAddress;
  final int port; // WOL port
  final int pingPort; // Port to check online status

  const WolDevice({
    required this.name,
    required this.macAddress,
    required this.ipAddress,
    this.port = 9,
    this.pingPort = 80,
  });

  WolDevice copyWith({
    String? name,
    String? macAddress,
    String? ipAddress,
    int? port,
    int? pingPort,
  }) {
    return WolDevice(
      name: name ?? this.name,
      macAddress: macAddress ?? this.macAddress,
      ipAddress: ipAddress ?? this.ipAddress,
      port: port ?? this.port,
      pingPort: pingPort ?? this.pingPort,
    );
  }

  Map<String, dynamic> toJson() => {
    'name': name,
    'macAddress': macAddress,
    'ipAddress': ipAddress,
    'port': port,
    'pingPort': pingPort,
  };

  factory WolDevice.fromJson(Map<String, dynamic> json) => WolDevice(
    name: json['name'],
    macAddress: json['macAddress'],
    ipAddress: json['ipAddress'],
    port: json['port'] ?? 9,
    pingPort: json['pingPort'] ?? 80,
  );

  bool get isValid {
    return name.isNotEmpty &&
           macAddress.isNotEmpty &&
           ipAddress.isNotEmpty &&
           _isValidMacAddress(macAddress) &&
           _isValidIpAddress(ipAddress);
  }

  static bool _isValidMacAddress(String mac) {
    final regex = RegExp(r'^([0-9A-Fa-f]{2}[:-]){5}([0-9A-Fa-f]{2})$');
    return regex.hasMatch(mac);
  }

  static bool _isValidIpAddress(String ip) {
    final regex = RegExp(r'^(\d{1,3}\.){3}\d{1,3}$');
    if (!regex.hasMatch(ip)) return false;
    
    final parts = ip.split('.');
    for (final part in parts) {
      final value = int.tryParse(part);
      if (value == null || value < 0 || value > 255) return false;
    }
    return true;
  }
}