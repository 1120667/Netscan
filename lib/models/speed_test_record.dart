import 'dart:convert';

class SpeedTestRecord {
  final String id;
  final DateTime timestamp;
  final double downloadMbps;
  final double uploadMbps;
  final int pingMs;
  final int? rssi;
  final String? ssid;
  final String networkType;

  SpeedTestRecord({
    required this.id,
    required this.timestamp,
    required this.downloadMbps,
    required this.uploadMbps,
    required this.pingMs,
    this.rssi,
    this.ssid,
    required this.networkType,
  });

  Map<String, dynamic> toJson() => {
        'id': id,
        'timestamp': timestamp.toIso8601String(),
        'downloadMbps': downloadMbps,
        'uploadMbps': uploadMbps,
        'pingMs': pingMs,
        'rssi': rssi,
        'ssid': ssid,
        'networkType': networkType,
      };

  factory SpeedTestRecord.fromJson(Map<String, dynamic> json) => SpeedTestRecord(
        id: json['id'] as String,
        timestamp: DateTime.parse(json['timestamp'] as String),
        downloadMbps: (json['downloadMbps'] as num).toDouble(),
        uploadMbps: (json['uploadMbps'] as num).toDouble(),
        pingMs: json['pingMs'] as int,
        rssi: json['rssi'] as int?,
        ssid: json['ssid'] as String?,
        networkType: json['networkType'] as String,
      );

  String toJsonString() => jsonEncode(toJson());

  factory SpeedTestRecord.fromJsonString(String jsonString) =>
      SpeedTestRecord.fromJson(jsonDecode(jsonString) as Map<String, dynamic>);

  static String generateId() => DateTime.now().millisecondsSinceEpoch.toString();
}