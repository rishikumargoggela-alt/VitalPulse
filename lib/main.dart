import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'package:vitalpulse/screens/device_connection_screen.dart';
import 'package:vitalpulse/screens/history_screen.dart';
import 'package:vitalpulse/screens/patient_screen.dart';
import 'package:vitalpulse/screens/report_screen.dart';
import 'package:vitalpulse/screens/welcome_screen.dart';
import 'package:vitalpulse/state/app_state.dart';
import 'package:vitalpulse/theme/app_theme.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final appState = AppState();
  await appState.initialize();

  runApp(
    ChangeNotifierProvider<AppState>.value(
      value: appState,
      child: const VitalPulseApp(),
    ),
  );
}

class VitalPulseApp extends StatelessWidget {
  const VitalPulseApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'VitalPulse',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightTheme,
      routes: {
        WelcomeScreen.routeName: (_) => const WelcomeScreen(),
        DeviceConnectionScreen.routeName: (_) => const DeviceConnectionScreen(),
        PatientScreen.routeName: (_) => const PatientScreen(),
        ReportScreen.routeName: (_) => const ReportScreen(),
        HistoryScreen.routeName: (_) => const HistoryScreen(),
      },
      initialRoute: WelcomeScreen.routeName,
    );
  }
}
