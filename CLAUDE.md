# Ribatto — repo guide

라켓 스포츠 영상에서 랠리를 자동 감지해 릴스/쇼츠 클립을 만드는 온디바이스 앱.

## 이 저장소는 iOS 앱 하나다

`ios/` 가 유일한 제품이다. 예전에 있던 웹 프로토타입(`app/` — Python 서버 + 웹 UI)과
그 생성물(`output/`)은 Swift 포팅이 끝나 2026-09-02에 삭제했다. **웹 서비스 계획 없음.**
로드맵은 iOS 출시 → Android 순.

## 읽지 말 것 (토큰/사고 방지)

- **테스트 샘플은 `~/Downloads/IMG_0939.MOV`**(2026-11-20 지정, 4K 15분 4.1GB, 테니스). 절대 Read 금지 — 메타데이터는 `mdls`나 `ios/Tools` 검증 도구로.
  예전 `sample.mov`(6.6GB)·`sample2.mov`는 삭제됐다. 아래 기록에 남은 측정값은 그 녹화 기준이다.
- `ios/.build/`, `*.xcuserstate` — 빌드 산출물.

`.claude/settings.json`에서 위 경로 Read를 deny 처리해 뒀다.

## iOS 앱 지도 (요약 — 상세는 docs/claude/app-map.md)

```
ios/Ribatto/
  RibattoApp.swift   진입점 · 온보딩 분기 · 4탭(경기/클립/릴스/기록) — **탭은 최소 4개 유지**(오너, 2026-12-20)
  Models.swift       Sport·Sensitivity·AspectSetting·Session·RallySegment·CaptionSettings
  L10n.swift         인앱 다국어 9종 (en 기본 / ko ja es pt de fr it zh-Hans)
  CaptionText.swift  캡션 토큰 → 클립별 문구 치환
  Engine/            ★ 핵심 로직: AudioLoader · RallyDetector · SoundCheck · SmartCrop · PlayerTracker · PoseTrack · ClipExporter ·
                     Stabilizer · ReelBuilder · FrameSequence · PersonDetector · HighlightMerger · VideoProbe
  Store/             SessionStore · ProPass · PurchaseManager · AdsManager · BackgroundWork · ShareInbox
  Views/             화면들 (Editor/ 등)
ios/RibattoShare/    공유 확장 (사진·파일 앱 공유 시트 → Inbox). 앱과 App Group group.com.ribatto.app 공유
ios/Eval/            감지 평가 (docs/claude/eval.md)
ios/Tools/           스크린샷·검증 도구
marketing/           스토어 스크린샷·문구·아이콘 (docs/claude/marketing.md)
```

## Pro와 패스 핵심 (상세는 docs/claude/features.md)

- 게이팅은 `isPro`. **Pro**(구매) = 광고 없음·원본화질·워터마크 없음·스마트 세로 크롭·인물 추적·일괄저장·클립병합. 결제자는 광고 SDK를 아예 시작하지 않는다.
- **패스**(리워드 광고 1편) = 위 기능을 다음 작업 한 번에, 하루 3번. 렌더는 시작 시점의 tier를 굽는다.
- 용어: 유료는 **Pro**, 광고로 여는 한 번은 **패스**. 잠긴 기능 배지는 `PRO`. 정책 원본은 `ios/PLAN_1.3.0_IAP.md` v3.

## 빌드 / 실행

```bash
DEVELOPER_DIR=/Applications/Xcode.app/Contents/Developer xcodebuild -project ios/Ribatto.xcodeproj -scheme Ribatto -destination 'platform=iOS Simulator,name=iPhone 17' build
```

이 Mac은 `xcode-select`가 Command Line Tools를 가리켜서 `DEVELOPER_DIR` 접두가 필요하다.

## 작업 규칙

- 코드 삭제·수정 전에 **반드시 사용자에게 확인**받는다.
- git 저장소다(main). 커밋은 사용자가 요청할 때만 한다.
- 문자열 추가 시 L10n.swift의 9개 언어 모두. %d·%@ 자리표시자는 원문과 개수·순서가 같아야 한다.
- `DebugProSheet`는 파일 전체가 `#if DEBUG`. 릴리스에 숨은 기능이 있으면 심사 2.3.1 거절 사유다.
- 긴 렌더는 `beginBackgroundTask`로 보호된다. `.failed`는 진행 중이 아니라 메시지이므로 busy 판정은 `isBusy`를 쓴다.
- 재렌더는 원본을 먼저 확보한 뒤 기존 클립을 지운다. 순서를 되돌리면 원본이 사라진 세션의 클립이 전부 날아간다.
- **프레임/샘플 루프에는 반드시 `autoreleasepool`.** 빠뜨리면 Mac에서는 멀쩡하고 기기에서만 긴 랠리가 죽는다.
- RallyDetector·SoundCheck·Sport·Sensitivity 값을 바꾸면 eval 전후 숫자를 함께 보고한다(docs/claude/eval.md).
- 확인 창은 `.alert`로 쓴다(`confirmationDialog` 금지). "업로드 없음"이라고 쓰지 말 것. NextLevelSessionExporter 다시 붙이지 말 것.
- 위 밖의 영역별 함정(렌더·백그라운드·광고·동의·접근성·개인정보 매니페스트 등)은 docs/claude/pitfalls.md — 그 영역 코드를 고치기 전에 읽는다.

## 필요할 때 읽을 문서 (docs/claude/)

- `app-map.md` — 파일별 상세 역할·설계 이유. 특정 파일/모듈을 처음 고치거나 구조를 파악할 때.
- `features.md` — 랠리 번호와 되돌리기, 패스 제안 흐름, Pro와 패스 전체(가격·결제 화면·공유 흐름). 랠리 편집·광고·결제·패스 관련 작업 때.
- `pitfalls.md` — 작업 규칙 중 영역별 함정과 그 이유(메모리·렌더 재개·백그라운드·광고 타이밍·UMP·PrivacyInfo·접근성 레이아웃 등). 해당 영역을 고치기 전에.
- `design-system.md` — 색·서체·아이콘·클립 플레이어/라이브러리 UI 규칙. 화면·스타일 작업 때.
- `marketing.md` — 스토어 스크린샷 제작법·데모 데이터, Debug Pro 테스트 방법. 스크린샷·스토어 문구·Pro 테스트 때.
- `eval.md` — 감지 평가 실행법과 규칙. 감지 로직을 바꿀 때.
