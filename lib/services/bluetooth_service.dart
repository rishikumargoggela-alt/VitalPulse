import 'dart:async';
import 'dart:convert';
import 'dart:math';

import 'package:flutter_blue_plus/flutter_blue_plus.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:vitalpulse/models/vital_reading.dart';

enum DeviceConnectionState { disconnected, connecting, connected }

class DeviceScanResult {
  DeviceScanResult({
    required this.id,
    required this.name,
    this.device,
    this.rssi,
    this.isSimulated = false,
  });

  final String id;
  final String name;
  final BluetoothDevice? device;
  final int? rssi;
  final bool isSimulated;
}

class BluetoothMonitoringService {
  final StreamController<List<DeviceScanResult>> _devicesController =
      StreamController<List<DeviceScanResult>>.broadcast();
  final StreamController<VitalReading> _readingsController =
      StreamController<VitalReading>.broadcast();
  final StreamController<DeviceConnectionState> _stateController =
      StreamController<DeviceConnectionState>.broadcast();

  BluetoothDevice? _connectedDevice;
  StreamSubscription<List<ScanResult>>? _scanSubscription;
  StreamSubscription<List<int>>? _characteristicSubscription;
  StreamSubscription<BluetoothConnectionState>? _deviceStateSubscription;
  Timer? _simulationTimer;

  Stream<List<DeviceScanResult>> get devicesStream => _devicesController.stream;
  Stream<VitalReading> get readingsStream => _readingsController.stream;
  Stream<DeviceConnectionState> get stateStream => _stateController.stream;

  Future<void> scanForDevices() async {
    await _ensurePermissions();
    final results = <String, DeviceScanResult>{
      'simulation': DeviceScanResult(
        id: 'simulation',
        name: 'VitalPulse Simulator',
        isSimulated: true,
      ),
    };
    _devicesController.add(results.values.toList());

    await FlutterBluePlus.stopScan();
    _scanSubscription?.cancel();
    _scanSubscription = FlutterBluePlus.scanResults.listen((scanResults) {
      for (final result in scanResults) {
        final name = result.device.platformName.isNotEmpty
            ? result.device.platformName
            : result.advertisementData.localName;
        if (name.isEmpty) {
          continue;
        }
        results[result.device.remoteId.str] = DeviceScanResult(
          id: result.device.remoteId.str,
          name: name,
          device: result.device,
          rssi: result.rssi,
        );
      }
      _devicesController.add(results.values.toList());
    });

    await FlutterBluePlus.startScan(timeout: const Duration(seconds: 5));
  }

  Future<void> connect(DeviceScanResult target) async {
    await disconnect();
    _stateController.add(DeviceConnectionState.connecting);

    if (target.isSimulated) {
      _startSimulation();
      _stateController.add(DeviceConnectionState.connected);
      return;
    }

    final device = target.device;
    if (device == null) {
      _stateController.add(DeviceConnectionState.disconnected);
      return;
    }

    _connectedDevice = device;
    await device.connect(timeout: const Duration(seconds: 10));
    _deviceStateSubscription = device.connectionState.listen((state) {
      if (state == BluetoothConnectionState.connected) {
        _stateController.add(DeviceConnectionState.connected);
      } else if (state == BluetoothConnectionState.connecting) {
        _stateController.add(DeviceConnectionState.connecting);
      } else {
        _stateController.add(DeviceConnectionState.disconnected);
      }
    });

    final services = await device.discoverServices();
    BluetoothCharacteristic? streamCharacteristic;

    for (final service in services) {
      for (final characteristic in service.characteristics) {
        if (characteristic.properties.notify ||
            characteristic.properties.indicate) {
          streamCharacteristic = characteristic;
          break;
        }
      }
      if (streamCharacteristic != null) {
        break;
      }
    }

    if (streamCharacteristic == null) {
      throw Exception('No notifying BLE characteristic found on device.');
    }

    await streamCharacteristic.setNotifyValue(true);
    _characteristicSubscription =
        streamCharacteristic.onValueReceived.listen((payload) {
      final rawValue = utf8.decode(payload, allowMalformed: true).trim();
      final reading = _parsePayload(rawValue);
      if (reading != null) {
        _readingsController.add(reading);
      }
    });
  }

  Future<void> disconnect() async {
    _simulationTimer?.cancel();
    _simulationTimer = null;
    await _characteristicSubscription?.cancel();
    await _deviceStateSubscription?.cancel();
    await _scanSubscription?.cancel();

    if (_connectedDevice != null) {
      await _connectedDevice!.disconnect();
      _connectedDevice = null;
    }

    _stateController.add(DeviceConnectionState.disconnected);
  }

  Future<void> dispose() async {
    await disconnect();
    await _devicesController.close();
    await _readingsController.close();
    await _stateController.close();
  }

  Future<void> _ensurePermissions() async {
    await [
      Permission.bluetoothScan,
      Permission.bluetoothConnect,
      Permission.locationWhenInUse,
    ].request();
  }

  VitalReading? _parsePayload(String rawValue) {
    try {
      final segments = rawValue.split(',');
      final heartSegment = segments.firstWhere((item) => item.contains('HEART'));
      final tempSegment = segments.firstWhere((item) => item.contains('TEMP'));
      final heart = int.parse(heartSegment.split(':').last.trim());
      final temp = double.parse(tempSegment.split(':').last.trim());
      return VitalReading(
        heartRate: heart,
        temperature: temp,
        timestamp: DateTime.now(),
      );
    } catch (_) {
      return null;
    }
  }

  void _startSimulation() {
    final random = Random();
    _simulationTimer = Timer.periodic(const Duration(seconds: 2), (_) {
      final reading = VitalReading(
        heartRate: 68 + random.nextInt(35),
        temperature: 36.0 + random.nextDouble() * 2.2,
        timestamp: DateTime.now(),
        isSimulated: true,
      );
      _readingsController.add(reading);
    });
  }
}
