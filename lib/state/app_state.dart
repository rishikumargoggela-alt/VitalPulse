import 'dart:async';

import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';
import 'package:vitalpulse/models/monitoring_session.dart';
import 'package:vitalpulse/models/patient.dart';
import 'package:vitalpulse/models/vital_reading.dart';
import 'package:vitalpulse/services/bluetooth_service.dart';
import 'package:vitalpulse/services/database_service.dart';

class AppState extends ChangeNotifier {
  final DatabaseService _databaseService = DatabaseService.instance;
  final BluetoothMonitoringService _bluetoothService =
      BluetoothMonitoringService();

  List<Patient> patients = [];
  List<MonitoringSession> sessions = [];
  List<DeviceScanResult> discoveredDevices = [];
  List<VitalReading> liveReadings = [];
  Patient? activePatient;
  DeviceScanResult? selectedDevice;
  DeviceConnectionState connectionState = DeviceConnectionState.disconnected;
  MonitoringSession? latestReport;
  bool isMonitoring = false;
  bool isReceivingData = false;
  bool devicePowerEnabled = true;
  String? errorMessage;
  DateTime? _sessionStartedAt;
  StreamSubscription<List<DeviceScanResult>>? _deviceSubscription;
  StreamSubscription<VitalReading>? _readingSubscription;
  StreamSubscription<DeviceConnectionState>? _stateSubscription;
  Timer? _receivingIndicatorTimer;

  Future<void> initialize() async {
    await _loadPatients();
    await _loadSessions();
    _bindStreams();
  }

  void _bindStreams() {
    _deviceSubscription = _bluetoothService.devicesStream.listen((devices) {
      discoveredDevices = devices;
      notifyListeners();
    });

    _readingSubscription = _bluetoothService.readingsStream.listen((reading) {
      if (_sessionStartedAt == null) {
        _sessionStartedAt = reading.timestamp;
      }
      liveReadings = [...liveReadings, reading];
      if (liveReadings.length > 30) {
        liveReadings = liveReadings.sublist(liveReadings.length - 30);
      }
      isReceivingData = true;
      _receivingIndicatorTimer?.cancel();
      _receivingIndicatorTimer = Timer(const Duration(milliseconds: 900), () {
        isReceivingData = false;
        notifyListeners();
      });
      notifyListeners();
    });

    _stateSubscription = _bluetoothService.stateStream.listen((state) {
      connectionState = state;
      if (state == DeviceConnectionState.disconnected) {
        isMonitoring = false;
      }
      notifyListeners();
    });
  }

  Future<void> refreshDevices() async {
    errorMessage = null;
    notifyListeners();
    try {
      await _bluetoothService.scanForDevices();
    } catch (error) {
      errorMessage = error.toString();
      notifyListeners();
    }
  }

  Future<void> connectToDevice(DeviceScanResult device) async {
    selectedDevice = device;
    errorMessage = null;
    notifyListeners();
    try {
      await _bluetoothService.connect(device);
      isMonitoring = true;
      notifyListeners();
    } catch (error) {
      errorMessage = error.toString();
      connectionState = DeviceConnectionState.disconnected;
      notifyListeners();
    }
  }

  Future<void> disconnectDevice() async {
    await _bluetoothService.disconnect();
    isMonitoring = false;
    notifyListeners();
  }

  Future<void> addPatient({
    required String patientCode,
    required String name,
    required int age,
    required String gender,
  }) async {
    final id = await _databaseService.insertPatient(
      Patient(
        patientCode: patientCode,
        name: name,
        age: age,
        gender: gender,
      ),
    );
    await _loadPatients();
    activePatient = patients.firstWhere((patient) => patient.id == id);
    notifyListeners();
  }

  void selectPatient(Patient patient) {
    activePatient = patient;
    notifyListeners();
  }

  void setDevicePower(bool enabled) {
    devicePowerEnabled = enabled;
    if (!enabled) {
      disconnectDevice();
    }
    notifyListeners();
  }

