enum ActivityType {
  connected,
  disconnected,
  wolSent,
  wolFailed,
  monitoring,
}

class ActivityLog {
  final ActivityType type;
  final String message;
  final DateTime timestamp;
  final Map<String, dynamic>? metadata;

  const ActivityLog({
    required this.type,
    required this.message,
    required this.timestamp,
    this.metadata,
  });

  ActivityLog copyWith({
    ActivityType? type,
    String? message,
    DateTime? timestamp,
    Map<String, dynamic>? metadata,
  }) {
    return ActivityLog(
      type: type ?? this.type,
      message: message ?? this.message,
      timestamp: timestamp ?? this.timestamp,
      metadata: metadata ?? this.metadata,
    );
  }

  Map<String, dynamic> toJson() => {
    'type': type.index,
    'message': message,
    'timestamp': timestamp.millisecondsSinceEpoch,
    'metadata': metadata,
  };

  factory ActivityLog.fromJson(Map<String, dynamic> json) => ActivityLog(
    type: ActivityType.values[json['type']],
    message: json['message'],
    timestamp: DateTime.fromMillisecondsSinceEpoch(json['timestamp']),
    metadata: json['metadata'],
  );

  factory ActivityLog.connected(String ssid) => ActivityLog(
    type: ActivityType.connected,
    message: 'Connected to $ssid',
    timestamp: DateTime.now(),
    metadata: {'ssid': ssid},
  );

  factory ActivityLog.disconnected(String ssid) => ActivityLog(
    type: ActivityType.disconnected,
    message: 'Disconnected from $ssid',
    timestamp: DateTime.now(),
    metadata: {'ssid': ssid},
  );

  factory ActivityLog.wolSent(String deviceName) => ActivityLog(
    type: ActivityType.wolSent,
    message: 'Wake-on-LAN sent to $deviceName',
    timestamp: DateTime.now(),
    metadata: {'device': deviceName},
  );

  factory ActivityLog.wolFailed(String deviceName, String error) => ActivityLog(
    type: ActivityType.wolFailed,
    message: 'Failed to send Wake-on-LAN to $deviceName: $error',
    timestamp: DateTime.now(),
    metadata: {'device': deviceName, 'error': error},
  );

  factory ActivityLog.monitoring(String ssid) => ActivityLog(
    type: ActivityType.monitoring,
    message: 'Monitoring $ssid',
    timestamp: DateTime.now(),
    metadata: {'ssid': ssid},
  );

  factory ActivityLog.ping(String ip, {required bool success, String? error}) => ActivityLog(
    type: success ? ActivityType.connected : ActivityType.disconnected,
    message: success
        ? 'Ping to $ip succeeded'
        : 'Ping to $ip failed${error != null ? ': $error' : ''}',
    timestamp: DateTime.now(),
    metadata: {'ip': ip, if (error != null) 'error': error},
  );
}