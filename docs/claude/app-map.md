# iOS 앱 지도 (상세)

CLAUDE.md에서 옮김. 파일별 역할·설계 이유·실측 기록.


```
ios/Ribatto/
  RibattoApp.swift        진입점 · 온보딩 분기 · 4탭(라이브러리/릴스/도전/시즌, 태그 0/1/3/2). "모든 클립" 탭은 2026-10-11 삭제(세션 격자와 겹쳤다)
  Models.swift             Sport·Sensitivity·AspectSetting·Session·RallySegment·CaptionSettings
  L10n.swift               인앱 다국어 9종 (en 기본 / ko ja es pt de fr it zh-Hans) — 문자열은 9곳 모두 추가
                           s()는 없는 키를 영어로 폴백한다. 키 누락 검사는 세션 기록의 파서 스크립트 참고
  CaptionText.swift        캡션 토큰 {rank} {shots} {tempo} {duration} {rally} {place} {date} {sport} → 렌더 직전 클립별 문구로 치환(SessionStore)
                           없앤 토큰 {score} {opponent}는 옛 캡션에 남아 있을 수 있어 빈 문자열로 지운다(`retired`)
  Engine/                  ★ 핵심 로직, 실측 검증됨
    AudioLoader.swift      영상 → 16kHz 모노 샘플. 선택적 progress 콜백(진행률 + 300칸 음량 엔벨로프, 1%·0.25초 단위).
                           길이가 NaN·0·1초 미만이면 엔벨로프를 만들지 않는다 — 칸 크기가 1이 되어 샘플 배열만큼 커진다
    RallyDetector.swift    타구음 감지 (vDSP FFT + 2단 임계값)
                           + 랠리 점수화: 타구수 0.40 / 환호(voiceE 급등) 0.35 / 길이 0.25
                           RallySegment.hitTimes(타구 시각)·cheer(환호 비율, 3.5↑이면 🔥 배지·"환호 큰 순" 정렬)도 보존
                           즐겨찾기는 감지가 아니라 사용자 입력(RallySegment.favourite)
    SoundCheck.swift       감지 직후 iOS 내장 소리 분류기(SoundAnalysis .version1, 3초 창·겹침 0.9 — 0.5는 창 위치에 따라 판정이 뒤집혔다)로 랠리마다 두 번째 판정
                           racketConf < 0.15 && 타구 ≤ 5 → 버림(전부 버려지면 적용 안 함) · < 0.35 → 점수 절반
                           crowdConf(마지막 타 뒤 0.5~4초의 환호·박수·웃음)가 환호 점수와 🔥 배지(≥0.3)를 대신한다
                           옛 세션은 `reaction`이 cheer 비율을 같은 눈금으로 환산해 폴백. 분류기가 못 돌면 감지 결과 그대로
                           기준값은 sample.mov 한 녹화(박수·볼머신·실내 없음)로 잡았다 — 그런 녹화가 생기면 다시 잴 것
    SmartCrop.swift        세로 크롭용 관심영역 추적 — 모션 기반(사람 인식 아님). 설계 이유는 파일 주석 참고
    PlayerTracker.swift    특정 인물 추적 — Vision 시드 추적 + 재획득 + SmartCrop 모션 폴백. Session.targetPlayer 있을 때 사용
                           Keyframe.box(디스플레이 좌표)를 채워 ClipExporter의 재프레이밍 입력이 됨
    ClipExporter.swift     클립 컷 · 화면비 · 페이드 · 워터마크/캡션 번인
                           인코딩은 리더/라이터 한 패스(`encode`). 크롭 합성 프레임에 오버레이를 얹어 바로 쓴다
                           두 펌프는 `PumpGate`로 한 번만 재개된다. 한쪽이 실패하면 양쪽을 깨우고, 워치독이 0.5초마다
                           writer.status를 본다 — 라이터가 append 사이에 실패하면 두 입력 모두 영영 ready가 되지 않아
                           타임아웃도 없이 멈춘다(2026-09-18 시뮬레이터에서 재현). 한계 시간은 클립 길이×30(최소 120초)
                           비트레이트는 해상도·fps에서 계산(`bitrate`), Pro는 기기에서만 HEVC(시뮬레이터는 H.264)
                           실패하면 옛 2패스 경로(`legacyEncode`)로 떨어진다 — 조용히 떨어지므로 용량이 안 줄면 이걸 의심할 것
                           측정(2026-09-16, 18초 랠리): 무료 720p 9.50 → 2.84 Mbps · 22.0 → 6.4MB · 3.2초
                           2026-10-12 H.264 0.12 → 0.22 bit/px(인스타 재압축에 뭉갬). 시뮬레이터 무료 릴스 4.5 Mbps. HEVC(패스·기기)는 그대로
                           편집(1.2, 전부 무료): `ClipEdit`(Session.edit) = 색감 프리셋(`graded`, 오버레이 아래) · 세로 배경 블러/검정(`blackFilled`) ·
                           경기 소리 1/0.4/0. RenderStamp·needsRerender가 비교한다. 클립별 속도(RallySegment.speed, TrimSheet 0.5–2×)는
                           완성 파일을 한 번 더 인코딩하는 `retime`(피치 유지). 릴스는 속도를 무시하고 세션의 ClipEdit만 따른다
                           클립별 보정(2026-10-30): `RallySegment.edit`(nil = 경기 것을 따름)가 세션 ClipEdit보다 우선한다. 렌더 루프·`rerenderClip` 둘 다.
                           RenderStamp에는 넣지 않는다(속도처럼 그 클립만 다시 만든다). "모든 클립에 적용"(`useLookForAll`)은 세션 edit을 바꾸고
                           클립별 값을 지운 뒤, 적용이 전체 재렌더를 할 거면 맡기고 아니면 덮어썼던 클립만 다시 만든다
                           편집 시트(TrimSheet)는 원본 미리보기에 `graded`를 videoComposition으로 입혀 색감을 바로 보여 준다
                           자막·키프레임(2026-10-30, 무료): `RallySegment.subtitles`(구간별 CaptionSettings, CaptionEditorView `tokens: false`로 편집)·
                           `zoomKeys`(줌·중심, smoothstep 보간 `ZoomKey.at`). 시간은 **원본 초** — 트림해도 그 순간에 남고 나누기는 양쪽에 복사.
                           export가 segment에서 직접 읽는다(배관 없음). 줌은 채움·색감 뒤·워터마크/자막 앞(`move`), 자막은 훅과 같은 `timed`.
                           릴스도 클립의 자막·줌·클립별 보정을 따른다(2026-10-30, ReelBuilder가 seg에 복사). 훅이 떠 있는 동안 자막은 숨긴다. 속도·비율은 안 따른다
                           9:16 블러 배경의 줌(2026-11-22): 완성 프레임을 키우지 않고 원본에서 자른다 — 컴포지션 띠를 가장 깊은 키만큼(원본 폭까지) 넓게 그리고(`bandScale`)
                           `blurFilled(zoom:)`/`blackFilled(zoom:)`가 층마다 줌을 걸어 한 번만 샘플링한다. 그때는 채움·줌·보정이 `move` 안에서 돌고, 반전은 줌 뒤라 키의 x를 뒤집는다.
                           줌 상한 `maxKeyZoom` 6.5, 편집기는 꽉 채움(`fillZoom`, 16:9→9:16 약 3.2×)의 2배까지 + 꽉 채움에 스냅. 꽉 채울 때 페더를 0으로 줄인다(위아래가 블러로 번졌다)
                           클립별 비율(2026-10-30): `RallySegment.frame`(nil = 경기 것). 렌더 루프·`rerenderClip`·`clips(of:)`가 먼저 읽는다. RenderStamp에는 안 넣는다.
                           편집기 '비율' 도구(경기 설정 / Instagram·Shorts 9:16 / YouTube 16:9), 9:16에서 자막 도구를 쓰면 플랫폼 UI 영역을 어둡게 보여 준다.
                           비율이 섞인 클립은 병합을 거절한다(`merge_mixed_frames`). 플레이어·병합 재생은 세션이 아니라 클립의 비율을 본다
                           편집 2.2(2026-11-19, 전부 무료, 미커밋 시점 기록): **시간 지도**(`TimeMap`, Models.swift) — 슬로모션 구간·정지 프레임(`RallySegment.spans`)·
                           마지막 타구 리플레이(`replay`)·보이스/오디오 파일(`voice`, 세션 폴더 audio/)은 인코딩 **전에** 원본을 컴포지션으로 다시 짠다
                           (`timeMapped` → `export`가 자기 자신을 `clock`과 함께 한 번 더 부른다). 자막·줌·원/화살표(`marks`)는 계속 **원본 초**이고
                           `clock`(출력 초→원본 초)으로 읽는다 — 정지 중에는 원본 시간이 멈추므로 그 순간에 걸린 것들이 정지 내내 보인다.
                           시간 지도가 있으면 속도도 여기서 처리하고 사후 `retime`은 건너뛴다. 릴스는 spans·replay·marks·voice를 따르지 않는다.
                           주의 둘(2026-11-19 Mac 실측): ① 시간을 늘린 컴포지션 트랙의 nominalFrameRate는 평균값이라(24fps 원본이 17로 나왔다)
                           `sourceFPS`로 원본 값을 넘긴다. ② 정지는 "소스 프레임 **하나의 가운데 절반**"을 늘린 것 — 임의 시각에서 한 프레임 길이를 자르면
                           두 프레임에 걸쳐 정지 도중 그림이 바뀐다. 정지 구간에는 리더가 프레임을 한 장만 내보내지만 오버레이가 그 동안 변하지 않아 문제없다.
                           보정: `ClipEdit`에 밝기·대비·채도·색온도(−1…1)·좌우 반전 → `looked()` 하나를 인코더와 미리보기가 같이 쓴다(반전은 워터마크·자막 아래).
                           텍스트: 여러 줄(`\n`, CTLine 줄마다)·등장/퇴장 애니메이션(`Subtitle.anim`, `TextAnim.state` 하나를 양쪽이 쓴다)·이름표·이모지 스티커(자막의 프리셋).
                           오디오: 컴포지션이면 인코더가 모든 오디오 트랙을 읽는다(경기+보이스). 카메라 파일은 여전히 첫 트랙만 — 공간 음향 녹화의 둘째 트랙은 같은 소리다.
                           릴스 디졸브(`ReelInfo.crossfade`, `ClipExporter.crossfaded`): 조각을 두 트랙에 번갈아 놓고 0.4초 겹쳐 **재인코딩**한다. 실패하면 컷 병합으로 떨어진다.
                           사진(`RallySegment.images`, 세션 폴더 images/, 긴 변 1024 PNG): `pictureImage`가 그릴 크기로 바로 디코딩해 마크 아래에 얹는다. 릴스도 따른다(`ReelItem.folder`).
                           배경 지우기는 Vision `VNGenerateForegroundInstanceMaskRequest`(iOS 17) — **시뮬레이터는 "Could not create inference context"로 항상 실패**, Mac에서 같은 코드로 확인했다.
                           자르면 `original`에 원본을 남겨 되돌린다. 파일 정리: 저장할 때 아무 랠리도 안 쓰는 파일을 지우고(`mediaFiles`), 편집기를 열 때도 쓸어 낸다(앱이 편집 중에 죽은 경우).
                           삭제한 랠리의 파일은 남긴다 — 되돌리기가 같은 파일을 쓴다.
                           자동 자막(`Engine/AutoCaptions.swift`): `SFSpeechRecognizer` + `requiresOnDeviceRecognition` — 서버로 절대 안 보낸다(PrivacyView `p_speech_*`).
                           보이스가 있으면 그 파일, 없으면 클립 구간의 경기 소리를 임시 m4a로 뽑아 인식한다. 줄 나누기는 `AutoCaptions.lines`(Debug `selfCheck`).
                           시뮬레이터에는 기기 내 음성 모델이 없어 kAFAssistantErrorDomain 1101 → "이 언어는 안 됨"으로 끝난다. **실제 인식은 실기기에서만 확인 가능**(2026-11-19 미확인).
                           iOS 권한 창 본문은 시스템 문구라 "음성이 Apple로 전송된다"고 나온다 — 우리 코드는 기기 내 인식만 쓴다. 심사 메모에 적을 것.
                           엔진만 Mac에서 돌려 보려면 Tools/validate.sh와 같은 파일 목록에 main.swift 하나를 붙여 swiftc로 빌드하면 된다(이번에 그렇게 검증했다).
    Stabilizer.swift       Vision 영상 정합으로 카메라 흔들림 보정. **연결 안 함** — 가진 녹화가 전부 고정 거치라
                           랠리 안 프레임 간 이동이 0이었다. 핸드헬드 영상이 생기면 그때 붙일 것(파일 주석 참고)
                           워터마크(무료)는 Bebas 대문자 + 얇은 검정 외곽선. 흰 글자만으로는 밝은 하늘에서 사라진다
                           크롭은 `transform(window:)` 하나로 통일 — 소스의 사각 영역을 출력 프레임에 매핑
                           `reframed(...)`: 추적 박스가 있으면 피사체에 맞춰 축소·이동(최대 2배 줌), 없으면 기존 전체높이 창
                           세로(9:16·4:5) 출력에 스마트 크롭을 안 쓰면 `blurFilled`: 원본 전체를 폭에 맞춰 가운데 두고
                           위아래는 같은 프레임을 1/4 크기로 블러·25% 어둡게 깔아 채운다(2026-10-11). 중앙 크롭은 선수가
                           가장자리에서 잘리고 화면 절반이 하늘이라 그대로 올릴 수 없었다. Mac 18초 1080p 2.84→2.89초, 기기 미측정
    ReelBuilder.swift      여러 랠리를 하나의 세로 릴스로 (길이캡: reels 90s/shorts 60s/tiktok 180s — UI는 reels 고정)
                           배경 음악은 2026-10-28에 넣었다가 뺐다(인스타가 라이선스 없는 음원을 음소거·노출 축소). 되살리려면 fdf656d의 `addMusic`
                           ReelPace: full/impact(마지막 6초)/hook(위닝샷 0.8초 + 전체, 티저는 마지막 타구에서 끝)
                           릴스의 랠리는 `RallySegment.playTrimmed`로 첫 타구 0.5초 전~마지막 타구 1.5초 뒤만 쓴다(타구 2개 미만은 그대로).
                           클립 원본은 자르지 않는다. 사이드카 `sources`에는 실제로 쓴 구간을 적어 자막만 다시 만들기가 같은 릴스를 낸다
    FrameSequence.swift    AVAssetReader 순차 디코드 (2.1ms/프레임, 시크는 45ms). PlayerTracker 전용
                           축소는 renderSize만으로 안 된다 — 레이어 transform에 배율을 곱해야 한다. 빠뜨리면 4K 프레임의
                           좌상단 1280×720(하늘·나무)만 넘어와 추적 전체가 엉뚱한 화면에서 돈다(2026-09-15 수정, 가까운 선수 유지율 89.8→97.7%)
    PersonDetector.swift   RF-DETR Nano(Apache-2.0, 6bit 20MB) 사람 검출. PlayerTracker 2단계 재획득용이지만 `useDetector = false`
                           이득이 작아(97.7→98.4%) 모델을 번들에서 뺐다. 다시 만들기: ios/Tools/rfdetr/make_model.py
                           켤 때는 모델을 Ribatto/Engine/에 넣고 LicensesView에 Apache-2.0 고지를 추가할 것
                           SmartCrop은 의도적으로 시크 유지 — 파일 주석 참고
    HighlightMerger.swift  무재인코딩 병합 우선. 클립 병합·릴스가 쓴다
                           (세션 전체 "하이라이트 합본"은 2026-09-15 삭제 — 릴스와 역할이 겹쳤다. 옛 highlight.mp4는 load가 지운다)
                           2.0(2026-11-17): "랠리만 이어 보기"(`mergeAllRallies` → rallies.mp4, **무료**)가 세션 화면의 주 버튼, 30초 릴스는 보조.
                           완성 클립을 경기 순서로 무재인코딩 병합한다(무료는 720p+워터마크 그대로). 비율이 다른 클립은 다수 비율만 남긴다.
                           병합기가 클립별 시작 시각을 돌려주고 재생기(`ZoomableVideo(marks:)`)가 이전·다음 랠리와 "랠리 N / M"을 보여 준다.
                           렌더 중에 원본으로 바로 보여 주는 안은 접었다 — 4K 원본 디코딩이 인코더와 메모리를 다툰다(히어로와 같은 이유)
                           근거: 사용자가 직접 요청한 것은 "죽은 시간 뺀 전체 경기"였고 SNS 릴스 요청은 찾지 못했다(메모리 growth-diagnosis)
    VideoProbe.swift       메타데이터 + 포스터
  Store/
    Challenges.swift       도전 탭 로직(2.1, 2026-11-18): 내 기록에서 뽑는 이번 달 도전 3~4개 — 경기 수(지난달만큼, 2~8) · 긴 랠리(지난달 개수만큼, 5개 단위 5~50 —
                           고정 5개는 첫 경기에 끝났다. 기준은 과거 랠리 길이 상위 25%, 5초 단위 10~40초, 기록 20개 미만이면 15초) · 최장 랠리 넘기(이전 기록이 있을 때만) ·
                           랠리 시간(지난달 분, 10~120분). 저장하는 것이 없다 — 지난 달 결과도 같은 함수를 그 달에 돌린 값이다.
                           타구 수는 쓰지 않는다(옆 코트 소리로 틀린다). 시즌 탭과 같은 모집단: `playedAt`, 60초 넘는 구간 제외.
                           연속 기록·"놓쳤어요" 없음. 지난 달 목록은 하나라도 달성한 달만 보인다("0 / 3"은 꾸중이다).
                           Debug 실행마다 `selfCheck()` 단언. 접은 안("다음 경기" 일정·알림 탭)은 ios/PLAN_2.1_NEXT_TAB.md, 채택 근거는 ios/PLAN_2.1_CHALLENGES_TAB.md
    SessionStore.swift     세션 영속화 + 처리 파이프라인 (process → render). 모든 상태의 소유자
                           클립이 이미 있으면 재렌더는 clips.staging에 만들고 전부 끝난 뒤에 바꿔치기한다(`swapInStaged`).
                           감지 결과도 그때 함께 기록된다 — 중간에 실패하면 옛 클립과 옛 랠리가 그대로 남는다
                           storage(of:)/clearClipFiles: 세션별 용량과 "클립 파일만 비우기"(기록은 남는다)
    ProPass.swift          isPro 판정 = 구매(`owned`) || 패스 대기 중 || Debug `debugPro`. 2026-11-19부터 **광고 1편 = 작업 1번**(하루 3번):
                           grant()가 패스를 세우고(쓰지 않으면 24시간 뒤 소멸), 작업이 시작될 때 consume()이 가져간다.
                           작업 = 경기 렌더·릴스(`SessionStore.onProJob`, `let pro = isPro` 바로 다음) · 일괄 저장(2개 이상) · 병합.
                           클립 하나를 고쳐 다시 만들기는 경기가 만들어진 등급을 따르므로 패스를 쓰지 않는다. 하루 3번은 **받은** 횟수로 센다
    PurchaseManager.swift  StoreKit 2. 월간·연간(구독 그룹 "Ribatto Pro")·평생(비소모성) — `com.ribatto.pro.monthly/yearly/lifetime`.
                           셋 중 하나라도 있으면 `owned`. 마지막 답을 캐시(`rc_entitled`)해 오프라인 실행에서 결제자를 강등하지 않는다.
                           광고 SDK 시작 전에 `waitUntilResolved()`(최대 4초) — 재설치한 결제자에게 동의 창·ATT가 뜨지 않게.
                           `pro-iap-snapshot` 태그의 옛 단일 구매 코드를 줄여 되살린 것. 로컬 테스트는 `ios/Ribatto.storekit`(스킴에 연결, Xcode 실행에서만 적용)
    AdsManager.swift       AdMob(SPM 12.x). 무료 등급의 배너 + 전면광고(3분 간격). 전면은 완료 직후가 아니라 "빚"으로 미룬다:
                           렌더·릴스가 끝나면 `markInterstitialDue()`, 사용자가 결과를 보고 시트를 닫을 때 `showPendingInterstitial()`.
                           10분 만료·패스 시작 시 해제·다음 런루프에 세로일 때만(2026-10-11). 결과(클립·병합·릴스) 시트를 닫을 때만 띄운다 —
                           설정·캡션·패스 시트를 닫자마자 뜨면 AdMob이 말하는 "예상치 못한 전면광고"다(2026-10-12)
                           배너는 하나(`banner`)를 세 탭이 나눠 쓴다. 슬롯은 `bannerLoaded`(광고가 **실제로 실림**) 뒤에만 열린다 —
                           SDK 시작 시점에 높이를 예약하면 no-fill 동안 탭 바 밑에 빈 띠가 남는다(2026-09-23 TestFlight에서 확인)
                           `.adBanner()`는 각 탭의 **NavigationStack 안쪽** 루트 VStack에 단다(+ 푸시되는 SessionDetailView에도).
                           NavigationStack 바깥이나 TabView에 달면 안쪽 스크롤뷰까지 인셋이 닿지 않아 광고가 목록 마지막
                           63pt를 **덮고** 고정 선택 바를 잘라 먹는다(2026-09-23 실측). 고정 바의 하단 여백은 8pt다 —
                           safeAreaInset은 탭 바 안전영역을 이미 받으므로 62pt를 또 주면 두 번 띄운다
                           `AdBannerHost`가 창에 들어온 컨테이너로 뷰를 옮긴다(선택 안 된 탭은 창에서 빠진다)
                           로드 실패는 30초→5분 백오프로 재요청. 한 번이라도 실린 뒤의 갱신 실패로는 슬롯을 닫지 않는다(`bannerFilled`) —
                           닫으면 보던 화면이 63pt 튄다. 패스가 시작되면 `banner`를 **해제**한다. 창 없는 뷰가 계속 갱신되면
                           아무도 못 본 노출이 잡힌다(무효 트래픽)
                           `refreshShowing()`이 showing 전이를 한 곳에서 처리한다 — false→true면 배너·전면을 다시 요청하고,
                           true→false면 배너를 버린다. 로드 호출을 refreshShowing보다 **먼저** 두면 showing이 낡아 전부 조용히 반환한다
                           + 리워드 영상(ProPassView의 "광고 보기") → ProPass.grant()로 1시간 Pro 패스
                           동의 → ATT 프롬프트 → SDK 시작 순서. 온보딩이 끝난 뒤에만 시작한다
                           `started`는 SDK가 **실제로 올라간 뒤에만** 켠다(진행 중 중복 방지는 `starting`). 동의 관문 앞에서 켜면
                           첫 실행 때 동의 조회가 한 번 실패하는 것만으로 배너·전면·리워드가 모두 죽고, 리워드가 유일한 Pro 입구라
                           강제 종료 전까지 복구가 없다. 포그라운드 복귀 때 `retryIfNeverStarted()`로 다시 시도한다
                           전면광고는 `interstitial`이 비면 그 자리에서 다시 불러온다. 첫 로드 실패로 세션 내내 전면이 사라졌었다
                           단위 ID는 `Unit.Test`(구글 공개 테스트)와 `Unit.Live`(실제)로 나뉘고, **런타임에** 고른다(`distribution`).
                           App Store 설치만 Live를 쓴다. TestFlight·Xcode 설치·Ad-hoc은 전부 Test로 떨어진다.
                           `#if DEBUG`만 봐서는 안 된다 — TestFlight도 Release 빌드라 실제 단위를 요청하게 되고,
                           AdMob은 미게시 앱에 광고를 주지 않아 아무것도 안 뜬다(2026-09-26 확인). 게시된 뒤에는 더 나쁘다:
                           개발자가 테스트하며 누른 광고가 무효 트래픽으로 잡혀 계정이 정지될 수 있다.
                           판별: 시뮬레이터·DEBUG → debug · `embedded.mobileprovision` 있으면 → debug ·
                           영수증이 `sandboxReceipt`면 → testflight · 그 외 → appstore.
                           FC Scope(`/Volumes/PortableSSD/workspace/fcscope-app/FCScope/Core/Config.swift`)가 같은 계정에서 쓰는 방식을 가져왔다.
                           개발 설치(debug)에서만 패스 화면에 주황색 "TEST ADS — debug install"이 뜬다. TestFlight에서는 숨긴다 —
                           심사 설치도 sandboxReceipt라 심사자에게 디버그 문구가 보였을 것이다(2026-09-28). 심사자는 구글 테스트 광고로 패스를 연다
                           앱 ID는 빌드 설정 GAD_APPLICATION_ID(Debug=구글 테스트 ID, Release=실제 ID, 2026-09-22 아카이브에서 확인)
                           단위 ID는 Unit(Debug만 테스트값)
                           `configured`가 false면 SDK를 아예 시작하지 않는다 — Release에 ID를 안 넣으면 광고 없이 나가고 크래시는 없다
  Views/                   IntroView(2026-10-28 재작성, 약 1.6초·탭하면 건너뜀): 브랜드 바탕(#091100) 위에 마크(`AppMark`, 아이콘에서 뽑은 투명 공+호)가
                           튀어나오고 → 공이 맞는 순간 rigid 햅틱과 소리 링 3개 → "RIBATTO" 워드마크 → 페이드. Reduce Motion이면 정지 화면+페이드.
                           시작 화면(UILaunchScreen)은 색만 둔다 — 이미지는 시스템 스냅샷 캐시 때문에 비어 보였다.
                           광고 시작은 `.task(id: onboarded && !showIntro)` + 앱 .active 대기 — 동의·ATT가 인트로 위에 뜨지 않게
                           OnboardingView: 1페이지(설명 + 종목 칩 + 시작하기)
                           SessionDetailView(위에서부터 전체 폭 히어로(베스트 랠리 무음 루프 + 큰 길이 숫자) → "30초 하이라이트 릴스"(유일한 주 버튼) → 요약(일반 텍스트) → 클립 격자.
                           설정은 ⋯ → 설정 시트에서만. 히어로는 완성 클립만 재생하고 없으면 포스터 — 렌더 중 원본(4K)을 같이 디코딩하면
                           인코더와 메모리를 다툰다(-11819 계열). iCloud 원본도 끌어오지 않는다)
                           ReelSheet(편집 패널의 랠리 행 버튼이 클립 편집기(TrimSheet)를 연다 — 닫으면 바뀐 게 있을 때 릴스를 다시 만든다. 색감 카드는 없앴다(클립에서 정한다).
                           열자마자 만들고 결과 화면에 착지: 인스타·저장·공유·편집. 버튼 경로는 30초 예산·랠리당 15초 상한·
                           최고 랠리 먼저·hook. 다시 만들기는 성공한 뒤에만 이 시트가 만든 이전 릴스를 지운다) · ClipViews
                           TrimSheet = 클립 편집기(2026-10-30, Instagram Edits 구성, 전체 화면 `fullScreenCover`). Views/Editor/:
                           EditorModel(초안 `EditDraft` + 되돌리기 50단계, 제스처가 **끝날 때** `checkpoint`) · EditorPreview(출력 모양 그대로:
                           컴포지션 핸들러가 블러/검정 채움→`graded`→`zoomed`, 워터마크·자막은 `ClipExporter.captionImage/watermarkImage` 픽셀을 겹침,
                           자막 끌기·핀치, 줌 도구일 땐 핀치·끌기가 재생 위치 키프레임을 만든다) · EditorTimeline(가운데 고정 재생헤드, 끌어 스크럽·핀치 배율,
                           자막 막대·키프레임 마름모·트림 핸들·타구 눈금) · EditorPanels(도구별 패널, VoiceOver용 스테퍼·목록 포함).
                           완료는 `trimClip` 한 번, 나누기는 확인 후 `splitRally`. 추적 크롭(Pass)은 미리보기에서 가운데 크롭 근사.
                           2.2: 맨 앞 도구 '연출'(펀치인 줌·슬로모션·정지+스포트라이트·리플레이 — 재생 위치에서 가장 가까운 타구에 들어간다, `EditorModel.anchor`).
                           미리보기는 원본을 그대로 재생하면서 `tick`이 시간 지도를 흉내 낸다(구간별 rate, 정지는 일시정지, 리플레이는 되감아 0.5×).
                           타임라인에 효과 줄(`fxTrack`)이 효과가 생기면 나타난다. 자막 도구는 목록(자막·이름표·스티커)으로 열린다 — 누르자마자 자막을 만들면 나머지 둘이 숨는다.
                           "모든 클립에 적용"은 저장 안 한 트림·자막을 먼저 저장한 뒤 적용한다(예전엔 닫히면서 버렸다). 녹음한 파일은 편집기를 나갈 때 클립이 안 쓴 것만 지운다.
                           TrimmerBar/PryntTrimmerView는 더는 쓰이지 않는다 · TargetPlayerSheet(추적 대상 선택)
                           LibraryView(헤더는 + 메뉴(사진·파일·촬영)와 톱니(AppSettingsView: 언어·개인정보·라이선스·광고 동의)뿐.
                           선택은 세션 카드 길게 누르기. 검색·종목 칩은 세션 8개 이상일 때만)
                           AnalysisStrip(감지 중 포스터·파형·진행·남은 시간, 감지 후 랠리 구간 표시. 상태는 Store/AnalysisFeed — 비영속·세션별)
                           StatsView · CaptionEditorView · ProPassView(Pro 안내 + 리워드 광고 버튼) 등
                           SortMenu.swift: ClipSort(3종: 베스트·시간·즐겨찾기, 2026-10-11에 8종에서 줄임) + 정렬 메뉴
                           60초 넘는 구간은 `RallySegment.looksMerged`(여러 랠리가 붙은 것) — "긴 구간" 배지, 히어로·베스트·30초 릴스 후보에서 제외(전부 길면 예외)
                           AddRallySheet(놓친 랠리 수동 추가) · PrivacyView(앱 내 개인정보 설명 — 코드 동작과 항상 일치시킬 것)
                           ReelsView: 완성된 릴스 보관함. 파일은 sessions/reels/ 에 id.mp4 + id.jpg + id.json(ReelInfo)
                           ChallengesView(도전 탭): 요약("1 / 3 달성 · N일 남음") → 도전 행(진행 막대는 `court`, 달성은 흰 체크) → 하이라이트 버튼 → 지난 달.
                           행을 누르면 그 숫자를 만든 랠리만 HighlightsView로 재생한다(랠리가 없는 행은 `allowsHitTesting(false)` — `.disabled`는 카드를 통째로 흐리게 한다)
                           HighlightsView(전체 화면 cover): 완성 클립을 한 화면에 하나씩 넘겨 보는 피드. 안 본 랠리 먼저(`rc_hl_seen`), 무음 반복·탭하면 소리(`rc_hl_muted`).
                           플레이어 하나를 보이는 쪽으로 옮긴다. 원본은 재생하지 않는다(히어로와 같은 이유). 페이지는 하단 안전영역까지 채운다 — 안 채우면 다음 장 윗부분이 비친다.
                           "경기" 버튼은 피드를 닫고 도전 탭의 스택에 세션을 민다. cover 안에서 SessionDetailView를 밀면 그 배너 슬롯이 공용 배너를 가져가고,
                           cover가 닫혀도 아래 탭 슬롯은 창을 떠난 적이 없어 되찾지 못한다(빈 띠가 남는다, 2026-11-18 시뮬레이터)
                           OrientationGate.swift: 세로 고정 + 재생 화면만 가로 허용
```

