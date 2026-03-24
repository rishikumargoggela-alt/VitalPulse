import 'package:flutter/material.dart';
import 'package:vitalpulse/screens/device_connection_screen.dart';
import 'package:vitalpulse/theme/app_theme.dart';
import 'package:vitalpulse/widgets/glass_card.dart';

class WelcomeScreen extends StatelessWidget {
  const WelcomeScreen({super.key});

  static const routeName = '/';

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [
              Color(0xFFFFFBF7),
              Color(0xFFF3EFE8),
              Color(0xFFF8F1EE),
            ],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        ),
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Spacer(),
                GlassCard(
                  padding: const EdgeInsets.all(28),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        width: 70,
                        height: 70,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          gradient: LinearGradient(
                            colors: [
                              AppTheme.primary.withAlpha(230),
                              AppTheme.accent.withAlpha(235),
                            ],
                          ),
                        ),
                        child: const Icon(
                          Icons.favorite_rounded,
                          size: 34,
                          color: Colors.white,
                        ),
                      ),
                      const SizedBox(height: 24),
                      Text(
                        'VitalPulse',
                        style: Theme.of(context).textTheme.displayLarge,
                      ),
                      const SizedBox(height: 14),
                      Text(
                        'A professional medical-style monitoring tool for real-time ESP32 telemetry, patient tracking, and health reports.',
                        style: Theme.of(context).textTheme.bodyLarge,
                      ),
                      const SizedBox(height: 28),
                      FilledButton(
                        onPressed: () {
                          Navigator.pushNamed(
                            context,
                            DeviceConnectionScreen.routeName,
                          );
                        },
                        style: FilledButton.styleFrom(
                          backgroundColor: AppTheme.primary,
                          foregroundColor: Colors.white,
                          minimumSize: const Size.fromHeight(58),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(22),
                          ),
                        ),
                        child: const Text('Start Monitoring'),
                      ),
                    ],
                  ),
                ),
                const Spacer(),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
