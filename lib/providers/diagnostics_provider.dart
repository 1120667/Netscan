import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:internet_connection_checker_plus/internet_connection_checker_plus.dart';
import 'package:permission_handler/permission_handler.dart';

import '../models/speed_test_record.dart';
import '../services/speed_test_suite.dart';
import '../services/ping_service.dart';
import '../services/wifi_scanner_service.dart';
import '../services/diagnostic_engine.dart';
import '../services/history_service.dart';

enum TestState { idle, checkingPermissions, testing, done, error }

class DiagnosticsProvider extends ChangeNotifier {
  // ── State ─────────────────────────────────────────────────────────────────
  TestState _testState = TestState.idle;
  SpeedTestPhase _currentPhase = SpeedTestPhase.idle;

  double _progressPercent = 0.0;
  double _liveSpeedMbps = 0.0;

  double? _downloadMbps;
  double? _uploadMbps;
  int? _pingMs;
  int? _rssi;
  double? _distanceMeters;
  String _signalQuality = 'Desconocido';
  int _signalLevel = 0;
  String _networkType = '—';
  String? _ssid;
  bool _hasInternet = false;

  List<DiagnosticResult> _diagnostics = [];
  String _errorMessage = '';

  StreamSubscription<SpeedTestProgress>? _speedSub;
  StreamSubscription? _wifiSub;
  final WifiScannerService _wifiScanner = WifiScannerService();
  final PingService _pingService = PingService();
  HistoryService? _historyService;

  // ── Getters ───────────────────────────────────────────────────────────────
  TestState get testState => _testState;
  SpeedTestPhase get currentPhase => _currentPhase;
  double get progressPercent => _progressPercent;
  double get liveSpeedMbps => _liveSpeedMbps;
  double? get downloadMbps => _downloadMbps;
  double? get uploadMbps => _uploadMbps;
  int? get pingMs => _pingMs;
  int? get rssi => _rssi;
  double? get distanceMeters => _distanceMeters;
  String get signalQuality => _signalQuality;
  int get signalLevel => _signalLevel;
  String get networkType => _networkType;
  String? get ssid => _ssid;
  bool get hasInternet => _hasInternet;
  List<DiagnosticResult> get diagnostics => _diagnostics;
  String get errorMessage => _errorMessage;

  bool get isRunning => _testState == TestState.testing;
  bool get isDone => _testState == TestState.done;
  bool get isIdle => _testState == TestState.idle;

  HistoryService? get historyService => _historyService;

  Future<void> initHistory(HistoryService service) async {
    _historyService = service;
  }

  // ── Init WiFi monitor ─────────────────────────────────────────────────────
  DiagnosticsProvider() {
    _startWifiMonitor();
    _checkInternet();
  }

  void _startWifiMonitor() {
    _wifiSub = _wifiScanner.wifiStream(intervalSeconds: 4).listen((info) {
      _rssi = info.rssi;
      _distanceMeters = info.distanceMeters;
      _signalQuality = info.quality;
      _signalLevel = info.signalLevel;
      _ssid = info.ssid;
      notifyListeners();
    });
  }

  Future<void> _checkInternet() async {
    _hasInternet = await InternetConnection().hasInternetAccess;
    notifyListeners();
  }

  // ── Main action ───────────────────────────────────────────────────────────
  Future<void> startTest() async {
    if (_testState == TestState.testing) return;

    _reset();
    _testState = TestState.checkingPermissions;
    notifyListeners();

    // Request location permission (required for WiFi info on Android 10+)
    final locStatus = await Permission.location.request();
    if (!locStatus.isGranted) {
      _errorMessage =
          'Se necesita permiso de ubicación para leer la señal WiFi.';
      _testState = TestState.error;
      notifyListeners();
      return;
    }

    _hasInternet = await InternetConnection().hasInternetAccess;
    if (!_hasInternet) {
      _errorMessage = 'No hay conexión a internet activa.';
      _testState = TestState.error;
      notifyListeners();
      return;
    }

    _testState = TestState.testing;
    _currentPhase = SpeedTestPhase.ping;
    notifyListeners();

    // ── Step 1: Ping ────────────────────────────────────────────────────────
    _pingMs = await _pingService.measureAveragePing();
    _currentPhase = SpeedTestPhase.download;
    notifyListeners();

    // ── Step 2: Speed Test ──────────────────────────────────────────────────
    final suite = SpeedTestSuite();
    _speedSub = suite.progressStream.listen((progress) {
      _currentPhase = progress.phase;
      _progressPercent = progress.progressPercent;
      _liveSpeedMbps = progress.currentSpeedMbps;
      notifyListeners();
    });

    try {
      final result = await suite.runFullTest();
      _downloadMbps = result.downloadMbps;
      _uploadMbps = result.uploadMbps;
      _networkType = result.networkType;

      // ── Step 3: Diagnostics ─────────────────────────────────────────────
      _diagnostics = DiagnosticEngine.evaluate(
        downloadMbps: _downloadMbps,
        uploadMbps: _uploadMbps,
        pingMs: _pingMs,
        rssi: _rssi,
      );

      // Save to history
      debugPrint('=== DEBUG: Saving history ===');
      debugPrint('_historyService: $_historyService');
      debugPrint('_downloadMbps: $_downloadMbps');
      debugPrint('_uploadMbps: $_uploadMbps');
      debugPrint('_pingMs: $_pingMs');
      debugPrint('_networkType: $_networkType');
      
      if (_historyService != null && _downloadMbps != null && _uploadMbps != null) {
        try {
          final record = SpeedTestRecord(
            id: SpeedTestRecord.generateId(),
            timestamp: DateTime.now(),
            downloadMbps: _downloadMbps!,
            uploadMbps: _uploadMbps!,
            pingMs: _pingMs ?? 0,
            rssi: _rssi,
            ssid: _ssid,
            networkType: _networkType,
          );
          debugPrint('Record created: $record');
          await _historyService!.addRecord(record);
          debugPrint('Record saved successfully!');
          
          final history = _historyService!.getHistory();
          debugPrint('History count after save: ${history.length}');
        } catch (e, stack) {
          debugPrint('Error saving history: $e');
          debugPrint('Stack trace: $stack');
        }
      } else {
        debugPrint('=== DEBUG: History NOT saved - conditions not met ===');
      }

      _testState = TestState.done;
      _currentPhase = SpeedTestPhase.done;
    } catch (e) {
      _errorMessage = 'Error en la prueba: ${e.toString()}';
      _testState = TestState.error;
    } finally {
      await _speedSub?.cancel();
      suite.dispose();
      notifyListeners();
    }
  }

  void resetTest() {
    _reset();
    notifyListeners();
  }

  void _reset() {
    _testState = TestState.idle;
    _currentPhase = SpeedTestPhase.idle;
    _progressPercent = 0.0;
    _liveSpeedMbps = 0.0;
    _downloadMbps = null;
    _uploadMbps = null;
    _pingMs = null;
    _diagnostics = [];
    _errorMessage = '';
    _networkType = '—';
  }

  @override
  void dispose() {
    _speedSub?.cancel();
    _wifiSub?.cancel();
    super.dispose();
  }
}
