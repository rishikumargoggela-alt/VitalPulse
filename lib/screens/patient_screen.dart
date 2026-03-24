import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:vitalpulse/screens/dashboard_screen.dart';
import 'package:vitalpulse/state/app_state.dart';
import 'package:vitalpulse/theme/app_theme.dart';
import 'package:vitalpulse/widgets/glass_card.dart';

class PatientScreen extends StatefulWidget {
  const PatientScreen({super.key});

  static const routeName = '/patients';

  @override
  State<PatientScreen> createState() => _PatientScreenState();
}

class _PatientScreenState extends State<PatientScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _ageController = TextEditingController();
  final _genderController = TextEditingController();
  final _idController = TextEditingController();

  @override
  void dispose() {
    _nameController.dispose();
    _ageController.dispose();
    _genderController.dispose();
    _idController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();

    return Scaffold(
      appBar: AppBar(title: const Text('Patient Profiles')),
      floatingActionButton: FloatingActionButton.extended(
        backgroundColor: AppTheme.primary,
        foregroundColor: Colors.white,
        onPressed: () => _openAddPatientSheet(context),
        label: const Text('Add Patient'),
        icon: const Icon(Icons.person_add_alt_1_rounded),
      ),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            GlassCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Active Patient',
                    style: Theme.of(context).textTheme.titleLarge,
                  ),
                  const SizedBox(height: 8),
                  Text(
                    state.activePatient == null
                        ? 'Choose or create a patient before monitoring.'
                        : '${state.activePatient!.name} • ${state.activePatient!.patientCode}',
                    style: Theme.of(context).textTheme.bodyLarge,
                  ),
                  const SizedBox(height: 18),
                  FilledButton(
                    onPressed: state.activePatient == null
                        ? null
                        : () {
                            Navigator.push(
                              context,
                              MaterialPageRoute<void>(
                                builder: (_) => const DashboardScreen(),
                              ),
                            );
                          },
                    style: FilledButton.styleFrom(
                      backgroundColor: AppTheme.accent,
                      foregroundColor: Colors.white,
                      minimumSize: const Size.fromHeight(52),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(22),
                      ),
                    ),
                    child: const Text('Open Live Dashboard'),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 18),
            Text('All Patients', style: Theme.of(context).textTheme.titleLarge),
            const SizedBox(height: 12),
            Expanded(
              child: state.patients.isEmpty
                  ? GlassCard(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            Icons.group_add_rounded,
                            size: 42,
                            color: AppTheme.accent,
                          ),
                          const SizedBox(height: 12),
                          Text(
                            'No patient profiles yet',
                            style: Theme.of(context).textTheme.titleLarge,
                          ),
                          const SizedBox(height: 6),
                          Text(
                            'Add a patient to start saving monitoring sessions under the correct profile.',
                            textAlign: TextAlign.center,
                            style: Theme.of(context).textTheme.bodyMedium,
                          ),
                        ],
                      ),
                    )
                  : ListView.separated(
                      itemCount: state.patients.length,
                      separatorBuilder: (_, __) => const SizedBox(height: 12),
                      itemBuilder: (context, index) {
                        final patient = state.patients[index];
                        final active = patient.id == state.activePatient?.id;
                        return GlassCard(
                          child: ListTile(
                            contentPadding: EdgeInsets.zero,
                            onTap: () => state.selectPatient(patient),
                            leading: CircleAvatar(
                              backgroundColor: active
                                  ? AppTheme.primary.withAlpha(46)
                                  : AppTheme.accent.withAlpha(38),
                              child: Icon(
                                active
                                    ? Icons.check_rounded
                                    : Icons.person_outline_rounded,
                                color:
                                    active ? AppTheme.primary : AppTheme.accent,
                              ),
                            ),
                            title: Text(patient.name),
                            subtitle: Text(
                              '${patient.patientCode} • ${patient.age} yrs • ${patient.gender}',
                            ),
                            trailing: active
                                ? const Icon(
                                    Icons.radio_button_checked_rounded,
                                    color: AppTheme.primary,
                                  )
                                : const Icon(Icons.radio_button_off_rounded),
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

  Future<void> _openAddPatientSheet(BuildContext context) async {
    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) {
        return Padding(
          padding: EdgeInsets.only(
            left: 16,
            right: 16,
            bottom: MediaQuery.of(context).viewInsets.bottom + 16,
            top: 16,
          ),
          child: GlassCard(
            child: Form(
              key: _formKey,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    'Add Patient Profile',
                    style: Theme.of(context).textTheme.titleLarge,
                  ),
                  const SizedBox(height: 16),
                  TextFormField(
                    controller: _nameController,
                    decoration: const InputDecoration(labelText: 'Name'),
                    validator: (value) =>
                        value == null || value.isEmpty ? 'Enter name' : null,
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: _ageController,
                    decoration: const InputDecoration(labelText: 'Age'),
                    keyboardType: TextInputType.number,
                    validator: (value) {
                      if (value == null || value.isEmpty) {
                        return 'Enter age';
                      }
                      final age = int.tryParse(value);
                      if (age == null || age <= 0) {
                        return 'Enter a valid age';
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: _genderController,
                    decoration: const InputDecoration(labelText: 'Gender'),
                    validator: (value) =>
                        value == null || value.isEmpty ? 'Enter gender' : null,
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: _idController,
                    decoration: const InputDecoration(labelText: 'Patient ID'),
                    validator: (value) =>
                        value == null || value.isEmpty ? 'Enter ID' : null,
                  ),
                  const SizedBox(height: 18),
                  FilledButton(
                    onPressed: () async {
                      if (!_formKey.currentState!.validate()) {
                        return;
                      }
                      await context.read<AppState>().addPatient(
                            patientCode: _idController.text.trim(),
                            name: _nameController.text.trim(),
                            age: int.parse(_ageController.text.trim()),
                            gender: _genderController.text.trim(),
                          );
                      _nameController.clear();
                      _ageController.clear();
                      _genderController.clear();
                      _idController.clear();
                      if (context.mounted) {
                        Navigator.pop(context);
                      }
                    },
                    style: FilledButton.styleFrom(
                      backgroundColor: AppTheme.primary,
                      minimumSize: const Size.fromHeight(54),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(20),
                      ),
                    ),
                    child: const Text('Save Patient'),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}
