# Design: 삼성 스마트 리모컨 플러터 앱 개발

> 삼성 스마트 TV/모니터 제어를 위한 기술 사양 및 아키텍처 설계

## 1. 시스템 아키텍처 (System Architecture)

### 1.1 Flutter 아키텍처 (BLoC Pattern)
- **UI Layer**: Material 3 기반의 반응형 리모컨 인터페이스.
- **Business Logic Layer (BLoC)**: 
  - `DiscoveryBloc`: 로컬 네트워크 장치 탐색 상태 관리.
  - `RemoteControlBloc`: WebSocket 연결 및 명령 전송 상태 관리.
- **Data Layer**: 
  - `DeviceRepository`: 장치 검색 및 연결 정보 관리.
  - `BkendRepository`: bkend.ai API 통신 담당.

### 1.2 통신 흐름 (Communication Flow)
1. **Discovery**: App → SSDP (M-SEARCH) → TV Response (Location URL).
2. **Pairing**: App → WebSocket (Samsung API) → TV (Display PIN) → App (Input PIN).
3. **Control**: App → WebSocket (JSON Command) → TV (Action).

## 2. 데이터 모델 (Data Models)

### 2.1 Device 모델 (장치 정보)
```dart
class SamsungDevice {
  final String id;
  final String name;
  final String ipAddress;
  final String modelName;
  final String? token; // 인증 토큰
}
```

### 2.2 bkend.ai 스키마 설계 (Backend Schema)
- **Table: `devices`** (즐겨찾기 장치)
  - `userId`: string (회원 ID)
  - `deviceName`: string
  - `ipAddress`: string
  - `macAddress`: string
- **Table: `remote_logs`** (사용 로그)
  - `deviceId`: string
  - `command`: string (e.g., "KEY_VOLDOWN")
  - `timestamp`: date

## 3. 상세 기능 설계 (Detailed Design)

### 3.1 삼성 SmartView API (WebSocket)
- **URL**: `ws://<TV_IP>:8001/api/v2/channels/samsung.remote.control?name=<APP_NAME_BASE64>`
- **Command Payload**:
```json
{
  "method": "ms.remote.control",
  "params": {
    "Cmd": "Click",
    "DataOfCmd": "KEY_VOLDOWN",
    "Option": "false",
    "TypeOfRemote": "SendRemoteKey"
  }
}
```

### 3.2 UI 구성요소 (UI Components)
- **Home**: 장치 리스트 및 검색 버튼.
- **Remote Panel**: 
  - Power (상단), Volume/Channel (중앙 슬라이더/버튼), D-Pad (중앙 원형).
  - 바로가기 버튼 (Netflix, YouTube, Prime Video).
- **Settings**: bkend.ai 연동 설정 및 로그 확인.

## 4. 보안 및 인증 (Security & Auth)
- **Local Network**: TV 인증 시 발급되는 `token`을 Flutter Secure Storage에 안전하게 저장.
- **Cloud**: `bkend.ai` 통신 시 JWT(JSON Web Token) 및 API Key 사용.

---
*Created by Gemini CLI PDCA Skill*
