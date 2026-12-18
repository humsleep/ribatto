# 디자인 시스템

CLAUDE.md에서 옮김.

## 디자인 시스템 (2026-10-28 리디자인, ios/REDESIGN_DIRECTIONS.md)

- 2026-10-30 중립 회색으로 교체(올리브 빛 회색 + 볼트 채움이 "촌스럽다"는 오너 피드백). 바닥 #0A0A0B · surface #141416 · surfaceHigh #1E1E21 ·
  raised2 #2A2A2E · letterbox #050506. 글자 primaryText #F5F5F7 / secondaryText #A1A1A6 / tertiaryText #8E8E93(raised2 위 금지, 4.38:1).
  주 버튼·선택 칩은 **흰 채움**(`primaryFill`/`onPrimary`). 볼트 `accent` #D4FF3F는 현재 선택·활성 토글/도구·PASS 테두리·브랜드 순간(인트로·워터마크·영상 자막색)에만.
  탭 안쪽 기본 tint는 흰색(RibattoApp, 탭 바 선택만 볼트). 데이터 `court` #5CC8DE(파형·타구 눈금), 상태 warning/danger #FF5A4F.
  볼트를 바꾸면 영상에 굽는 `CaptionColor.volt`·AccentColor 에셋·스크린샷 도구 볼트도 같이 바꾼다.
- 서체: UI는 전부 SF. 탭 제목 `.largeTitle.heavy.condensed`, 큰 숫자 `.heavy.compressed.monospacedDigit()`(숫자에만 compressed), 버튼 `.body.semibold` 최소 50·2줄.
- 영상 위 글자는 흰색만, 아래 55% 스크림. 카드 반경 16, 히어로 22.
- 앱 아이콘(2026-10-28 오너 제공): 볼트 공 + 소리 호 3개("타구음"). 원본 `marketing/icon/ribatto-icon-source.webp`, 브랜드 시트 `ribatto-brand-sheet.webp`.
  1024 sRGB 불투명으로 변환해 AppIcon icon-1024에 넣는다(알파 없음 확인). `ios/Tools/make_icon.swift`는 이전 생성기라 더는 쓰지 않는다. 시작 화면 로고 AppLogo는 그 아이콘을 둥글게 자른 것이고 LaunchBackground는 아이콘 바탕과 같은 #091100.
- 클립 플레이어: 왼쪽 X, 오른쪽 공유·⋯(즐겨찾기·다시 지정·삭제), 하단 '편집'·'릴스 만들기'. 릴스 결과와 릴스 탭 상세는 `ReelResultActions` 하나를 쓴다.
- 라이브러리: '선택' 버튼 없음(카드 길게 누르기 → 선택·삭제). 영상 하나를 가져오면 그 세션으로 바로 간다(NavigationPath).

