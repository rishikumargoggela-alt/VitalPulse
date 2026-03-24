import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:vitalpulse/models/monitoring_session.dart';
import 'package:vitalpulse/state/app_state.dart';
import 'package:vitalpulse/theme/app_theme.dart';
import 'package:vitalpulse/widgets/glass_card.dart';
import 'package:vitalpulse/widgets/reading_chart.dart';

class HistoryScreen extends StatefulWidget {
  const HistoryScreen({super.key});

  static const routeName = '/history';

  @override
  State<HistoryScreen> createState() => _HistoryScreenState();
}

class _HistoryScreenState extends State<HistoryScreen> {
  int? _selectedPatientId;

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    final sessions = state.sessionsForPatient(_selectedPatientId);

    return Scaffold(
      appBar: AppBar(title: const Text('Patient History')),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            DropdownButtonFormField<int?>(
              value: _selectedPatientId,
              decoration: const InputDecoration(labelText: 'Filter by patient'),
              items: [
                const DropdownMenuItem<int?>(
                  value: null,
                  child: Text('All patients'),
                ),
                ...state.patients.map(
                  (patient) => DropdownMenuItem<int?>(
                    value: patient.id,
                    child: Text(patient.name),
                  ),
                ),
              ],
              onChanged: (value) => setState(() => _selectedPatientId = value),
            ),
            const SizedBox(height: 16),
            Expanded(
              child: sessions.isEmpty
                  ? GlassCard(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            Icons.history_toggle_off_rounded,
                            size: 46,
                            color: AppTheme.primary,
                          ),
                          const SizedBox(height: 12),
                          Text(
                            'No saved sessions found',
                            style: Theme.of(context).textTheme.titleLarge,
                          ),
                          const SizedBox(height: 6),
                          Text(
                            'Generate a report after a monitoring run to see patient history here.',
                            textAlign: TextAlign.center,
                            style: Theme.of(context).textTheme.bodyMedium,
                          ),
                        ],
                      ),
                    )
                  : ListView.separated(
                      itemCount: sessions.length,
                      separatorBuilder: (_, __) => const SizedBox(height: 14),
                      itemBuilder: (context, index) {
                        final session = sessions[index];
                        final patient = state.patients.firstWhere(
                          (item) => item.id == session.patientId,
                        );
                        return GlassCard(
                          child: ExpansionTile(
                            tilePadding: EdgeInsets.zero,
                            childrenPadding: const EdgeInsets.only(top: 12),
                            shape: const Border(),
                            title: Text(patient.name),
                            subtitle:
                                Text(state.formatSessionTimestamp(session.endedAt)),
                            trailing: _ConditionPill(condition: session.condition),
                            children: [
                              Row(
                                children: [
                                  Expanded(
                                    child: Text(
                                      'Avg HR ${session.averageHeartRate.toStringAsFixed(1)} BPM',
                                    ),
                                  ),
                                  Expanded(
                                    child: Text(
                                      'Avg Temp ${session.averageTemperature.toStringAsFixed(1)} °C',
                                      textAlign: TextAlign.end,
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 10),
                              Align(
                                alignment: Alignment.centerLeft,
                                child: Text(session.reportSummary),
                              ),
                              const SizedBox(height: 14),
                              ReadingChart(
                                title: 'Heart Rate',
                                readings: session.readings,
                                extractor: (reading) =>
                                    reading.heartRate.toDouble(),
                                color: AppTheme.accent,
                                unit: 'BPM',
                              ),
                              const SizedBox(height: 14),
                              ReadingChart(
                                title: 'Temperature',
                                readings: session.readings,
                                extractor: (reading) => reading.temperature,
                                color: AppTheme.primary,
                                unit: '°C',
                              ),
                            ],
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

class _ConditionPill extends StatelessWidget {
  const _ConditionPill({required this.condition});

  final SessionCondition condition;

  @override
  Widget build(BuildContext context) {
    final color = switch (condition) {
      SessionCondition.normal => AppTheme.success,
      SessionCondition.warning => AppTheme.warning,
      SessionCondition.critical => AppTheme.danger,
    };

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: color.withAlpha(32),
        borderRadius: BorderRadius.circular(18),
      ),
      child: Text(
        condition.name,
        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
              color: color,
              fontWeight: FontWeight.w700,
            ),
      ),
    );
  }
}
