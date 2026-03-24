import 'package:flutter/material.dart';
import 'package:vitalpulse/theme/app_theme.dart';
import 'package:vitalpulse/widgets/glass_card.dart';

class LiveMetricCard extends StatefulWidget {
  const LiveMetricCard({
    super.key,
    required this.label,
    required this.value,
    required this.unit,
    required this.icon,
    required this.color,
    this.subtitle,
    this.animate = false,
  });

  final String label;
  final String value;
  final String unit;
  final IconData icon;
  final Color color;
  final String? subtitle;
  final bool animate;

  @override
  State<LiveMetricCard> createState() => _LiveMetricCardState();
}

class _LiveMetricCardState extends State<LiveMetricCard>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 900),
  )..repeat(reverse: true);

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return GlassCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              AnimatedBuilder(
                animation: _controller,
                builder: (context, child) {
                  final scale =
                      widget.animate ? 0.95 + (_controller.value * 0.1) : 1.0;
                  return Transform.scale(scale: scale, child: child);
                },
                child: Container(
                  width: 52,
                  height: 52,
                  decoration: BoxDecoration(
                    color: widget.color.withAlpha(46),
                    shape: BoxShape.circle,
                  ),
                  child: Icon(widget.icon, color: widget.color, size: 28),
                ),
              ),
              const Spacer(),
              Text(
                widget.label,
                style: Theme.of(context).textTheme.titleLarge,
              ),
            ],
          ),
          const SizedBox(height: 18),
          RichText(
            text: TextSpan(
              style: Theme.of(context).textTheme.displayLarge?.copyWith(
                    fontSize: 42,
                    fontWeight: FontWeight.w800,
                  ),
              children: [
                TextSpan(
                  text: widget.value,
                  style: TextStyle(color: widget.color),
                ),
                TextSpan(
                  text: ' ${widget.unit}',
                  style: Theme.of(context).textTheme.titleLarge?.copyWith(
                        color: AppTheme.ink.withAlpha(170),
                      ),
                ),
              ],
            ),
          ),
          if (widget.subtitle != null) ...[
            const SizedBox(height: 8),
            Text(widget.subtitle!, style: Theme.of(context).textTheme.bodyMedium),
          ],
        ],
      ),
    );
  }
}
