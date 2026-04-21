import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/speed_test_record.dart';

class HistoryService {
  static const String _historyKey = 'speed_test_history';
  static const int _maxRecords = 50;

  final SharedPreferences _prefs;

  HistoryService(this._prefs);

  static Future<HistoryService> init() async {
    final prefs = await SharedPreferences.getInstance();
    return HistoryService(prefs);
  }

  List<SpeedTestRecord> getHistory() {
    final jsonString = _prefs.getString(_historyKey);
    debugPrint('=== HISTORY SERVICE: getHistory() called ===');
    debugPrint('Raw JSON string: $jsonString');
    if (jsonString == null || jsonString.isEmpty) {
      debugPrint('No history found');
      return [];
    }

    try {
      final List<dynamic> jsonList = jsonDecode(jsonString) as List<dynamic>;
      final records = jsonList
          .map((e) => SpeedTestRecord.fromJson(e as Map<String, dynamic>))
          .toList()
        ..sort((a, b) => b.timestamp.compareTo(a.timestamp));
      debugPrint('Loaded ${records.length} records');
      return records;
    } catch (e) {
      debugPrint('Error parsing history: $e');
      return [];
    }
  }

  Future<void> addRecord(SpeedTestRecord record) async {
    debugPrint('=== HISTORY SERVICE: addRecord() called ===');
    debugPrint('Adding record: $record');
    final history = getHistory();
    history.insert(0, record);

    if (history.length > _maxRecords) {
      history.removeRange(_maxRecords, history.length);
    }

    await _saveHistory(history);
    debugPrint('Record added. Total history: ${history.length}');
  }

  Future<void> deleteRecord(String id) async {
    final history = getHistory();
    history.removeWhere((r) => r.id == id);
    await _saveHistory(history);
  }

  Future<void> clearHistory() async {
    await _prefs.remove(_historyKey);
  }

  Future<void> _saveHistory(List<SpeedTestRecord> history) async {
    debugPrint('=== HISTORY SERVICE: _saveHistory() called ===');
    final jsonList = history.map((r) => r.toJson()).toList();
    final jsonString = jsonEncode(jsonList);
    debugPrint('Saving JSON: $jsonString');
    await _prefs.setString(_historyKey, jsonString);
    debugPrint('History saved to SharedPreferences');
  }

  Map<String, dynamic> getStatistics() {
    final history = getHistory();
    if (history.isEmpty) {
      return {
        'totalTests': 0,
        'avgDownload': 0.0,
        'avgUpload': 0.0,
        'avgPing': 0.0,
        'bestDownload': 0.0,
        'bestUpload': 0.0,
        'bestPing': 0,
      };
    }

    final downloads = history.map((r) => r.downloadMbps).toList();
    final uploads = history.map((r) => r.uploadMbps).toList();
    final pings = history.map((r) => r.pingMs).toList();

    return {
      'totalTests': history.length,
      'avgDownload': downloads.reduce((a, b) => a + b) / downloads.length,
      'avgUpload': uploads.reduce((a, b) => a + b) / uploads.length,
      'avgPing': pings.reduce((a, b) => a + b) / pings.length,
      'bestDownload': downloads.reduce((a, b) => a > b ? a : b),
      'bestUpload': uploads.reduce((a, b) => a > b ? a : b),
      'bestPing': pings.reduce((a, b) => a < b ? a : b),
    };
  }
}