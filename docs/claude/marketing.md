# 마케팅 자산과 Pro 테스트

CLAUDE.md에서 옮김.

## 마케팅 자산

`marketing/` — 앱스토어 스크린샷 6장(1320x2868, 6.9인치 규격)과 등록 문구(`app-store-copy.md`, 1.2.0에서 ASO로 이름·부제·키워드 재작성).
스크린샷은 `ios/Tools/make_screenshots.swift`가 만든다. 실기기 캡처를 헤드라인과 함께 합성하는 방식이며,
캡처를 갱신하려면 시뮬레이터 화면을 `xcrun simctl io <udid> screenshot`으로 다시 찍어 넣고 도구를 재실행한다.

```bash
swift Tools/make_screenshots.swift <캡처폴더> <출력폴더>   # ios/ 에서 실행
```

스크린샷 속 세션 이름·코트는 데모용으로 채운 값이다. 실제 사용자 데이터가 아니다.
2026-10-12에 D1–D4 화면 기준으로 다시 만들었다: 히어로(Pro 9:16 클립) · 내 경기(라이브러리) · 세션 화면 · 릴스 결과 · 시즌.
데모 장소명은 앱 데이터의 meta.json `placeName`을 직접 고쳐 넣었다.
캡처는 영어 UI + Debug Pro(테스트 광고 배너가 안 찍히게) + `simctl status_bar override --time 9:41`. 히어로는 `hero.jpg`로 넣는다.
2026-10-28부터 9개 언어 세트가 `marketing/screenshots/<locale>/`에 있다(`make_screenshots.swift <캡처> <출력> <locale>`).
2026-11-17(2.0): 맨 앞에 "랠리만" 프레임(`s7_rallies.png`, 심사 샘플 캡처)을 넣어 7장이 됐다(기존 01~06 → 02~07).
2026-11-18(2.1): 7번에 도전 탭 프레임(`s8_challenges.png`)을 넣어 8장(시즌 07 → 08). 도전 문구는 도구의 `challenge` 표가 `copy`에 끼워 넣는다.
캡처용 기록은 meta.json만 있는 임시 경기 8개로 만들고 지웠다. 세션·시즌 프레임은 다시 찍지 않아 아래 끝에 3탭 바가 살짝 걸려 있다.
2026-10-30(1.2.0): 히어로 · 편집기 자막(NEW 칩) · 세션 · 편집기 줌 · 릴스 · 시즌 6장(`screenshot-plan.md`). 히어로는 10-28 캡처 재사용,
편집기 캡처는 test_import 세션 #1(가로, "MATCH POINT" 자막·줌 키를 meta.json에 직접 넣음)을 17초/21초에 세워 찍었다. 릴스 화면은 재생 중 프레임(영어 훅이 안 보이게).
데모 데이터: 샘플(`~/Downloads/IMG_0939.MOV`)을 앱 Documents/seed에 하드링크(`ln`, 복사 비용 없음)하고 Debug 빌드를 `-seedDemo`로 띄우면 가져와 감지한다.
언어는 `-rc_lang <code>` 실행 인자로 바꾸고, 코트 이름은 meta.json `placeName`을 언어별로 고쳐 찍었다.
2026-12-21(2.3): `screenshots-v3` 세트를 7장 그대로 다시 만들었다 — 3번 세션 화면 재촬영(타구 수는 앱에 실제로 있어 그대로), 4번에 AI 경기 요약(`s8_recap.png`), 슬로모션 프레임(`s5_moments`)은 뺐다. 시뮬레이터에는 온디바이스 모델이 없어서 Mac에서 같은 모델로 그 경기를 돌려 나온 문장을 Debug 전용 실행 인자 `-rc_demo_recap "<문장>"`으로 카드에 넣어 찍었다. 손으로 쓴 요약 문장은 금지. 캡처는 1320x2868 전체 화면을 `sips -c 2400 1320 --cropOffset 170 0`으로 잘라 넣는다.

## Pro 테스트

Debug 빌드에서 등급 알약을 1.2초 길게 누르면 `DebugProSheet`(Force Pro · 패스 부여/종료 · 오늘 광고 횟수 초기화)가 열린다.
리워드 광고는 Debug에서 구글 테스트 단위라 시뮬레이터에서도 끝까지 보면 실제로 패스가 열린다.
오늘 횟수를 바꿔 보려면 실행 인자 `-rc_pass_day_count 3` — 시뮬레이터 앱 plist를 직접 고치면 cfprefsd 캐시가 되돌린다.
구매는 Xcode에서 실행해야 `Ribatto.storekit`이 적용된다(`simctl launch`로는 상품이 안 불러와진다).

