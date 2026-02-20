# Do: 삼성 스마트 리모컨 플러터 앱 구현 가이드

> 삼성 스마트 TV/모니터 제어를 위한 실제 코드 구현 전략

## 1. 프로젝트 폴더 구조 (Project Structure)
Flutter BLoC 패턴을 적용한 폴더 구조를 제안합니다.

```
lib/
├── main.dart
├── app.dart
├── blocs/
│   ├── discovery/
│   │   ├── discovery_bloc.dart
│   │   ├── discovery_event.dart
│   │   └── discovery_state.dart
│   └── remote/
│       ├── remote_bloc.dart
│       ├── remote_event.dart
│       └── remote_state.dart
├── models/
│   ├── device.dart
│   └── remote_command.dart
├── repositories/
│   ├── device_repository.dart
│   └── bkend_repository.dart
├── widgets/
│   ├── remote_button.dart
│   └── device_card.dart
└── screens/
    ├── home_screen.dart
    └── remote_screen.dart
```

## 2. 필수 패키지 추가 (pubspec.yaml)
`pubspec.yaml` 파일에 다음 라이브러리를 추가해야 합니다.

```yaml
dependencies:
  flutter_bloc: ^8.1.3
  web_socket_channel: ^2.4.0
  http: ^1.1.0
  dio: ^5.3.3
  flutter_secure_storage: ^9.0.0
  upnp_client: ^0.1.0 # SSDP 검색용
```

## 3. 핵심 기능 구현 (Core Implementation)

### 3.1 삼성 SmartView WebSocket 연결
`repositories/device_repository.dart`에서 WebSocket을 통해 TV에 명령을 전송합니다.

```dart
import 'package:web_socket_channel/web_socket_channel.dart';
import 'dart:convert';

class DeviceRepository {
  WebSocketChannel? _channel;

  void connect(String ip, String appName) {
    final nameBase64 = base64Encode(utf8.encode(appName));
    final url = "ws://$ip:8001/api/v2/channels/samsung.remote.control?name=$nameBase64";
    _channel = WebSocketChannel.connect(Uri.parse(url));
  }

  void sendKey(String key) {
    final payload = {
      "method": "ms.remote.control",
      "params": {
        "Cmd": "Click",
        "DataOfCmd": key,
        "Option": "false",
        "TypeOfRemote": "SendRemoteKey"
      }
    };
    _channel?.sink.add(jsonEncode(payload));
  }
}
```

### 3.2 bkend.ai 연동 (bkendFetch 패턴)
`repositories/bkend_repository.dart`에서 사용 로그를 전송합니다.

```dart
import 'package:dio/dio.dart';

class BkendRepository {
  final Dio _dio = Dio(BaseOptions(
    baseUrl: 'https://api-client.bkend.ai',
    headers: {
      'X-Project-Id': 'YOUR_PROJECT_ID',
      'X-Environment': 'dev',
      'X-API-Key': 'YOUR_API_KEY',
    },
  ));

  Future<void> logCommand(String deviceId, String command) async {
    await _dio.post('/data/remote_logs', data: {
      'deviceId': deviceId,
      'command': command,
      'timestamp': DateTime.now().toIso8601String(),
    });
  }
}
```

## 4. 구현 단계별 체크리스트
1. [ ] **SSDP 검색**: 로컬 네트워크의 TV IP를 자동으로 찾는지 확인.
2. [ ] **WebSocket 연결**: TV 화면에 인증 팝업이 뜨는지 확인.
3. [ ] **명령어 전송**: 볼륨/채널 조절 명령이 실시간으로 동작하는지 확인.
4. [ ] **bkend.ai 로그**: 클릭 이벤트가 백엔드 테이블에 기록되는지 확인.

---
*Created by Gemini CLI PDCA Skill*
