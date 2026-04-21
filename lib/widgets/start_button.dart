import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../theme/app_theme.dart';

class StartButton extends StatelessWidget {
  final bool isRunning;
  final bool isDone;
  final VoidCallback onStart;
  final VoidCallback onReset;

  const StartButton({
    super.key,
    required this.isRunning,
    required this.isDone,
    required this.onStart,
    required this.onReset,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = AppTheme.isDark(context);
    
    return GestureDetector(
      onTap: isRunning ? null : (isDone ? onReset : onStart),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 350),
        curve: Curves.easeOutCubic,
        height: 64,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(32),
          gradient: isRunning
              ? null
              : const LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [AppTheme.primaryCyan, AppTheme.primaryPurple],
                ),
          color: isRunning ? (isDark ? const Color(0xFF1E2540) : Colors.grey[200]) : null,
          boxShadow: isRunning || !isDark
              ? []
              : [
                  BoxShadow(
                    color: AppTheme.primaryCyan.withOpacity(0.4),
                    blurRadius: 28,
                    spreadRadius: 2,
                    offset: const Offset(0, 8),
                  ),
                ],
        ),
        child: Center(
          child: isRunning
              ? Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    SizedBox(
                      width: 20,
                      height: 20,
                      child: CircularProgressIndicator(
                        strokeWidth: 2.5,
                        valueColor: AlwaysStoppedAnimation<Color>(
                          AppTheme.primaryCyan.withOpacity(0.7),
                        ),
                      ),
                    ),
                    const SizedBox(width: 14),
                    Text(
                      'Ejecutando test...',
                      style: GoogleFonts.outfit(
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                        color: Colors.white.withOpacity(0.5),
                      ),
                    ),
                  ],
                )
              : Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      isDone
                          ? Icons.refresh_rounded
                          : Icons.play_arrow_rounded,
                      color: Colors.white,
                      size: 24,
                    ),
                    const SizedBox(width: 10),
                    Text(
                      isDone ? 'Repetir Test' : 'Iniciar Test',
                      style: GoogleFonts.outfit(
                        fontSize: 18,
                        fontWeight: FontWeight.w800,
                        color: Colors.white,
                        letterSpacing: 0.3,
                      ),
                    ),
                  ],
                ),
        ),
      ),
    );
  }
}
