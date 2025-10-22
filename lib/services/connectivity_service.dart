import 'dart:async';
import 'package:connectivity_plus/connectivity_plus.dart';

class ConnectivityService {
  final Connectivity _connectivity = Connectivity();
  final StreamController<bool> _connectionStatusController =
      StreamController<bool>.broadcast();

  ConnectivityService() {
    // التغيير هنا: onConnectivityChanged يرجع List<ConnectivityResult>
    _connectivity.onConnectivityChanged.listen((List<ConnectivityResult> results) {
      _updateStatus(results);
    });
    _checkInitialConnection();
  }

  Stream<bool> get connectionStatusStream =>
      _connectionStatusController.stream;

  Future<void> _checkInitialConnection() async {
    // checkConnectivity() ما زالت ترجع ConnectivityResult واحد فقط
    var result = await _connectivity.checkConnectivity();
    _updateStatus(result); // نحوله إلى List عشان يركب مع _updateStatus
  }

  void _updateStatus(List<ConnectivityResult> results) {
    // متصل إذا أي نتيجة غير none
    bool isConnected =
        results.any((result) => result != ConnectivityResult.none);
    _connectionStatusController.add(isConnected);
  }

  void dispose() {
    _connectionStatusController.close();
  }
}
