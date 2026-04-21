import 'dart:io';

/// Service that measures latency by timing a TCP socket connection.
/// This is more reliable than ICMP ping in production mobile environments
/// since ICMP is often blocked by firewalls.
class PingService {
  static const String _host = '8.8.8.8';
  static const int _port = 53; // DNS port – almost always reachable
  static const int _timeoutSeconds = 5;
  static const int _samples = 5;

  /// Returns a stream emitting individual ping results in milliseconds.
  /// Emits -1 if a sample times out or fails.
  Stream<int> pingStream() async* {
    for (int i = 0; i < _samples; i++) {
      yield await _singlePing();
      await Future.delayed(const Duration(milliseconds: 300));
    }
  }

  /// Returns the average RTT in ms, computed over [_samples] samples.
  /// Returns null if all samples failed.
  Future<int?> measureAveragePing() async {
    final samples = <int>[];
    await for (final ms in pingStream()) {
      if (ms != -1) samples.add(ms);
    }
    if (samples.isEmpty) return null;
    return (samples.reduce((a, b) => a + b) / samples.length).round();
  }

  Future<int> _singlePing() async {
    final stopwatch = Stopwatch()..start();
    try {
      final socket = await Socket.connect(
        _host,
        _port,
        timeout: const Duration(seconds: _timeoutSeconds),
      );
      stopwatch.stop();
      socket.destroy();
      return stopwatch.elapsedMilliseconds;
    } catch (_) {
      stopwatch.stop();
      return -1;
    }
  }
}
