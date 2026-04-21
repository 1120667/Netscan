import 'package:flutter/material.dart';
import 'package:syncfusion_flutter_gauges/gauges.dart';
import '../services/speed_test_suite.dart';
import '../theme/app_theme.dart';

class SpeedometerGauge extends StatelessWidget {
  final double value;
  final SpeedTestPhase phase;
  final bool isDone;

  const SpeedometerGauge({
    super.key,
    required this.value,
    required this.phase,
    required this.isDone,
  });

  String get _label {
    switch (phase) {
      case SpeedTestPhase.ping:
        return 'Midiendo ping...';
      case SpeedTestPhase.download:
        return 'Descargando';
      case SpeedTestPhase.upload:
        return 'Subiendo';
      case SpeedTestPhase.done:
        return 'Completado';
      default:
        return 'Presiona Iniciar';
    }
  }

  Color get _accentColor {
    if (phase == SpeedTestPhase.upload) return AppTheme.primaryPurple;
    if (phase == SpeedTestPhase.done) return AppTheme.accentGreen;
    return AppTheme.primaryCyan;
  }

  @override
  Widget build(BuildContext context) {
    final isDark = AppTheme.isDark(context);
    final clampedValue = value.clamp(0.0, 200.0);

    return Column(
      children: [
        SizedBox(
          height: 240,
          child: SfRadialGauge(
            enableLoadingAnimation: true,
            axes: [
              RadialAxis(
                minimum: 0,
                maximum: 200,
                startAngle: 145,
                endAngle: 35,
                showLabels: true,
                showTicks: true,
                axisLabelStyle: GaugeTextStyle(
                  color: AppTheme.muted(context),
                  fontSize: 10,
                ),
                axisLineStyle: AxisLineStyle(
                  thickness: 0.04,
                  thicknessUnit: GaugeSizeUnit.factor,
                  color: isDark ? const Color(0xFF1E2540) : Colors.grey[300],
                ),
                minorTickStyle: MinorTickStyle(
                  color: isDark ? const Color(0xFF2A3050) : Colors.grey[200],
                  thickness: 1,
                  length: 0.04,
                  lengthUnit: GaugeSizeUnit.factor,
                ),
                majorTickStyle: MajorTickStyle(
                  color: isDark ? const Color(0xFF3A4570) : Colors.grey[400],
                  thickness: 2,
                  length: 0.07,
                  lengthUnit: GaugeSizeUnit.factor,
                ),
                ranges: [
                  GaugeRange(
                    startValue: 0,
                    endValue: 10,
                    color: AppTheme.accentRed,
                    startWidth: 0.04,
                    endWidth: 0.04,
                    sizeUnit: GaugeSizeUnit.factor,
                  ),
                  GaugeRange(
                    startValue: 10,
                    endValue: 50,
                    color: AppTheme.accentYellow,
                    startWidth: 0.04,
                    endWidth: 0.04,
                    sizeUnit: GaugeSizeUnit.factor,
                  ),
                  GaugeRange(
                    startValue: 50,
                    endValue: 200,
                    color: AppTheme.accentGreen,
                    startWidth: 0.04,
                    endWidth: 0.04,
                    sizeUnit: GaugeSizeUnit.factor,
                  ),
                ],
                pointers: [
                  NeedlePointer(
                    value: clampedValue,
                    needleColor: _accentColor,
                    needleLength: 0.7,
                    needleStartWidth: 1,
                    needleEndWidth: 5,
                    knobStyle: KnobStyle(
                      color: _accentColor,
                      knobRadius: 0.06,
                    ),
                    enableAnimation: true,
                    animationType: AnimationType.ease,
                    animationDuration: 600,
                  ),
                  RangePointer(
                    value: clampedValue,
                    color: _accentColor.withOpacity(0.3),
                    width: 0.04,
                    sizeUnit: GaugeSizeUnit.factor,
                    enableAnimation: true,
                    animationDuration: 600,
                  ),
                ],
                annotations: [
                  GaugeAnnotation(
                    widget: _buildCenter(context),
                    angle: 90,
                    positionFactor: 0.1,
                  ),
                ],
              ),
            ],
          ),
        ),
        Text(
          _label,
          style: TextStyle(
            fontSize: 13,
            color: AppTheme.muted(context),
            letterSpacing: 1.0,
          ),
        ),
      ],
    );
  }

  Widget _buildCenter(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        ShaderMask(
          shaderCallback: (rect) => LinearGradient(
            colors: [_accentColor, _accentColor.withOpacity(0.6)],
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
          ).createShader(rect),
          child: Text(
            value > 0 ? value.toStringAsFixed(1) : '—',
            style: TextStyle(
              fontSize: 36,
              fontWeight: FontWeight.w900,
              color: AppTheme.text(context),
            ),
          ),
        ),
        Text(
          'Mbps',
          style: TextStyle(
            fontSize: 13,
            color: AppTheme.muted(context),
            fontWeight: FontWeight.w500,
          ),
        ),
      ],
    );
  }
}