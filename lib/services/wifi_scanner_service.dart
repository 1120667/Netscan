import 'package:network_info_plus/network_info_plus.dart';
import 'package:wifi_signal_strength_indicator/wifi_signal_strength_indicator.dart';
import 'diagnostic_engine.dart';

class WifiInfo {
  final int? rssi;
  final double? distanceMeters;
  final String? ssid;
  final String quality;
  final int signalLevel;

  WifiInfo({
    this.rssi,
    this.distanceMeters,
    this.ssid,
    required this.quality,
    required this.signalLevel,
  });
}

class WifiScannerService {
  final NetworkInfo _networkInfo = NetworkInfo();

  Future<WifiInfo> scan() async {
    try {
      final ssid = await _networkInfo.getWifiName();

      final signalStrength = await WifiSignalStrength.getSignalStrength();
      final signalLevel = await WifiSignalStrength.getSignalLevel();

      int? rssi = signalStrength;

      if (rssi == null) {
        return WifiInfo(quality: 'Desconocido', signalLevel: 0);
      }

      final distance = DiagnosticEngine.estimateDistance(rssi);
      final quality = DiagnosticEngine.rssiToQuality(rssi);
      final level = signalLevel ?? _rssiToLevel(rssi);

      return WifiInfo(
        rssi: rssi,
        distanceMeters: distance,
        ssid: ssid?.replaceAll('"', ''),
        quality: quality,
        signalLevel: level,
      );
    } catch (_) {
      return WifiInfo(quality: 'Desconocido', signalLevel: 0);
    }
  }

  /// Converts RSSI dBm to a 0–4 bar level for display
  int _rssiToLevel(int rssi) {
    if (rssi >= -50) return 4;
    if (rssi >= -60) return 3;
    if (rssi >= -70) return 2;
    if (rssi >= -80) return 1;
    return 0;
  }

  /// Streams updated WiFi info every [intervalSeconds] seconds.
  Stream<WifiInfo> wifiStream({int intervalSeconds = 3}) async* {
    while (true) {
      yield await scan();
      await Future.delayed(Duration(seconds: intervalSeconds));
    }
  }
}
