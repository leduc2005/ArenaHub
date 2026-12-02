import 'dart:async';

import 'package:flutter/widgets.dart';

class AppLifecycleObserver with WidgetsBindingObserver {
  final _controller = StreamController<AppLifecycleState>.broadcast();
  bool _attached = false;

  Stream<AppLifecycleState> get stream => _controller.stream;

  void attach() {
    if (_attached) return;
    WidgetsBinding.instance.addObserver(this);
    _attached = true;
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (!_controller.isClosed) {
      _controller.add(state);
    }
  }

  void dispose() {
    if (_attached) {
      WidgetsBinding.instance.removeObserver(this);
      _attached = false;
    }
    _controller.close();
  }
}
