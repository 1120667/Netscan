import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import '../providers/diagnostics_provider.dart';
import '../theme/app_theme.dart';
import '../widgets/speedometer_gauge.dart';
import '../widgets/metric_card.dart';
import '../widgets/signal_bar.dart';
import '../widgets/diagnostic_banner.dart';
import '../widgets/start_button.dart';
import '../widgets/phase_stepper.dart';
import '../services/speed_test_suite.dart';
import '../services/diagnostic_engine.dart';
import '../services/history_service.dart';
import 'history_screen.dart';
import 'settings_screen.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final isDark = AppTheme.isDark(context);
    
    return Scaffold(
      backgroundColor: AppTheme.bg(context),
      body: Consumer<DiagnosticsProvider>(
        builder: (context, provider, _) {
          return Stack(
            children: [
              Positioned(
                top: -100,
                left: MediaQuery.of(context).size.width / 2 - 200,
                child: Container(
                  width: 400,
                  height: 400,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: RadialGradient(
                      colors: [
                        AppTheme.primaryCyan.withValues(alpha: isDark ? 0.07 : 0.15),
                        Colors.transparent,
                      ],
                    ),
                  ),
                ),
              ),
              SafeArea(
                child: CustomScrollView(
                  physics: const BouncingScrollPhysics(),
                  slivers: [
                    SliverToBoxAdapter(child: _buildHeader(context, provider)),
                    SliverToBoxAdapter(child: _buildSpeedometer(provider)),
                    if (provider.isRunning)
                      SliverToBoxAdapter(child: _buildPhaseStepper(provider)),
                    SliverToBoxAdapter(child: _buildMetricsGrid(provider)),
                    SliverToBoxAdapter(child: _buildSignalSection(provider)),
                    if (provider.isDone)
                      SliverToBoxAdapter(child: _buildDiagnostics(provider)),
                    SliverToBoxAdapter(child: _buildStartButton(context, provider)),
                    const SliverToBoxAdapter(child: SizedBox(height: 32)),
                  ],
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _buildHeader(BuildContext context, DiagnosticsProvider provider) {
    final isDark = AppTheme.isDark(context);
    
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 0),
      child: Row(
        children: [
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(14),
              gradient: const LinearGradient(
                colors: [AppTheme.primaryCyan, AppTheme.primaryPurple],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              boxShadow: [
                BoxShadow(
                  color: AppTheme.primaryCyan.withValues(alpha: isDark ? 0.4 : 0.2),
                  blurRadius: 12,
                  spreadRadius: 1,
                ),
              ],
            ),
            child: const Icon(
              Icons.network_check_rounded,
              color: Colors.white,
              size: 24,
            ),
          ),
          const SizedBox(width: 12),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'NetScan',
                style: GoogleFonts.outfit(
                  fontSize: 22,
                  fontWeight: FontWeight.w800,
                  color: AppTheme.text(context),
                  letterSpacing: 0.3,
                ),
              ),
              Text(
                '📶  ${provider.ssid ?? 'Mi Red WiFi'}',
                style: GoogleFonts.outfit(
                  fontSize: 12,
                  color: AppTheme.muted(context),
                ),
              ),
            ],
          ),
          const Spacer(),
          _buildStatusPill(context, provider),
        ],
      ),
    );
  }

  Widget _buildStatusPill(BuildContext context, DiagnosticsProvider provider) {
    final isOnline = provider.hasInternet;
    final statusColor = isOnline ? AppTheme.accentGreen : Colors.red;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
      decoration: BoxDecoration(
        color: statusColor.withOpacity(0.12),
        borderRadius: BorderRadius.circular(24),
        border: Border.all(
          color: statusColor.withOpacity(0.35),
        ),
      ),
      child: Row(
        children: [
          Container(
            width: 7,
            height: 7,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: statusColor,
            ),
          ),
          const SizedBox(width: 7),
          Text(
            isOnline ? 'Online' : 'Offline',
            style: GoogleFonts.outfit(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: statusColor,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSpeedometer(DiagnosticsProvider provider) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 10, 20, 0),
      child: SpeedometerGauge(
        value: provider.liveSpeedMbps,
        phase: provider.currentPhase,
        isDone: provider.isDone,
      ),
    );
  }

  Widget _buildPhaseStepper(DiagnosticsProvider provider) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 0),
      child: PhaseStepperWidget(phase: provider.currentPhase),
    );
  }

  Widget _buildMetricsGrid(DiagnosticsProvider provider) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 20, 20, 0),
      child: Row(
        children: [
          Expanded(
            child: MetricCard(
              icon: Icons.arrow_downward_rounded,
              label: 'Descarga',
              value: provider.downloadMbps?.toStringAsFixed(1) ?? '—',
              unit: 'Mbps',
              color: const Color(0xFF00D4FF),
              isActive: provider.currentPhase == SpeedTestPhase.download &&
                  provider.isRunning,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: MetricCard(
              icon: Icons.arrow_upward_rounded,
              label: 'Subida',
              value: provider.uploadMbps?.toStringAsFixed(1) ?? '—',
              unit: 'Mbps',
              color: const Color(0xFF7B2FFF),
              isActive: provider.currentPhase == SpeedTestPhase.upload &&
                  provider.isRunning,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: MetricCard(
              icon: Icons.timer_outlined,
              label: 'Ping',
              value: provider.pingMs?.toString() ?? '—',
              unit: 'ms',
              color: const Color(0xFF00FF87),
              isActive: provider.currentPhase == SpeedTestPhase.ping &&
                  provider.isRunning,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSignalSection(DiagnosticsProvider provider) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 0),
      child: SignalBarWidget(
        rssi: provider.rssi,
        distanceMeters: provider.distanceMeters,
        signalLevel: provider.signalLevel,
        quality: DiagnosticEngine.rssiToQuality(provider.rssi ?? -100),
        ssid: provider.ssid ?? 'Mi Red WiFi',
      ),
    );
  }

  Widget _buildDiagnostics(DiagnosticsProvider provider) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 0),
      child: DiagnosticBannerWidget(diagnostics: provider.diagnostics),
    );
  }

  Widget _buildStartButton(BuildContext context, DiagnosticsProvider provider) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 24, 20, 0),
      child: StartButton(
        isRunning: provider.isRunning,
        isDone: provider.isDone,
        onStart: () => provider.startTest(),
        onReset: () => provider.resetTest(),
      ),
    );
  }
}
