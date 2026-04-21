import 'dart:async';

import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:flutter_speed_test_plus/flutter_speed_test_plus.dart';

enum SpeedTestPhase { idle, ping, download, upload, done }

class SpeedTestProgress {
  final SpeedTestPhase phase;
  final double progressPercent;
  final double currentSpeedMbps;

  SpeedTestProgress({
    required this.phase,
    required this.progressPercent,
    required this.currentSpeedMbps,
  });
}

class SpeedTestResult {
  final double downloadMbps;
  final double uploadMbps;
  final String networkType;

  SpeedTestResult({
    required this.downloadMbps,
    required this.uploadMbps,
    required this.networkType,
  });
}

class SpeedTestSuite {
  final FlutterInternetSpeedTest _speedTestPlugin = FlutterInternetSpeedTest();

  final StreamController<SpeedTestProgress> _progressController =
      StreamController.broadcast();

  Stream<SpeedTestProgress> get progressStream => _progressController.stream;

  Future<SpeedTestResult> runFullTest() async {
    double downloadMbps = 0.0;
    double uploadMbps = 0.0;

    final connectivity = await Connectivity().checkConnectivity();
    final networkType = _parseNetworkType(connectivity);

    final completer = Completer<SpeedTestResult>();

    _progressController.add(
      SpeedTestProgress(
        phase: SpeedTestPhase.download,
        progressPercent: 0,
        currentSpeedMbps: 0,
      ),
    );

    _speedTestPlugin.startTesting(
      onStarted: () {
        _progressController.add(
          SpeedTestProgress(
            phase: SpeedTestPhase.download,
            progressPercent: 0,
            currentSpeedMbps: 0,
          ),
        );
      },
      onProgress: (double percent, TestResult data) {
        final mbps = data.transferRate;
        final isDownload = data.type == 'download';

        _progressController.add(
          SpeedTestProgress(
            phase: isDownload ? SpeedTestPhase.download : SpeedTestPhase.upload,
            progressPercent: percent,
            currentSpeedMbps: mbps ?? 0.0,
          ),
        );
      },
      onCompleted: (TestResult download, TestResult upload) {
        downloadMbps = download.transferRate ?? 0.0;
        uploadMbps = upload.transferRate ?? 0.0;

        _progressController.add(
          SpeedTestProgress(
            phase: SpeedTestPhase.done,
            progressPercent: 100,
            currentSpeedMbps: 0,
          ),
        );

        completer.complete(
          SpeedTestResult(
            downloadMbps: downloadMbps,
            uploadMbps: uploadMbps,
            networkType: networkType,
          ),
        );
      },
      onError: (String errorMessage, String speedTestError) {
        if (!completer.isCompleted) {
          completer.completeError(errorMessage);
        }
      },
      onDefaultServerSelectionInProgress: () {},
      onDefaultServerSelectionDone: (Client? client) {},
    );

    return completer.future;
  }

  String _parseNetworkType(List<ConnectivityResult> results) {
    if (results.contains(ConnectivityResult.wifi)) return 'WiFi';
    if (results.contains(ConnectivityResult.mobile)) return 'Celular';
    if (results.contains(ConnectivityResult.ethernet)) return 'Ethernet';
    return 'Sin conexión';
  }

  void dispose() {
    _progressController.close();
  }
}
