import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:vitalpulse/models/monitoring_session.dart';
import 'package:vitalpulse/screens/history_screen.dart';
import 'package:vitalpulse/state/app_state.dart';
import 'package:vitalpulse/theme/app_theme.dart';
import 'package:vitalpulse/widgets/glass_card.dart';

class ReportScreen extends StatelessWidget {
  const ReportScreen({super.key});

  static const routeName = '/report';

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    final session = state.latestReport;
    final patient = state.activePatient;
    final usedSimulation =
        session?.readings.any((reading) => reading.isSimulated) ?? false;

    if (session == null || patient == null) {
      return const Scaffold(
        body: Center(child: Text('No report available yet.')),
      );
    }

    return Scaffold(
      appBar: AppBar(title: const Text('Health Report')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            GlassCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    patient.name,
                    style: Theme.of(context).textTheme.headlineMedium,
                  ),
                  const SizedBox(height: 6),
                  Text(
                    '${patient.patientCode} • ${state.formatSessionTimestamp(session.endedAt)}',
                    style: Theme.of(context).textTheme.bodyMedium,
                  ),
                  const SizedBox(height: 8),
                  Text(
                    usedSimulation
                        ? 'Data source: Simulation mode'
                        : 'Data source: BLE device',
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                          color:
                              usedSimulation ? AppTheme.accent : AppTheme.primary,
                          fontWeight: FontWeight.w700,
                        ),
                  ),
                  const SizedBox(height: 18),
                  _ReportBadge(condition: session.condition),
                  const SizedBox(height: 16),
                  Text(
                    session.reportSummary,
                    style: Theme.of(context).textTheme.bodyLarge,
                  ),
                ],
              ),
            ),
            const SizedBox(height: 18),
            _MetricSummary(
              title: 'Average Heart Rate',
              value: '${session.averageHeartRate.toStringAsFixed(1)} BPM',
            ),
            const SizedBox(height: 12),
            _MetricSummary(
              title: 'Average Temperature',
              value: '${session.averageTemperature.toStringAsFixed(1)} °C',
            ),
            const SizedBox(height: 12),
            _MetricSummary(
              title: 'Heart Rate Range',
              value: '${session.minHeartRate} - ${session.maxHeartRate} BPM',
            ),
            const SizedBox(height: 12),
            _MetricSummary(
              title: 'Temperature Range',
              value:
                  '${session.minTemperature.toStringAsFixed(1)} - ${session.maxTemperature.toStringAsFixed(1)} °C',
            ),
            const SizedBox(height: 12),
            _MetricSummary(
              title: 'Captured Readings',
              value: '${session.readings.length}',
            ),
            const SizedBox(height: 18),
            FilledButton(
              onPressed: () => state.exportSessionReport(session),
              style: FilledButton.styleFrom(
                backgroundColor: AppTheme.primary,
                minimumSize: const Size.fromHeight(54),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(20),
                ),
              ),
              child: const Text('Export PDF'),
            ),
            const SizedBox(height: 12),
            OutlinedButton(
              onPressed: () => Navigator.pushNamed(context, HistoryScreen.routeName),
              style: OutlinedButton.styleFrom(
                minimumSize: const Size.fromHeight(54),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(20),
                ),
              ),
              child: const Text('Open Patient History'),
            ),
          ],
        ),
      ),
    );
  }
}

class _MetricSummary extends StatelessWidget {
  const _MetricSummary({
    required this.title,
    required this.value,
  });

  final String title;
  final String value;

  @override
  Widget build(BuildContext context) {
    return GlassCard(
      child: Row(
        children: [
          Expanded(child: Text(title, style: Theme.of(context).textTheme.bodyLarge)),
          Text(
            value,
            style: Theme.of(context).textTheme.titleLarge?.copyWith(
                  color: AppTheme.ink,
                ),
          ),
        ],
      ),
    );
  }
}

class _ReportBadge extends StatelessWidget {
  const _ReportBadge({required this.condition});

  final SessionCondition condition;

  @override
  Widget build(BuildContext context) {
    final color = switch (condition) {
      SessionCondition.normal => AppTheme.success,
      SessionCondition.warning => AppTheme.warning,
      SessionCondition.critical => AppTheme.danger,
    };

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(
        color: color.withAlpha(36),
        borderRadius: BorderRadius.circular(18),
      ),
      child: Text(
        condition.name.toUpperCase(),
        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
              color: color,
              fontWeight: FontWeight.w800,
            ),
      ),
    );
  }
}
