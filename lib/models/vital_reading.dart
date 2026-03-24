class VitalReading {
  VitalReading({
    this.id,
    this.sessionId,
    required this.heartRate,
    required this.temperature,
    required this.timestamp,
    this.isSimulated = false,
  });

  final int? id;
  final int? sessionId;
  final int heartRate;
  final double temperature;
  final DateTime timestamp;
  final bool isSimulated;

  Map<String, Object?> toMap() {
    return {
      'id': id,
      'session_id': sessionId,
      'heart_rate': heartRate,
      'temperature': temperature,
      'timestamp': timestamp.toIso8601String(),
      'is_simulated': isSimulated ? 1 : 0,
    };
  }

  factory VitalReading.fromMap(Map<String, Object?> map) {
    return VitalReading(
      id: map['id'] as int?,
      sessionId: map['session_id'] as int?,
      heartRate: map['heart_rate'] as int,
      temperature: (map['temperature'] as num).toDouble(),
      timestamp: DateTime.parse(map['timestamp'] as String),
      isSimulated: (map['is_simulated'] as int? ?? 0) == 1,
    );
  }
}
