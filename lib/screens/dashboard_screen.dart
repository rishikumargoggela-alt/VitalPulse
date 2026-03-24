import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:vitalpulse/screens/history_screen.dart';
import 'package:vitalpulse/screens/report_screen.dart';
import 'package:vitalpulse/state/app_state.dart';
import 'package:vitalpulse/theme/app_theme.dart';
import 'package:vitalpulse/widgets/glass_card.dart';
import 'package:vitalpulse/widgets/live_metric_card.dart';
import 'package:vitalpulse/widgets/reading_chart.dart';
import 'package:vitalpulse/widgets/status_chip.dart';

class DashboardScreen extends StatelessWidget {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    final latest = state.liveReadings.isNotEmpty ? state.liveReadings.last : null;
    final heartColor = _heartColor(latest?.heartRate);
    final tempColor = _temperatureColor(latest?.temperature);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Live Monitoring'),
        actions: [
          IconButton(
            onPressed: () => Navigator.pushNamed(context, HistoryScreen.routeName),
            icon: const Icon(Icons.history_rounded),
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            GlassCard(
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          state.activePatient?.name ?? 'No patient selected',
                          style: Theme.of(context).textTheme.titleLarge,
                        ),
                        const SizedBox(height: 6),
                        Text(
                          state.activePatient == null
                              ? 'Select a patient to save sessions.'
                              : 'Device: ${state.selectedDevice?.name ?? 'Not selected'}',
                          style: Theme.of(context).textTheme.bodyMedium,
                        ),
                      ],
                    ),
                  ),
                  StatusChip(
                    state: state.connectionState,
                    isReceivingData: state.isReceivingData,
                  ),
                ],
              ),
            ),
            const SizedBox(height: 18),
            Row(
              children: [
                Expanded(
                  child: LiveMetricCard(
                    label: 'Heart Rate',
                    value: latest?.heartRate.toString() ?? '--',
                    unit: 'BPM',
                    icon: Icons.favorite_rounded,
                    color: heartColor,
                    animate: true,
                    subtitle: _heartSubtitle(latest?.heartRate),
                  ),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: LiveMetricCard(
                    label: 'Temperature',
                    value: latest?.temperature.toStringAsFixed(1) ?? '--',
                    unit: '°C',
                    icon: Icons.thermostat_rounded,
                    color: tempColor,
                    subtitle: _temperatureSubtitle(latest?.temperature),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 18),
            GlassCard(
              child: Wrap(
                spacing: 10,
                runSpacing: 10,
                children: [
                  _InsightPill(
                    label: "Heart: ${_heartSubtitle(latest?.heartRate)}",
                    color: heartColor,
                  ),
                  _InsightPill(
                    label: "Temp: ${_temperatureSubtitle(latest?.temperature)}",
                    color: tempColor,
                  ),
                  _InsightPill(
                    label: 'Readings: ${state.liveReadings.length}',
                    color: AppTheme.primary,
                  ),
                ],
              ),
            ),
            const SizedBox(height: 18),
            if (state.liveReadings.isNotEmpty) ...[
              ReadingChart(
                title: 'Heart Rate Trend',
                readings: state.liveReadings,
                extractor: (reading) => reading.heartRate.toDouble(),
                color: AppTheme.accent,
                unit: 'BPM',
              ),
              const SizedBox(height: 18),
              ReadingChart(
                title: 'Temperature Trend',
                readings: state.liveReadings,
                extractor: (reading) => reading.temperature,
                color: AppTheme.primary,
                unit: '°C',
              ),
            ] else
              const GlassCard(
                child: Text(
                  'Waiting for incoming readings from the connected device...',
                ),
              ),
            const SizedBox(height: 18),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: state.disconnectDevice,
                    style: OutlinedButton.styleFrom(
                      minimumSize: const Size.fromHeight(54),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(20),
                      ),
                    ),
                    child: const Text('Disconnect'),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: FilledButton(
                    onPressed: state.liveReadings.isEmpty || state.activePatient == null
                        ? null
                        : () async {
                            final report = await state.saveCurrentSession();
                            if (context.mounted && report != null) {
                              Navigator.pushNamed(context, ReportScreen.routeName);
                            }
                          },
                    style: FilledButton.styleFrom(
                      backgroundColor: AppTheme.primary,
                      minimumSize: const Size.fromHeight(54),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(20),
                      ),
                    ),
                    child: const Text('Generate Report'),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Color _heartColor(int? heartRate) {
    if (heartRate == null) {
      return AppTheme.accent;
    }
    if (heartRate < 60 || heartRate > 100) {
      return AppTheme.danger;
    }
    return AppTheme.accent;
  }

  Color _temperatureColor(double? temp) {
    if (temp == null) {
      return AppTheme.primary;
    }
    if (temp < 36) {
      return AppTheme.cool;
    }
    if (temp > 37.5) {
      return AppTheme.danger;
    }
    return AppTheme.success;
  }

  String _heartSubtitle(int? heartRate) {
    if (heartRate == null) {
      return 'Awaiting live data';
    }
    if (heartRate < 60) {
      return 'Low heart rate';
    }
    if (heartRate > 100) {
      return 'Elevated heart rate';
    }
    return 'Within normal range';
  }

  String _temperatureSubtitle(double? temp) {
    if (temp == null) {
      return 'Awaiting live data';
    }
    if (temp < 36) {
      return 'Below normal';
    }
    if (temp > 37.5) {
      return 'Potential fever';
    }
    return 'Temperature stable';
  }
}

class _InsightPill extends StatelessWidget {
  const _InsightPill({
    required this.label,
    required this.color,
  });

  final String label;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: color.withAlpha(30),
        borderRadius: BorderRadius.circular(18),
      ),
      child: Text(
        label,
        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
              color: color,
              fontWeight: FontWeight.w700,
            ),
      ),
    );
  }
}
