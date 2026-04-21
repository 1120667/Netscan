import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../services/diagnostic_engine.dart' as diag;
import '../theme/app_theme.dart';

class DiagnosticBannerWidget extends StatelessWidget {
  final List<diag.DiagnosticResult> diagnostics;
  final String? errorMessage;

  const DiagnosticBannerWidget({
    super.key,
    this.diagnostics = const [],
    this.errorMessage,
  });

  @override
  Widget build(BuildContext context) {
    if (errorMessage != null) {
      return _buildErrorBanner(errorMessage!);
    }
    if (diagnostics.isEmpty) return const SizedBox.shrink();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(bottom: 12),
          child: Text(
            'DIAGNÓSTICO',
            style: GoogleFonts.outfit(
              fontSize: 11,
              fontWeight: FontWeight.w700,
              letterSpacing: 2.2,
              color: AppTheme.muted(context),
            ),
          ),
        ),
        ...diagnostics.map((d) => _buildCard(d)),
      ],
    );
  }

  Widget _buildCard(diag.DiagnosticResult result) {
    final color = _levelColor(result.level);
    
    return Builder(
      builder: (context) {
        final isDark = AppTheme.isDark(context);
        
        return Container(
          margin: const EdgeInsets.only(bottom: 10),
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),
            color: isDark ? color.withOpacity(0.07) : color.withOpacity(0.08),
            border: Border.all(color: color.withOpacity(0.28)),
            boxShadow: isDark ? [
              BoxShadow(
                color: color.withOpacity(0.08),
                blurRadius: 16,
              ),
            ] : [
              BoxShadow(
                color: Colors.black.withOpacity(0.05),
                blurRadius: 10,
              ),
            ],
          ),
          child: Row(
            children: [
              Text(result.emoji, style: const TextStyle(fontSize: 26)),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      result.title,
                      style: GoogleFonts.outfit(
                        fontSize: 14,
                        fontWeight: FontWeight.w700,
                        color: color,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      result.message,
                      style: GoogleFonts.outfit(
                        fontSize: 12,
                        color: AppTheme.muted(context),
                        height: 1.5,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildErrorBanner(String message) {
    return Builder(
      builder: (context) {
        return Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),
            color: AppTheme.accentRed.withOpacity(0.08),
            border: Border.all(color: AppTheme.accentRed.withOpacity(0.3)),
          ),
          child: Row(
            children: [
              const Icon(Icons.error_outline_rounded,
                  color: AppTheme.accentRed, size: 24),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  message,
                  style: GoogleFonts.outfit(
                    fontSize: 13,
                    color: AppTheme.muted(context),
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Color _levelColor(diag.DiagnosticLevel level) {
    switch (level) {
      case diag.DiagnosticLevel.excellent:
        return AppTheme.accentGreen;
      case diag.DiagnosticLevel.good:
        return AppTheme.primaryCyan;
      case diag.DiagnosticLevel.warning:
        return AppTheme.accentYellow;
      case diag.DiagnosticLevel.critical:
        return AppTheme.accentRed;
      case diag.DiagnosticLevel.none:
      default:
        return Colors.grey;
    }
  }
}
