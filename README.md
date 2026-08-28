# MacBook Neo

웹캠으로 양손을 인식해서, 손가락 10개를 모두 펴면 "MacBook Neo" 완성 이펙트가 뜨는 인터랙티브 웹 프로토타입입니다.

빌드 도구나 서버 없이 `index.html` 파일 하나로 동작하며, GitHub Pages 등 정적 호스팅에 그대로 올릴 수 있습니다.

> ⚠️ **비공식 개인 팬 프로젝트입니다. Apple과 무관하며, 어떠한 공식적인 제휴·후원 관계도 없습니다.**

## 사용법

1. 페이지에 접속하면 안내 화면이 뜹니다. **카메라 시작** 버튼을 누르고 카메라 권한을 허용하세요.
2. 손 인식 모델(수 MB)이 로딩되는 동안 잠시 기다립니다.
3. 웹캠에 양손을 비추고, 화면 왼쪽에 왼손 / 오른쪽에 오른손을 두면 인식이 잘 됩니다.
4. 손가락 10개를 모두 펴면 중앙 게이지가 채워지고, 100%가 되면 완성 연출과 캐릭터가 등장합니다.
5. 엄지-검지를 꼬집듯 붙이면 등장한 캐릭터가 그 손가락 끝을 따라다닙니다.

> 🔒 **개인정보**: 손 영상은 브라우저 안에서만 처리됩니다. 어디에도 전송·저장되지 않습니다.

## 실행 방법

카메라 권한 때문에 `file://`로 더블클릭해서 열면 동작하지 않고, `https` 또는 `localhost`에서 열어야 합니다.

```bash
# 이 폴더에서
python3 -m http.server 8080
# 브라우저에서 http://localhost:8080 접속
```

VSCode의 Live Server 확장 등 원하는 정적 서버 아무거나 사용해도 됩니다.

### GitHub Pages 배포

GitHub에 Public 저장소를 먼저 만들어둔 뒤, 저장소 루트에서:

```bash
./deploy.sh <저장소 URL> ["커밋 메시지"]
# 예) ./deploy.sh git@github.com:me/apple-neo.git "완성 이펙트 추가"
```

`deploy.sh`는 배포 전 자동 점검(`tools/check_deploy.py`) → git 초기화/원격 설정 → 커밋 → 푸시 → 배포 URL 안내까지 한 번에 처리합니다. 저장소 URL을 생략하면 실행 중에 물어봅니다. 처음 저장소 Settings → Pages → Source에서 배포 브랜치(`main`)와 루트(`/`)를 한 번 지정해줘야 합니다.

수동으로 하고 싶다면: `index.html`이 저장소 루트에 있는 상태로 push한 뒤 Pages 설정을 하고, `https://<사용자명>.github.io/<저장소명>/`으로 접속하면 됩니다.

## 지원 환경

- 최신 Chrome, Safari, Edge, Firefox에서 확인되었습니다. 카메라 권한을 거부한 경우 안내 화면의 재시도 버튼과 브라우저별 허용 방법을 참고하세요.
- 모바일 접속을 막지는 않지만, 양손을 동시에 화면 좌우로 벌려 웹캠에 비추는 UX라 노트북/데스크탑에서 가장 잘 동작합니다.
- macOS 방문자는 시스템 SF Pro 폰트가 자동 적용되고, 그 외 환경은 [Inter](https://fonts.google.com/specimen/Inter)(Google Fonts, weight 400/600)로 폴백됩니다.

## 사용 기술

- 순수 HTML / CSS / JavaScript (ES 모듈, 빌드 도구 없음)
- [MediaPipe Tasks Vision — HandLandmarker](https://ai.google.dev/edge/mediapipe/solutions/vision/hand_landmarker): 웹캠 영상에서 양손 21개 랜드마크를 실시간 추론 (CDN에서 로드, GPU delegate)
- Canvas 2D: 손가락 글자, 원형 게이지, 완성 연출, 캐릭터, macOS 스타일 메뉴바/독 오버레이를 전부 캔버스에 직접 렌더링

## 튜닝 포인트

모든 수치는 `index.html` 상단 `CONFIG` 객체 하나에 모여 있습니다.

- `finger.onRatio` / `finger.offRatio`, `thumb.onRatio` / `thumb.offRatio`: 손가락/엄지 폄·접힘 판정 임계값 (실측 기반, 카메라·손 크기에 따라 재보정 필요할 수 있음)
- `dwellMs`: 상태 변경 확정까지 유지 시간
- `requireExact`: `true`로 바꾸면 정확히 10개일 때만 완성 인정 (기본은 `tolerance`만큼 여유)
- `colors`, `font`: 색상/폰트/자간
- `completion`, `sequence`: 완성 이펙트 및 암전→reveal 연출 타이밍
- `showDebugPanel`: 배포 기본값은 `false`(숨김). 실행 중 **D 키**를 누르면 좌하단 디버그 패널(FPS, 손별 판정 비율 등)을 켜고 끌 수 있습니다.

## 파일 구성

- `index.html` — 전체 앱 (HTML + CSS + JS 한 파일)
- `dock-macos.png`, `png-clipart-apple-logo-svg-company-logo.png`, `lil-finder-guy-03.jpg.avif` — 배포에 쓰이는 이미지 에셋 (상대 경로로 참조)
- `assets/original/` — 위 에셋들을 만들 때 쓴 원본 소스 (배포에는 불필요, `.gitignore`로 제외됨)
- `deploy.sh` — GitHub Pages 배포 자동화 스크립트 (git이 없는 저장소에서 바로 실행 가능)
- `tools/check_deploy.py` — 배포 전 자동 점검 스크립트 (`--fix`로 일부 자동 수정 가능). `.gitignore`로 제외되어 공개 저장소에는 올라가지 않는 로컬 전용 도구입니다.