  SessionReport analyzeReadings(List<VitalReading> readings) {
    final avgHeart = readings.fold<int>(0, (sum, item) => sum + item.heartRate) /
        readings.length;
    final avgTemp =
        readings.fold<double>(0, (sum, item) => sum + item.temperature) /
            readings.length;
    final minHeart =
        readings.map((item) => item.heartRate).reduce((a, b) => a < b ? a : b);
    final maxHeart =
        readings.map((item) => item.heartRate).reduce((a, b) => a > b ? a : b);
    final minTemp = readings
        .map((item) => item.temperature)
        .reduce((a, b) => a < b ? a : b);
    final maxTemp = readings
        .map((item) => item.temperature)
        .reduce((a, b) => a > b ? a : b);

    final avgHeartStatus = _heartRateStatus(avgHeart);
    final avgTempStatus = _temperatureStatus(avgTemp);

    SessionCondition condition = SessionCondition.normal;
    if (avgHeartStatus != 'Normal' || avgTempStatus != 'Normal') {
      condition = SessionCondition.warning;
    }
    if (avgHeart > 115 || avgHeart < 50 || avgTemp > 38.5 || avgTemp < 35.5) {
      condition = SessionCondition.critical;
    }

    final summary = switch (condition) {
      SessionCondition.normal =>
        'Patient vitals are within expected range. Routine monitoring can continue.',
      SessionCondition.warning =>
        'Patient shows slightly elevated heart rate and mild temperature variation. Monitoring recommended.',
      SessionCondition.critical =>
        'Patient shows significant vital-sign deviation. Prompt clinical review is advised.',
    };

    return SessionReport(
      averageHeartRate: avgHeart,
      averageTemperature: avgTemp,
      minHeartRate: minHeart,
      maxHeartRate: maxHeart,
      minTemperature: minTemp,
      maxTemperature: maxTemp,
      condition: condition,
      summary: summary,
    );
  }

  Future<MonitoringSession?> saveCurrentSession() async {
    if (activePatient == null || liveReadings.isEmpty || activePatient!.id == null) {
      return null;
    }

    final report = analyzeReadings(liveReadings);
    final session = MonitoringSession(
      patientId: activePatient!.id!,
      startedAt: _sessionStartedAt ?? liveReadings.first.timestamp,
      endedAt: liveReadings.last.timestamp,
      reportSummary: report.summary,
      condition: report.condition,
      averageHeartRate: report.averageHeartRate,
      averageTemperature: report.averageTemperature,
      minHeartRate: report.minHeartRate,
      maxHeartRate: report.maxHeartRate,
      minTemperature: report.minTemperature,
      maxTemperature: report.maxTemperature,
      readings: List<VitalReading>.from(liveReadings),
    );

    final id = await _databaseService.insertSession(session);
    latestReport = session.copyWith(id: id);
    await _loadSessions();
    liveReadings = [];
    _sessionStartedAt = null;
    notifyListeners();
    return latestReport;
  }

  Future<void> exportSessionReport(MonitoringSession session) async {
    final patient = patients.firstWhere((item) => item.id == session.patientId);
    final pdf = pw.Document();
    final formatter = DateFormat('dd MMM yyyy, hh:mm a');

    pdf.addPage(
      pw.MultiPage(
        pageFormat: PdfPageFormat.a4,
        build: (context) {
          return [
            pw.Text(
              'VitalPulse Health Report',
              style: pw.TextStyle(
                fontSize: 24,
                fontWeight: pw.FontWeight.bold,
              ),
            ),
            pw.SizedBox(height: 16),
            pw.Text('Patient: ${patient.name} (${patient.patientCode})'),
            pw.Text('Captured: ${formatter.format(session.endedAt)}'),
            pw.SizedBox(height: 12),
            pw.Text(
              'Average Heart Rate: ${session.averageHeartRate.toStringAsFixed(1)} BPM',
            ),
            pw.Text(
              'Average Temperature: ${session.averageTemperature.toStringAsFixed(1)} °C',
            ),
            pw.Text(
              'Heart Range: ${session.minHeartRate} - ${session.maxHeartRate} BPM',
            ),
            pw.Text(
              'Temperature Range: ${session.minTemperature.toStringAsFixed(1)} - ${session.maxTemperature.toStringAsFixed(1)} °C',
            ),
            pw.SizedBox(height: 12),
            pw.Text('Condition: ${session.condition.name.toUpperCase()}'),
            pw.SizedBox(height: 8),
            pw.Text(session.reportSummary),
          ];
        },
      ),
    );

    await Printing.layoutPdf(onLayout: (format) async => pdf.save());
  }

  List<MonitoringSession> sessionsForPatient(int? patientId) {
    if (patientId == null) {
      return sessions;
    }
    return sessions.where((item) => item.patientId == patientId).toList();
  }

  String formatSessionTimestamp(DateTime value) {
    return DateFormat('dd MMM yyyy, hh:mm a').format(value);
  }

  String _heartRateStatus(double value) {
    if (value < 60) {
      return 'Low';
    }
    if (value <= 100) {
      return 'Normal';
    }
    return 'High';
  }

  String _temperatureStatus(double value) {
    if (value < 36) {
      return 'Low';
    }
    if (value <= 37.5) {
      return 'Normal';
    }
    return 'Fever';
  }

  Future<void> _loadPatients() async {
    patients = await _databaseService.getPatients();
    if (patients.isNotEmpty && activePatient == null) {
      activePatient = patients.first;
    }
  }

  Future<void> _loadSessions() async {
    sessions = await _databaseService.getSessions();
  }

  @override
  void dispose() {
    _receivingIndicatorTimer?.cancel();
    _deviceSubscription?.cancel();
    _readingSubscription?.cancel();
    _stateSubscription?.cancel();
    _bluetoothService.dispose();
    super.dispose();
  }
}
