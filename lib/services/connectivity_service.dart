import 'dart:async';

import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:internet_connection_checker_plus/internet_connection_checker_plus.dart';

class ConnectivityService {
  ConnectivityService._();
  static final ConnectivityService instance = ConnectivityService._();

  final _controller = StreamController<bool>.broadcast();
  StreamSubscription<List<ConnectivityResult>>? _connectivitySub;
  bool _isInitialized = false;
  bool _isOnline = false;

  bool get isOnline => _isOnline;
  Stream<bool> get onlineStatusStream => _controller.stream;

  Future<void> init() async {
    if (_isInitialized) return;
    _isInitialized = true;

    await _refreshAndEmit();
    _connectivitySub = Connectivity().onConnectivityChanged.listen((_) async {
      await _refreshAndEmit();
    });
  }

  Future<bool> checkNow() async {
    return _refreshAndEmit();
  }

  Future<bool> _refreshAndEmit() async {
    final hasInternet = await InternetConnection().hasInternetAccess;
    if (hasInternet != _isOnline) {
      _isOnline = hasInternet;
      _controller.add(_isOnline);
    } else if (!_controller.hasListener) {
      _controller.add(_isOnline);
    }
    return _isOnline;
  }

  Future<void> dispose() async {
    await _connectivitySub?.cancel();
    await _controller.close();
    _isInitialized = false;
  }
}
