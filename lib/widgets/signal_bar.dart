import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../theme/app_theme.dart';

class SignalBarWidget extends StatelessWidget {
  final int? rssi;
  final double? distanceMeters;
  final String? ssid;
  final String quality;
  final int signalLevel;

  const SignalBarWidget({
    super.key,
    this.rssi,
    this.distanceMeters,
    this.ssid,
    required this.quality,
    required this.signalLevel,
  });

  Color get _signalColor {
    if (rssi == null) return Colors.grey;
    if (rssi! >= -50) return AppTheme.accentGreen;
    if (rssi! >= -60) return AppTheme.primaryCyan;
    if (rssi! >= -70) return AppTheme.accentYellow;
    return AppTheme.accentRed;
  }

  @override
  Widget build(BuildContext context) {
    final isDark = AppTheme.isDark(context);
    
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(20),
        color: isDark ? const Color(0xFF131929) : Colors.white,
        border: Border.all(color: _signalColor.withOpacity(0.25)),
        boxShadow: [
          BoxShadow(
            color: isDark ? _signalColor.withOpacity(0.05) : Colors.black.withOpacity(0.05),
            blurRadius: 20,
            spreadRadius: 2,
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.router_rounded, color: _signalColor, size: 18),
              const SizedBox(width: 8),
              Text(
                ssid != null ? 'Conectado a: $ssid' : 'Señal WiFi',
                style: GoogleFonts.outfit(
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                  color: AppTheme.text(context),
                ),
              ),
              const Spacer(),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: _signalColor.withOpacity(0.12),
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: _signalColor.withOpacity(0.3)),
                ),
                child: Text(
                  quality,
                  style: GoogleFonts.outfit(
                    fontSize: 11,
                    color: _signalColor,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 18),
          Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              _buildBars(),
              const SizedBox(width: 24),
              Expanded(
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceAround,
                  children: [
                    _buildStat(
                      label: 'RSSI',
                      value: rssi != null ? '$rssi dBm' : '—',
                      icon: Icons.signal_wifi_4_bar_rounded,
                    ),
                    Container(
                        height: 36, width: 1,
                        color: AppTheme.muted(context).withOpacity(0.1)),
                    _buildStat(
                      label: 'Distancia',
                      value: distanceMeters != null
                          ? '~${distanceMeters!.toStringAsFixed(1)} m'
                          : '—',
                      icon: Icons.straighten_rounded,
                    ),
                  ],
                ),
              ),
            ],
          ),
          if (distanceMeters != null && distanceMeters! > 12)
            _buildWarning(),
        ],
      ),
    );
  }

  Widget _buildBars() {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.end,
      children: List.generate(5, (i) {
        final active = i <= signalLevel - 1;
        final height = 10.0 + i * 8.0;
        return AnimatedContainer(
          duration: Duration(milliseconds: 300 + i * 60),
          curve: Curves.easeOutCubic,
          width: 11,
          height: height,
          margin: const EdgeInsets.only(right: 5),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(4),
            color: active ? _signalColor : Colors.grey.withOpacity(0.2),
            boxShadow: active
                ? [
                    BoxShadow(
                      color: _signalColor.withOpacity(0.55),
                      blurRadius: 8,
                      spreadRadius: 1,
                    ),
                  ]
                : [],
          ),
        );
      }),
    );
  }

  Widget _buildStat({
    required String label,
    required String value,
    required IconData icon,
  }) {
    return Builder(
      builder: (context) => Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, color: AppTheme.muted(context), size: 16),
          const SizedBox(height: 5),
          Text(
            value,
            style: GoogleFonts.outfit(
              fontSize: 15,
              fontWeight: FontWeight.w800,
              color: AppTheme.text(context),
            ),
          ),
          Text(
            label,
            style: GoogleFonts.outfit(
              fontSize: 10,
              color: AppTheme.muted(context),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildWarning() {
    return Padding(
      padding: const EdgeInsets.only(top: 14),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(12),
          color: AppTheme.accentRed.withOpacity(0.08),
          border: Border.all(color: AppTheme.accentRed.withOpacity(0.3)),
        ),
        child: Row(
          children: [
            const Icon(Icons.warning_amber_rounded,
                color: AppTheme.accentRed, size: 16),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                'Estás lejos del router. Acércate para mejorar la señal.',
                style: GoogleFonts.outfit(
                  fontSize: 12,
                  color: AppTheme.accentRed,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
