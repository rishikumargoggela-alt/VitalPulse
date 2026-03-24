import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:vitalpulse/screens/patient_screen.dart';
import 'package:vitalpulse/services/bluetooth_service.dart';
import 'package:vitalpulse/state/app_state.dart';
import 'package:vitalpulse/theme/app_theme.dart';
import 'package:vitalpulse/widgets/glass_card.dart';
import 'package:vitalpulse/widgets/status_chip.dart';

class DeviceConnectionScreen extends StatefulWidget {
  const DeviceConnectionScreen({super.key});

  static const routeName = '/connect';

  @override
  State<DeviceConnectionScreen> createState() => _DeviceConnectionScreenState();
}

class _DeviceConnectionScreenState extends State<DeviceConnectionScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<AppState>().refreshDevices();
    });
  }

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();

    return Scaffold(
      appBar: AppBar(title: const Text('Connect Device')),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            GlassCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Text(
                        'ESP32 / BLE Connection',
                        style: Theme.of(context).textTheme.titleLarge,
                      ),
                      const Spacer(),
                      Switch.adaptive(
                        value: state.devicePowerEnabled,
                        activeColor: AppTheme.primary,
                        onChanged: state.setDevicePower,
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  StatusChip(
                    state: state.connectionState,
                    isReceivingData: state.isReceivingData,
                  ),
                  const SizedBox(height: 12),
                  Text(
                    'Connect to a live ESP32 device or use VitalPulse Simulator for testing mode.',
                    style: Theme.of(context).textTheme.bodyMedium,
                  ),
                  if (state.errorMessage != null) ...[
                    const SizedBox(height: 12),
                    Text(
                      state.errorMessage!,
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                            color: AppTheme.danger,
                          ),
                    ),
                  ],
                ],
              ),
            ),
            const SizedBox(height: 18),
            Row(
              children: [
                Text(
                  'Available Devices',
                  style: Theme.of(context).textTheme.titleLarge,
                ),
                const Spacer(),
                IconButton(
                  onPressed: state.devicePowerEnabled ? state.refreshDevices : null,
                  icon: const Icon(Icons.refresh_rounded),
                ),
              ],
            ),
            const SizedBox(height: 10),
            Expanded(
              child: state.discoveredDevices.isEmpty
                  ? GlassCard(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            Icons.bluetooth_searching_rounded,
                            size: 46,
                            color: AppTheme.primary,
                          ),
                          const SizedBox(height: 12),
                          Text(
                            'Scanning for nearby devices...',
                            style: Theme.of(context).textTheme.titleLarge,
                          ),
                          const SizedBox(height: 6),
                          Text(
                            'Keep your ESP32 powered on, or refresh again in a moment.',
                            textAlign: TextAlign.center,
                            style: Theme.of(context).textTheme.bodyMedium,
                          ),
                        ],
                      ),
                    )
                  : ListView.separated(
                      itemCount: state.discoveredDevices.length,
                      separatorBuilder: (_, __) => const SizedBox(height: 12),
                      itemBuilder: (context, index) {
                        final device = state.discoveredDevices[index];
                        return GlassCard(
                          child: ListTile(
                            contentPadding: EdgeInsets.zero,
                            leading: CircleAvatar(
                              backgroundColor: device.isSimulated
                                  ? AppTheme.accent.withAlpha(46)
                                  : AppTheme.primary.withAlpha(46),
                              child: Icon(
                                device.isSimulated
                                    ? Icons.science_rounded
                                    : Icons.bluetooth_rounded,
                                color: device.isSimulated
                                    ? AppTheme.accent
                                    : AppTheme.primary,
                              ),
                            ),
                            title: Text(device.name),
                            subtitle: Text(
                              device.isSimulated
                                  ? 'Simulation mode'
                                  : 'RSSI ${device.rssi ?? '--'}',
                            ),
                            trailing: FilledButton(
                              onPressed: !state.devicePowerEnabled
                                  ? null
                                  : () async {
                                      await state.connectToDevice(device);
                                      if (!context.mounted) {
                                        return;
                                      }
                                      if (state.connectionState !=
                                          DeviceConnectionState.disconnected) {
                                        Navigator.pushNamed(
                                          context,
                                          PatientScreen.routeName,
                                        );
                                      }
                                    },
                              style: FilledButton.styleFrom(
                                backgroundColor: AppTheme.primary,
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(18),
                                ),
                              ),
                              child: const Text('Connect'),
                            ),
                          ),
                        );
                      },
                    ),
            ),
          ],
        ),
      ),
    );
  }
}
