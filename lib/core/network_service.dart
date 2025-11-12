import 'dart:async';
import 'package:connectivity_plus/connectivity_plus.dart';

class NetworkService {
  final Connectivity _connectivity = Connectivity();
  final StreamController<bool> _controller = StreamController<bool>.broadcast();

  NetworkService() {
    _connectivity.onConnectivityChanged
        .listen((List<ConnectivityResult> results) {
      final isOnline =
          results.isNotEmpty && !results.contains(ConnectivityResult.none);
      _controller.sink.add(isOnline);
    });
  }

  Stream<bool> get connectionStream => _controller.stream;

  void dispose() {
    _controller.close();
  }
}
