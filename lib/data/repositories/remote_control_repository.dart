import 'dart:convert';
import 'package:web_socket_channel/web_socket_channel.dart';

class RemoteControlRepository {
  WebSocketChannel? _channel;

  void connect(String ipAddress, String appName) {
    final encodedName = base64Encode(utf8.encode(appName));
    final url = 'ws://$ipAddress:8001/api/v2/channels/samsung.remote.control?name=$encodedName';
    _channel = WebSocketChannel.connect(Uri.parse(url));
  }

  void sendKey(String key) {
    if (_channel == null) return;

    final payload = {
      "method": "ms.remote.control",
      "params": {
        "Cmd": "Click",
        "DataOfCmd": key,
        "Option": "false",
        "TypeOfRemote": "SendRemoteKey"
      }
    };

    _channel!.sink.add(jsonEncode(payload));
  }

  void disconnect() {
    _channel?.sink.close();
  }
}
