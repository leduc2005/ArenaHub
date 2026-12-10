import 'package:socket_io_client/socket_io_client.dart' as io;

import '../constants/api_constants.dart';
import '../storage/hive_service.dart';

class SocketService {
  SocketService(this._hive);

  final HiveService _hive;

  io.Socket createMatchSocket() {
    final token = _hive.token;
    final builder = io.OptionBuilder()
        .setTransports(['websocket'])
        .disableAutoConnect()
        .enableForceNew()
        .enableReconnection();
    if (token != null && token.isNotEmpty) {
      builder.setAuth({'token': token});
    }
    return io.io(serverUrl, builder.build());
  }
}
