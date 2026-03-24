import 'package:vitalpulse/models/vital_reading.dart';

enum SessionCondition { normal, warning, critical }

class SessionReport {
  SessionReport({
    required this.averageHeartRate,
    required this.averageTemperature,
    required this.minHeartRate,
    required this.maxHeartRate,
    required this.minTemperature,
    required this.maxTemperature,
    required this.condition,
    required this.summary,
  });

  final double averageHeartRate;
  final double averageTemperature;
  final int minHeartRate;
  final int maxHeartRate;
  final double minTemperature;
  final double maxTemperature;
  final SessionCondition condition;
  final String summary;
}

class MonitoringSession {
  MonitoringSession({
    this.id,
    required this.patientId,
    required this.startedAt,
    required this.endedAt,
    required this.reportSummary,
    required this.condition,
    required this.averageHeartRate,
    required this.averageTemperature,
    required this.minHeartRate,
    required this.maxHeartRate,
    required this.minTemperature,
    required this.maxTemperature,
    this.readings = const [],
  });

  final int? id;
  final int patientId;
  final DateTime startedAt;
  final DateTime endedAt;
  final String reportSummary;
  final SessionCondition condition;
  final double averageHeartRate;
  final double averageTemperature;
  final int minHeartRate;
  final int maxHeartRate;
  final double minTemperature;
  final double maxTemperature;
  final List<VitalReading> readings;

  MonitoringSession copyWith({
    int? id,
    List<VitalReading>? readings,
  }) {
    return MonitoringSession(
      id: id ?? this.id,
      patientId: patientId,
      startedAt: startedAt,
      endedAt: endedAt,
      reportSummary: reportSummary,
      condition: condition,
      averageHeartRate: averageHeartRate,
      averageTemperature: averageTemperature,
      minHeartRate: minHeartRate,
      maxHeartRate: maxHeartRate,
      minTemperature: minTemperature,
      maxTemperature: maxTemperature,
      readings: readings ?? this.readings,
    );
  }

  Map<String, Object?> toMap() {
    return {
      'id': id,
      'patient_id': patientId,
      'started_at': startedAt.toIso8601String(),
      'ended_at': endedAt.toIso8601String(),
      'report_summary': reportSummary,
      'condition': condition.name,
      'avg_heart_rate': averageHeartRate,
      'avg_temperature': averageTemperature,
      'min_heart_rate': minHeartRate,
      'max_heart_rate': maxHeartRate,
      'min_temperature': minTemperature,
      'max_temperature': maxTemperature,
    };
  }

  factory MonitoringSession.fromMap(
    Map<String, Object?> map, {
    List<VitalReading> readings = const [],
  }) {
    return MonitoringSession(
      id: map['id'] as int?,
      patientId: map['patient_id'] as int,
      startedAt: DateTime.parse(map['started_at'] as String),
      endedAt: DateTime.parse(map['ended_at'] as String),
      reportSummary: map['report_summary'] as String,
      condition: SessionCondition.values.firstWhere(
        (value) => value.name == map['condition'],
        orElse: () => SessionCondition.normal,
      ),
      averageHeartRate: (map['avg_heart_rate'] as num).toDouble(),
      averageTemperature: (map['avg_temperature'] as num).toDouble(),
      minHeartRate: map['min_heart_rate'] as int,
      maxHeartRate: map['max_heart_rate'] as int,
      minTemperature: (map['min_temperature'] as num).toDouble(),
      maxTemperature: (map['max_temperature'] as num).toDouble(),
      readings: readings,
    );
  }
}
