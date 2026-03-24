import 'package:flutter/material.dart';
import 'package:vitalpulse/services/bluetooth_service.dart';
import 'package:vitalpulse/theme/app_theme.dart';

class StatusChip extends StatelessWidget {
  const StatusChip({
    super.key,
    required this.state,
    this.isReceivingData = false,
  });

  final DeviceConnectionState state;
  final bool isReceivingData;

  @override
  Widget build(BuildContext context) {
    final color = switch (state) {
      DeviceConnectionState.connected => AppTheme.success,
      DeviceConnectionState.connecting => AppTheme.warning,
      DeviceConnectionState.disconnected => AppTheme.danger,
    };

    final label = switch (state) {
      DeviceConnectionState.connected => 'Connected',
      DeviceConnectionState.connecting => 'Connecting',
      DeviceConnectionState.disconnected => 'Disconnected',
    };

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(
        color: color.withAlpha(36),
        borderRadius: BorderRadius.circular(18),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 10,
            height: 10,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: isReceivingData ? color : color.withAlpha(140),
            ),
          ),
          const SizedBox(width: 10),
          Text(
            label,
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  fontWeight: FontWeight.w700,
                  color: color,
                ),
          ),
        ],
      ),
    );
  }
}
