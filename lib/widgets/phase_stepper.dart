import 'package:flutter/material.dart';
import '../services/speed_test_suite.dart';
import '../theme/app_theme.dart';

class PhaseStepperWidget extends StatelessWidget {
  final SpeedTestPhase phase;

  const PhaseStepperWidget({super.key, required this.phase});

  @override
  Widget build(BuildContext context) {
    final isDark = AppTheme.isDark(context);
    
    final phases = [
      _PhaseItem(SpeedTestPhase.ping, 'Ping', Icons.timer_outlined),
      _PhaseItem(SpeedTestPhase.download, 'Descarga', Icons.arrow_downward_rounded),
      _PhaseItem(SpeedTestPhase.upload, 'Subida', Icons.arrow_upward_rounded),
    ];

    return Container(
      padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 16),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(16),
        color: isDark ? const Color(0xFF131929) : Colors.white,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(isDark ? 0.05 : 0.08),
            blurRadius: 10,
          ),
        ],
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        children: phases.asMap().entries.map((entry) {
          final i = entry.key;
          final item = entry.value;
          final isActive = item.phase == phase;
          final isDone = _phaseIndex(phase) > i;

          return Expanded(
            child: Row(
              children: [
                Expanded(child: _buildStep(context, item, isActive, isDone, isDark)),
                if (i < phases.length - 1)
                  Container(
                    height: 1,
                    width: 20,
                    color: isDone
                        ? AppTheme.primaryCyan.withOpacity(0.5)
                        : AppTheme.muted(context).withOpacity(0.1),
                  ),
              ],
            ),
          );
        }).toList(),
      ),
    );
  }

  Widget _buildStep(BuildContext context, _PhaseItem item, bool isActive, bool isDone, bool isDark) {
    final color = isDone
        ? AppTheme.accentGreen
        : isActive
            ? AppTheme.primaryCyan
            : AppTheme.muted(context);

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        AnimatedContainer(
          duration: const Duration(milliseconds: 300),
          width: 32,
          height: 32,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: color.withOpacity(0.15),
            border: Border.all(color: color, width: isActive ? 2 : 1),
          ),
          child: Icon(
            isDone ? Icons.check_rounded : item.icon,
            size: 15,
            color: color,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          item.label,
          style: TextStyle(
            fontSize: 10,
            color: color,
            fontWeight: isActive ? FontWeight.w700 : FontWeight.w400,
          ),
        ),
      ],
    );
  }

  int _phaseIndex(SpeedTestPhase p) {
    switch (p) {
      case SpeedTestPhase.ping:
        return 0;
      case SpeedTestPhase.download:
        return 1;
      case SpeedTestPhase.upload:
        return 2;
      case SpeedTestPhase.done:
        return 3;
      default:
        return -1;
    }
  }
}

class _PhaseItem {
  final SpeedTestPhase phase;
  final String label;
  final IconData icon;
  const _PhaseItem(this.phase, this.label, this.icon);
}
