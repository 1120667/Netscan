import 'dart:math';

enum DiagnosticLevel { none, excellent, good, warning, critical }

class DiagnosticResult {
  final String title;
  final String message;
  final DiagnosticLevel level;
  final String emoji;

  const DiagnosticResult({
    required this.title,
    required this.message,
    required this.level,
    required this.emoji,
  });
}

/// Translates raw metrics into user-friendly diagnostic messages.
class DiagnosticEngine {
  // Thresholds
  static const double _minDownloadMbps = 5.0;
  static const double _minUploadMbps = 2.0;
  static const int _maxPingMs = 100;
  static const int _goodRssi = -60;
  static const int _badRssi = -75;

  /// Returns a list of diagnostics based on the provided metrics.
  /// [downloadMbps] Download speed in Mbps.
  /// [uploadMbps] Upload speed in Mbps.
  /// [pingMs] Latency in ms.
  /// [rssi] WiFi RSSI in dBm (null if cellular or unknown).
  static List<DiagnosticResult> evaluate({
    double? downloadMbps,
    double? uploadMbps,
    int? pingMs,
    int? rssi,
  }) {
    final results = <DiagnosticResult>[];

    if (downloadMbps == null && uploadMbps == null && pingMs == null) {
      return results;
    }

    // ── Speed evaluation ────────────────────────────────────────────────────
    final hasGoodSignal = rssi != null && rssi > _goodRssi;
    final hasBadSignal = rssi != null && rssi <= _badRssi;

    if (downloadMbps != null) {
      if (downloadMbps < _minDownloadMbps) {
        if (hasBadSignal) {
          results.add(const DiagnosticResult(
            title: 'Señal débil',
            message:
                'Velocidad baja por señal débil. Acércate al router para mejorar la conexión.',
            level: DiagnosticLevel.critical,
            emoji: '📶',
          ));
        } else if (hasGoodSignal) {
          results.add(const DiagnosticResult(
            title: 'Problema con el ISP',
            message:
                'Señal buena pero velocidad baja. El problema puede estar en tu proveedor de internet.',
            level: DiagnosticLevel.warning,
            emoji: '🌐',
          ));
        } else {
          results.add(const DiagnosticResult(
            title: 'Velocidad de descarga baja',
            message:
                'Tu velocidad de descarga es inferior a lo recomendado para streaming y videollamadas.',
            level: DiagnosticLevel.warning,
            emoji: '⬇️',
          ));
        }
      } else if (downloadMbps >= 50) {
        results.add(const DiagnosticResult(
          title: 'Descarga excelente',
          message: 'Tu velocidad de descarga es muy rápida. ¡Perfecta!',
          level: DiagnosticLevel.excellent,
          emoji: '🚀',
        ));
      }
    }

    if (uploadMbps != null && uploadMbps < _minUploadMbps) {
      results.add(const DiagnosticResult(
        title: 'Subida lenta',
        message:
            'Tu velocidad de subida es baja. Puede afectar videollamadas y envío de archivos.',
        level: DiagnosticLevel.warning,
        emoji: '⬆️',
      ));
    }

    // ── Latency evaluation ──────────────────────────────────────────────────
    if (pingMs != null) {
      if (pingMs > _maxPingMs) {
        results.add(const DiagnosticResult(
          title: 'Alta latencia',
          message:
              'Alta latencia detectada. Posible congestión en la red o en el servidor.',
          level: DiagnosticLevel.warning,
          emoji: '⏱️',
        ));
      } else if (pingMs <= 20) {
        results.add(const DiagnosticResult(
          title: 'Latencia perfecta',
          message: 'Latencia muy baja. Tu conexión es ideal para gaming.',
          level: DiagnosticLevel.excellent,
          emoji: '🎮',
        ));
      }
    }

    // ── Overall excellent ───────────────────────────────────────────────────
    if (results.isEmpty &&
        downloadMbps != null &&
        uploadMbps != null &&
        pingMs != null) {
      results.add(const DiagnosticResult(
        title: 'Conexión estable',
        message:
            'Tu conexión es rápida y estable. Todo funciona correctamente.',
        level: DiagnosticLevel.excellent,
        emoji: '✅',
      ));
    }

    return results;
  }

  /// Calculates estimated distance (in meters) to the router using the
  /// Log-Distance Path Loss Model: d = 10^((A - RSSI) / (10 * n))
  /// [rssi] Measured RSSI in dBm.
  /// [A] Calibration constant: expected RSSI at 1 meter (default -50 dBm).
  /// [n] Path-loss exponent (default 2.7 for indoor environments).
  static double estimateDistance(int rssi, {double a = -50.0, double n = 2.7}) {
    return pow(10.0, (a - rssi) / (10.0 * n)).toDouble();
  }

  static String rssiToQuality(int rssi) {
    if (rssi >= -50) return 'Excelente';
    if (rssi >= -60) return 'Buena';
    if (rssi >= -70) return 'Débil';
    return 'Muy mala';
  }
}
