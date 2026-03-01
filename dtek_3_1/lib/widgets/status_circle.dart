import 'package:flutter/material.dart';
import '../theme/app_theme.dart';

class StatusCircle extends StatefulWidget {
  final bool hasPower;
  final bool isPossible;
  final String statusText;

  const StatusCircle({
    super.key,
    required this.hasPower,
    this.isPossible = false,
    required this.statusText,
  });

  @override
  State<StatusCircle> createState() => _StatusCircleState();
}

class _StatusCircleState extends State<StatusCircle> with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _pulseAnimation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 2),
    )..repeat(reverse: true);

    _pulseAnimation = Tween<double>(begin: 1.0, end: 1.1).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeInOut),
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    Color statusColor = widget.hasPower ? AppTheme.statusGreen : AppTheme.statusRed;
    if (widget.isPossible) {
      statusColor = AppTheme.orangeAccent;
    }

    IconData iconData = widget.hasPower ? Icons.power_rounded : Icons.power_off_rounded;
    if (widget.isPossible) {
      iconData = Icons.warning_rounded;
    }

    return Column(
      children: [
        ScaleTransition(
          scale: _pulseAnimation,
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 500),
            width: 200,
            height: 200,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: statusColor.withOpacity(0.1),
              border: Border.all(
                color: statusColor,
                width: 8,
              ),
              boxShadow: [
                BoxShadow(
                  color: statusColor.withOpacity(0.4),
                  blurRadius: 30 * _pulseAnimation.value,
                  spreadRadius: 10 * _pulseAnimation.value,
                ),
              ],
            ),
            child: Center(
              child: Icon(
                iconData,
                size: 80,
                color: statusColor,
              ),
            ),
          ),
        ),
        const SizedBox(height: 30),
        AnimatedDefaultTextStyle(
          duration: const Duration(milliseconds: 500),
          style: Theme.of(context).textTheme.headlineMedium!.copyWith(
                color: statusColor,
                fontWeight: FontWeight.bold,
                letterSpacing: 1.2,
                shadows: [
                  Shadow(
                    color: statusColor.withOpacity(0.5),
                    blurRadius: 10,
                  ),
                ],
              ),
          child: Text(widget.statusText),
        ),
      ],
    );
  }
}
