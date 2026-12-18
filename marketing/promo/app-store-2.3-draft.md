# Ribatto — App Store listing draft (2.3)

초안이다. `marketing/app-store-copy.md`(2.2 실사용 문구)는 건드리지 않았다. 확정되면 그 파일에 옮긴다.
글자 수는 Python `len()`(유니코드 문자) 기준이다. 근거는 `marketing/promo/FACTS.md` 하나만 썼다.

---

## 1. 무엇이 바뀌고 왜 (요약)

- **빠진 기능을 문구에서 모두 지운다.** 도전 탭·하이라이트 피드·앱 안 촬영·타구 수 통계가 없어졌는데, 2.2 문구는 9개 언어 모두 "Challenges" 단락, "랠리당 타구 수", "앱에서 바로 찍어도", "타구 수로 순위" 를 말하고 있다. 없는 기능을 설명하면 심사 2.3.1/2.3.2 사유이고, 타구 수는 오너 규칙 P14(옆 코트 소리로 틀릴 수 있음)에 걸린다.
- **새로 앞에 세울 것 세 가지.** ① 감지가 끝나는 즉시 '랠리만 이어 보기'가 재생된다(클립 저장을 기다리지 않음). ② 무료 AI 경기 요약(iOS 26+, 애플 온디바이스 모델). ③ 계정·삼각대 없이, 이미 찍어 둔 영상 그대로.
- **설명은 전환용이다.** 검색 순위는 병목이 아니고(KR "테니스 하이라이트" 1위, US "tennis highlights" 7위인데 사용자가 없다) iOS는 설명을 색인하지 않는다. 그래서 첫 3줄에 "무엇을 해 주나 + 진입 장벽 없음"을 몰고, 편집기 설명은 뒤로 줄였다.
- **이름·키워드는 그대로, 부제만 EN/KO에서 바꾼다.** 부제는 검색 결과에 이름 바로 밑에 보이는 유일한 문장이라 전환에 직접 영향을 준다. "Rally Clips"보다 사용자가 실제로 원한 일("죽은 시간 뺀 경기 전체")을 말하게 했다. 나머지 7개 언어는 이름·부제·키워드 유지(아래 3절 사유).
- **"무료" 단어 주의.** FACTS는 가격 단어를 이름·부제·키워드·설명에 쓰지 말라고 적었지만, 이미 승인된 2.2 설명·프로모션 문구는 "Free/무료"를 쓰고 있다. 이 초안은 이름·부제·키워드에서는 빼고, 설명·프로모션·새로운 기능에서는 2.2와 같은 수준으로만 남겼다. 설명에서도 빼고 싶으면 해당 문장의 "free/무료" 한 단어만 지우면 된다(문장은 그대로 성립하게 썼다).

---

## 2. English (primary)

**App Name** (max 30) — 26 chars — 변경 없음
```
Ribatto: Tennis Highlights
```

**Subtitle** (max 30) — 30 chars — 변경
```
Just the Rallies, No Dead Time
```
이전: `Rally Clips + Pickleball/Padel`. 사용자가 실제로 원한 일을 검색 결과 둘째 줄에 둔다. pickleball·padel은 키워드로 옮겨 색인은 유지한다(Apple은 이름·부제·키워드를 합쳐 조합하므로 "pickleball highlights" 조합은 그대로 생긴다).

**Keywords** (max 100) — 97 chars
```
pickleball,padel,badminton,video,editor,reel,clips,cut,point,match,slow,motion,zoom,caption,recap
```
이름·부제 단어(tennis, highlights, just, the, rallies, no, dead, time)는 넣지 않았다. 2.2에서 빠진 것: trim, racquet, racket, court, shot(자리 확보, `shot`은 타구 수 연상도 피함). 새로 넣은 것: pickleball, padel(부제에서 이동), clips(부제에서 이동), recap(AI 요약). 가능한 조합: "tennis recap", "pickleball highlights", "padel video", "tennis video editor", "slow motion tennis", "rally cut".

**Promotional text** (max 170) — 157 chars
```
New: Just the rallies starts playing the moment detection ends. Your whole match, dead time cut. Plus a free AI match recap on iOS 26. No account, no tripod.
```

**Description** (max 4000) — 3075 chars
```
90 minutes filmed. Only the rallies kept.
No account. No tripod. Works on the video you already have.

Ribatto listens for the sound of the strike, finds every rally and cuts out the walking, the ball fetching and the changeovers. The moment detection ends, "Just the rallies" starts playing: your whole match back to back, point after point, while the clips are still being made. When they are done, send it to your partner or coach. Built for tennis. Pickleball, padel and badminton work too.

AI MATCH RECAP
On iOS 26 with Apple Intelligence, Apple's on-device model writes a two-sentence recap of your match and adds it to what you share. It is free, and it is written on your iPhone.

NO RIG, NO SETUP
Detection works from sound, not from a camera angle, so the phone does not have to see the whole court. Prop it on a bag, a fence or a bench. Import from Photos or Files, several matches at once. Tuned on outdoor tennis; it does best where the strike sounds clearly.

ONE TAP, ONE REEL
Tap once for a 30-second vertical highlight reel: best rally first, a hook caption up front, ready for any short-video app.

YOUR MONTH IN 30 SECONDS
Turn a month of matches into one 30-second reel of its best rallies.

A REAL CLIP EDITOR
Every clip opens in a full editor:
• Timeline under a fixed playhead. Trim and split in place.
• Text anywhere, with color, font, style and timing.
• Zoom and pan keyframes, slow motion from 0.5×, freeze frame and a slow replay of the last shot.
• Record a voiceover, color looks, game sound full / low / off.
• Undo and redo. The preview is exactly what you export.

EVERY FORMAT
Export each rally vertical 9:16, 4:5 for the feed, or landscape 16:9. Auto captions fill in the rank, court and date.

YOUR SEASON
Matches, rallies, your longest rally and the courts you played, month by month. If you want, one reminder the evening after match day. Nothing else.

IT ALL RUNS ON YOUR IPHONE
No account. No sign-up. No Ribatto servers. Your video and its audio never leave the phone, and detection works offline at the court. About your match, the only thing that ever leaves is a coordinate sent to Apple to name a court, and only if your video carries GPS. The free version shows ads from Google AdMob, described in the privacy policy. No ads before your first result.

FREE, WITH PRO WHEN YOU WANT IT
Ribatto is free and supported by ads, and every editing tool is free. Pro adds no ads, source quality (4K landscape, 1080p vertical), no watermark, smart vertical crop that follows the rally, follow-one-player tracking, batch save and merge. Try it first: one short ad opens Pro for your next render, reel, batch save or merge, up to three times a day. What you make keeps its quality.

Pro comes monthly, yearly or as a one-time lifetime purchase. Subscriptions renew automatically unless cancelled at least 24 hours before the end of the current period, and can be managed or cancelled in your Apple Account settings. Terms of Use: https://www.apple.com/legal/internet-services/itunes/dev/stdeula/

Free: unlimited imports, 720p, watermark.
```
2.2 대비 삭제: "film inside the app", "Rallies are ranked by shots…", "shot count", BEAT YOUR LAST MONTH 단락 전체, "shots per rally". 편집기 단락은 7줄→5줄로 줄이고 아래로 내렸다. 수평 맞추기는 개발 중이라 넣지 않았다.

**What's New (2.3)** — 567 chars
```
Straight to the rallies.

- "Just the rallies" now plays the moment detection ends, while the clips are still being made.
- AI match recap (iOS 26 with Apple Intelligence): two sentences about your match, written on your iPhone and added to what you share. Free.
- Your month in 30 seconds: one reel from the month's best rallies.
- An optional reminder the evening after match day.
- No ads and no tracking prompt before your first result.
- Simpler: Challenges, the highlights feed, in-app recording and shot-count stats are gone. Import the video you already have.
```

---

## 2-1. 한국어

**앱 이름** (30자) — 21 chars — 변경 없음
```
Ribatto: 테니스 영상 하이라이트
```

**부제** (30자) — 18 chars — 변경
```
랠리만 이어 보기, 피클볼·파델도
```
이전: `랠리 자동 편집, 피클볼·파델도 지원`. 앱 안 버튼 이름 그대로("랠리만 이어 보기")를 부제에 걸어, 스토어에서 본 말이 첫 결과 화면에 그대로 나오게 한다. 피클볼·파델은 유지.

**키워드** (100자) — 100 chars
```
슬로모션,자막,줌,자르기,컷,클립,숏폼,세로영상,동호회,레슨,경기,코트,라켓,스포츠,기록,영상편집,자동편집,요약,피클볼영상,배드민턴영상,파델영상,베스트,명장면,리플레이,테린이,연습
```
2.2에서 `자동편집`(부제에서 '자동·편집'이 빠져 키워드로 이동), `요약`(AI 경기 요약)을 더했다. 이름·부제 단어(테니스, 영상, 하이라이트, 랠리만, 이어, 보기, 피클볼, 파델)는 단독으로 넣지 않았다. 100자를 넘으면 `연습`부터 뺀다.

**프로모션 문구** (170자) — 105 chars
```
새 기능: 감지가 끝나는 순간 '랠리만 이어 보기'가 바로 재생됩니다. 쉬는 시간을 뺀 경기 전체를 기다림 없이. iOS 26에서는 AI 경기 요약도 무료. 계정도 삼각대도 필요 없습니다.
```

**설명** (4000자) — 1780 chars
```
90분 경기, 랠리만 남겼습니다.
계정도 삼각대도 필요 없고, 이미 찍어 둔 영상 그대로 됩니다.

Ribatto가 타구음을 듣고 랠리를 모두 찾아, 공 줍고 걸어가고 코트를 바꾸는 시간을 잘라냅니다. 감지가 끝나는 순간 '랠리만 이어 보기'가 바로 재생됩니다. 클립이 만들어지는 동안에도 경기 전체를 랠리만 이어서, 포인트에서 포인트로 볼 수 있습니다. 다 만들어지면 파트너나 코치에게 그대로 보내세요. 테니스에 맞춰 만들었고, 피클볼·파델·배드민턴도 됩니다.

AI 경기 요약
iOS 26 이상, Apple Intelligence를 쓰는 iPhone에서는 애플의 온디바이스 모델이 경기를 두 문장으로 정리해 공유 문구에 넣어 줍니다. 무료이고, 아이폰 안에서 만들어집니다.

거치대도 세팅도 필요 없습니다
영상이 아니라 소리로 찾기 때문에 카메라 각도를 맞출 필요가 없고, 코트 전체가 화면에 들어오지 않아도 됩니다. 가방 위, 펜스, 벤치 어디든 세워 두세요. 사진 앱이나 파일에서 여러 경기를 한 번에 가져올 수 있습니다. 실외 테니스를 기준으로 맞췄고, 타구음이 또렷하게 들리는 곳에서 가장 정확합니다.

탭 한 번, 릴스 한 편
한 번 누르면 30초 세로 하이라이트가 나옵니다. 베스트 랠리가 맨 앞, 첫 화면에 훅 자막. 어떤 숏폼 앱에도 바로 올릴 수 있습니다.

한 달을 30초로
그 달 경기들의 베스트 랠리로 30초 릴스 한 편을 만듭니다.

제대로 된 클립 편집기
모든 클립이 편집기에서 열립니다.
• 가운데 고정 재생헤드 아래 타임라인. 그 자리에서 자르고 나눕니다.
• 원하는 자리에 자막. 색·글꼴·스타일·나올 순간까지.
• 줌·이동 키프레임, 0.5× 슬로모션, 정지 화면, 마지막 타구 슬로 리플레이.
• 목소리 녹음, 색감 프리셋, 경기 소리(원래대로/작게/끄기).
• 되돌리기·다시 하기. 미리보기가 그대로 내보내집니다.

모든 화면비
랠리마다 세로 9:16, 피드용 4:5, 가로 16:9로 내보냅니다. 자막에는 순위·코트·날짜가 알아서 채워집니다.

시즌 기록
경기 수, 랠리 수, 최장 랠리, 다녀온 코트가 달마다 쌓입니다. 원하면 경기 다음 날 저녁에 한 번만 알려 드립니다. 다른 알림은 없습니다.

전부 아이폰에서 처리됩니다
계정도 가입도 없고, Ribatto 서버도 없습니다. 영상과 소리는 폰을 벗어나지 않고, 감지는 코트에서 오프라인으로도 동작합니다. 경기에 관해 밖으로 나가는 것은 코트 이름을 붙일 때 애플에 보내는 좌표뿐이며, 그것도 영상에 GPS 정보가 있을 때만입니다. 무료 버전에는 Google AdMob 광고가 표시되며, 자세한 내용은 개인정보 처리방침에 있습니다. 첫 결과가 나오기 전에는 광고가 없습니다.

무료, Pro는 필요할 때만
Ribatto는 광고로 운영되는 무료 앱이고, 편집 기능은 전부 무료입니다. Pro는 광고 없음, 원본 화질(가로 4K, 세로 1080p), 워터마크 없음, 랠리를 따라가는 스마트 세로 크롭, 선수 추적, 일괄 저장과 병합을 더합니다. 먼저 써 보세요. 짧은 광고 한 편이면 다음 렌더·릴스·일괄 저장·병합 한 번에 Pro가 열립니다(하루 3번까지). 그렇게 만든 영상은 화질이 그대로 남습니다.

Pro는 월간, 연간, 평생(한 번 결제) 중에서 고를 수 있습니다. 구독은 현재 기간이 끝나기 24시간 전까지 해지하지 않으면 자동으로 갱신되며, Apple 계정 설정에서 관리하거나 해지할 수 있습니다. 이용약관: https://www.apple.com/legal/internet-services/itunes/dev/stdeula/

무료: 가져오기 무제한, 720p, 워터마크.
```

**새로운 기능 (2.3)** — 321 chars
```
경기 끝, 바로 랠리만.

- 감지가 끝나는 순간 '랠리만 이어 보기'가 재생돼요. 클립이 다 만들어질 때까지 기다리지 않아도 돼요.
- AI 경기 요약(iOS 26, Apple Intelligence): 경기를 두 문장으로 정리해 공유 문구에 넣어 줘요. 아이폰 안에서 만들고, 무료예요.
- 한 달을 30초로: 그 달 베스트 랠리로 릴스 한 편.
- 경기 다음 날 저녁 알림(원할 때만).
- 첫 결과가 나오기 전에는 광고도 추적 동의 창도 없어요.
- 더 단순하게: 도전 탭, 하이라이트 피드, 앱 안 촬영, 타구 수 통계를 뺐어요. 찍어 둔 영상을 그대로 가져오세요.
```

---

## 3. 나머지 7개 언어 — 고칠 줄과 바꿀 문구

공통 원칙
- **이름·부제·키워드는 7개 언어 모두 그대로 둔다.** 빠진 기능을 가리키는 단어가 없고(타구 수·도전·촬영 관련 단어 없음), 순위가 병목이 아니라 바꿔서 얻을 게 적다. 부제 변경은 EN/KO 결과를 보고 나서 한다.
- 각 언어마다 바꿀 곳은 같은 8군데다: (a) 프로모션 문구 전체, (b) 본문 첫 단락의 '랠리만' 문장, (c) 릴스 단락의 순위 문장 삭제, (d) "앱에서 촬영" 문장, (e) 자막 단락의 타구 수, (f) 도전 단락 → AI 요약 + 월간 30초, (g) 시즌 단락, (h) What's New 2.3 신규.
- 2.1 What's New 블록은 기록용이라 그대로 둬도 업로드되지 않는다.
- 아래 "현재"는 `app-store-copy.md`의 해당 줄을 그대로 옮긴 것이다(찾기용).

### 日本語 (ja)

(a) Promotional text — 교체
```
新機能：検出が終わった瞬間に「ラリーだけ通して見る」が再生。待ち時間を抜いた試合全体を、すぐ見返せます。iOS 26ではAI試合まとめも無料。アカウントも三脚も不要。
```

(b) 현재: `「ラリーだけ通して見る」をタップすると、試合全体をラリーだけでつなげて見られ、ポイントからポイントへ飛ばせて、パートナーやコーチにそのまま送れます。テニス向けに作り、ピックルボールとパデルにも対応。`
```
検出が終わるとすぐ「ラリーだけ通して見る」が再生でき、クリップの書き出しを待たずに試合全体をラリーだけで見返せます。ポイントからポイントへ飛ばせて、書き出し後はパートナーやコーチにそのまま送れます。テニス向けに作り、ピックルボール・パデル・バドミントンにも対応。
```

(c) 삭제: `ラリーは打数・長さ・歓声で順位づけされ、いちばんのポイントから始まります。`

(d) 현재: `手持ちの動画を取り込んでも、アプリで撮影してもOK。` →
```
写真アプリやファイルから、撮ってある動画を何本でもまとめて取り込めます。
```
같은 단락의 `、競技ごとの設定もあります` 도 지운다(종목은 "함께 됨" 수준이므로 설정을 내세우지 않음).

(e) 현재: `検出した内容から字幕が埋まります — 打数、順位、コート、日付。` →
```
検出した内容から字幕が埋まります — 順位、コート、日付。
```

(f) `先月の自分を超える` 단락(제목+본문) 전체 → 
```
AI試合まとめ
iOS 26以降、Apple Intelligence対応のiPhoneでは、Appleのオンデバイスモデルが試合を2文でまとめ、シェアする文面に自動で入れます。無料で、iPhoneの中で作られます。

1か月を30秒に
その月の試合のベストラリーから、30秒のリールを1本作れます。
```
위치: AI 단락은 첫 단락 바로 다음(EN 구조와 같게)으로 올리는 것을 권장.

(g) 현재: `ラリー数、コート、最長ポイント、ラリーあたりの打数を月ごとに。` →
```
試合数、ラリー数、最長ラリー、行ったコートを月ごとに。試合の翌日の夜に一度だけ届くお知らせも選べます。
```

(h) What's New (2.3) — 296 chars
```
試合のあと、すぐラリーだけ。

- 検出が終わった瞬間に「ラリーだけ通して見る」が再生できます。クリップの書き出しを待つ必要はありません。
- AI試合まとめ（iOS 26・Apple Intelligence）：試合を2文にまとめ、シェアする文面に入れます。iPhoneの中で作成、無料。
- 1か月を30秒に：その月のベストラリーでリールを1本。
- 試合の翌日の夜に届くお知らせ（任意）。
- 最初の結果が出るまで、広告もトラッキングの確認も出ません。
- シンプルに：チャレンジ、ハイライトフィード、アプリ内撮影、打数の統計をなくしました。撮ってある動画をそのまま取り込んでください。
```

### Español (es)

(a) Promotional text — 교체 (168 chars)
```
Nuevo: Solo los puntos empieza al terminar la detección. Tu partido entero sin tiempos muertos, sin esperar. Y en iOS 26, un resumen IA gratis. Sin cuenta, sin trípode.
```

(b) 현재: `Toca «Solo los puntos» para ver el partido entero seguido, saltar de punto en punto y enviárselo a tu pareja o a tu entrenador. Pensado para el tenis; también funciona con pádel y pickleball.` →
```
En cuanto termina la detección, «Solo los puntos» empieza a reproducirse: el partido entero seguido, de punto en punto, mientras los clips aún se están creando. Cuando estén listos, envíaselo a tu pareja o a tu entrenador. Pensado para el tenis; también funciona con pádel, pickleball y bádminton.
```

(c) 삭제: `Los puntos se ordenan por golpes, duración y reacción del público.`

(d) 현재: `Importa un vídeo que ya tengas o graba desde la app. Ajustado con tenis al aire libre, con opciones para cada deporte de raqueta; funciona mejor donde el golpeo se oye bien.` →
```
Importa desde Fotos o Archivos, varios partidos a la vez. Ajustado con tenis al aire libre; funciona mejor donde el golpeo se oye bien.
```

(e) 현재: `Se rellenan con lo detectado: golpes, posición, pista y fecha.` →
```
Se rellenan con lo detectado: posición, pista y fecha.
```

(f) `SUPERA TU MES PASADO` 단락 전체 →
```
RESUMEN IA DEL PARTIDO
En iOS 26 con Apple Intelligence, el modelo de Apple en el propio iPhone escribe un resumen de tu partido en dos frases y lo añade a lo que compartes. Gratis, y se escribe en tu iPhone.

TU MES EN 30 SEGUNDOS
Convierte un mes de partidos en un reel de 30 segundos con sus mejores puntos.
```

(g) 현재: `Puntos, pistas, el punto más largo y golpes por punto, mes a mes.` →
```
Partidos, puntos, tu punto más largo y las pistas donde jugaste, mes a mes. Si quieres, un solo aviso la tarde después del día de partido. Nada más.
```

(h) What's New (2.3) — 606 chars
```
Directo a los puntos.

- «Solo los puntos» se reproduce en cuanto termina la detección, mientras los clips aún se están creando.
- Resumen IA del partido (iOS 26 con Apple Intelligence): dos frases sobre tu partido, escritas en tu iPhone y añadidas a lo que compartes. Gratis.
- Tu mes en 30 segundos: un reel con los mejores puntos del mes.
- Un aviso opcional la tarde después del día de partido.
- Sin anuncios ni aviso de seguimiento antes de tu primer resultado.
- Más simple: se quitan Retos, el feed de destacados, la grabación en la app y las estadísticas de golpes. Importa el vídeo que ya tienes.
```

### Português (pt-BR)

(a) Promotional text — 교체 (161 chars)
```
Novo: Só os pontos começa assim que a detecção termina. Sua partida inteira sem tempo morto, sem esperar. E no iOS 26, um resumo IA grátis. Sem conta, sem tripé.
```

(b) 현재: `Toque em "Só os pontos" para ver a partida inteira em sequência, pular de ponto em ponto e mandar para sua dupla ou seu professor. Feito para o tênis; também funciona com padel e pickleball.` →
```
Assim que a detecção termina, "Só os pontos" começa a tocar: a partida inteira em sequência, de ponto em ponto, enquanto os clipes ainda estão sendo feitos. Quando ficarem prontos, mande para sua dupla ou seu professor. Feito para o tênis; também funciona com padel, pickleball e badminton.
```

(c) 삭제: `Os rallies são ordenados por batidas, duração e reação da torcida.`

(d) 현재: `Importe um vídeo que você já tem ou grave pelo app. Ajustado com tênis ao ar livre, com opções para cada esporte de raquete; funciona melhor onde a batida soa clara.` →
```
Importe de Fotos ou Arquivos, várias partidas de uma vez. Ajustado com tênis ao ar livre; funciona melhor onde a batida soa clara.
```

(e) 현재: `Preenchidas com o que foi detectado: batidas, posição, quadra e data.` →
```
Preenchidas com o que foi detectado: posição, quadra e data.
```

(f) `SUPERE SEU MÊS PASSADO` 단락 전체 →
```
RESUMO IA DA PARTIDA
No iOS 26 com Apple Intelligence, o modelo da Apple no próprio iPhone escreve um resumo da sua partida em duas frases e coloca no que você compartilha. Grátis, e feito no seu iPhone.

SEU MÊS EM 30 SEGUNDOS
Transforme um mês de partidas em um reel de 30 segundos com os melhores pontos.
```

(g) 현재: `Rallies, quadras, ponto mais longo e batidas por rally, mês a mês.` →
```
Partidas, rallies, seu ponto mais longo e as quadras onde você jogou, mês a mês. Se quiser, um único lembrete na noite seguinte ao dia de jogo. Nada mais.
```

(h) What's New (2.3) — 610 chars
```
Direto aos pontos.

- "Só os pontos" começa a tocar assim que a detecção termina, enquanto os clipes ainda estão sendo feitos.
- Resumo IA da partida (iOS 26 com Apple Intelligence): duas frases sobre sua partida, escritas no seu iPhone e colocadas no que você compartilha. Grátis.
- Seu mês em 30 segundos: um reel com os melhores pontos do mês.
- Um lembrete opcional na noite seguinte ao dia de jogo.
- Sem anúncios nem aviso de rastreamento antes do seu primeiro resultado.
- Mais simples: saem Desafios, o feed de destaques, a gravação no app e as estatísticas de batidas. Importe o vídeo que você já tem.
```

### Deutsch (de)

(a) Promotional text — 교체 (162 chars)
```
Neu: Nur die Ballwechsel startet, sobald die Erkennung fertig ist. Dein ganzes Match ohne Leerlauf, ohne Warten. Dazu unter iOS 26 ein KI-Spielbericht, kostenlos.
```

(b) 현재: `Tippe auf „Nur die Ballwechsel“ und sieh das ganze Match am Stück, spring von Punkt zu Punkt und schick es deinem Doppelpartner oder Trainer. Für Tennis gemacht, funktioniert auch bei Pickleball und Padel.` →
```
Sobald die Erkennung fertig ist, läuft „Nur die Ballwechsel“: das ganze Match am Stück, von Punkt zu Punkt, während die Clips noch entstehen. Sind sie fertig, schick es deinem Doppelpartner oder Trainer. Für Tennis gemacht, funktioniert auch bei Pickleball, Padel und Badminton.
```

(c) 삭제: `Ballwechsel werden nach Schlägen, Länge und Jubel gereiht.`

(d) 현재: `Importiere ein vorhandenes Video oder filme direkt in der App. Abgestimmt auf Tennis im Freien, mit Einstellungen für jede Schlägersportart; am besten dort, wo der Schlag klar zu hören ist.` →
```
Importiere aus Fotos oder Dateien, mehrere Matches auf einmal. Abgestimmt auf Tennis im Freien; am besten dort, wo der Schlag klar zu hören ist.
```

(e) 현재: `Sie füllen sich mit dem Erkannten: Schlagzahl, Platzierung, Platz und Datum.` →
```
Sie füllen sich mit dem Erkannten: Platzierung, Platz und Datum.
```

(f) `SCHLAG DEINEN LETZTEN MONAT` 단락 전체 →
```
KI-SPIELBERICHT
Unter iOS 26 mit Apple Intelligence schreibt Apples Modell direkt auf dem iPhone zwei Sätze über dein Match und fügt sie in das ein, was du teilst. Kostenlos und auf deinem iPhone geschrieben.

DEIN MONAT IN 30 SEKUNDEN
Mach aus einem Monat Matches ein 30-Sekunden-Reel mit den besten Ballwechseln.
```

(g) 현재: `Ballwechsel, Plätze, längster Punkt und Schläge pro Ballwechsel, Monat für Monat.` →
```
Matches, Ballwechsel, dein längster Ballwechsel und die Plätze, auf denen du gespielt hast, Monat für Monat. Wenn du willst, eine einzige Erinnerung am Abend nach dem Spieltag. Sonst nichts.
```

(h) What's New (2.3) — 629 chars
```
Direkt zu den Ballwechseln.

- „Nur die Ballwechsel“ läuft, sobald die Erkennung fertig ist, während die Clips noch entstehen.
- KI-Spielbericht (iOS 26 mit Apple Intelligence): zwei Sätze über dein Match, auf dem iPhone geschrieben und in das eingefügt, was du teilst. Kostenlos.
- Dein Monat in 30 Sekunden: ein Reel aus den besten Ballwechseln des Monats.
- Eine optionale Erinnerung am Abend nach dem Spieltag.
- Keine Werbung und keine Tracking-Abfrage vor deinem ersten Ergebnis.
- Einfacher: Challenges, der Highlight-Feed, die Aufnahme in der App und die Schlagstatistik sind weg. Importiere das Video, das du schon hast.
```

### Français (fr) — fr-CA도 같은 문구

(a) Promotional text — 교체 (169 chars)
```
Nouveau : Uniquement les échanges démarre dès la fin de la détection. Tout votre match sans temps morts, sans attendre. Et sur iOS 26, un résumé IA gratuit. Sans compte.
```

(b) 현재: `Touchez « Uniquement les échanges » pour revoir tout le match d'affilée, sauter d'un point à l'autre et l'envoyer à votre partenaire ou à votre coach. Conçu pour le tennis, fonctionne aussi au padel et au pickleball.` →
```
Dès la fin de la détection, « Uniquement les échanges » démarre : tout le match d'affilée, d'un point à l'autre, pendant que les clips se créent encore. Une fois prêts, envoyez-le à votre partenaire ou à votre coach. Conçu pour le tennis, fonctionne aussi au padel, au pickleball et au badminton.
```

(c) 삭제: `Les échanges sont classés par frappes, durée et réaction du public.`

(d) 현재: `Importez une vidéo existante ou filmez dans l'appli. Réglé sur du tennis en extérieur, avec des réglages pour chaque sport de raquette ; plus juste là où la frappe s'entend bien.` →
```
Importez depuis Photos ou Fichiers, plusieurs matchs à la fois. Réglé sur du tennis en extérieur ; plus juste là où la frappe s'entend bien.
```

(e) 현재: `Ils se remplissent avec ce qui a été détecté : frappes, classement, court et date.` →
```
Ils se remplissent avec ce qui a été détecté : classement, court et date.
```

(f) `BATTEZ VOTRE MOIS DERNIER` 단락 전체 →
```
RÉSUMÉ IA DU MATCH
Sur iOS 26 avec Apple Intelligence, le modèle d'Apple intégré à l'iPhone rédige un résumé de votre match en deux phrases et l'ajoute à ce que vous partagez. Gratuit, et rédigé sur votre iPhone.

VOTRE MOIS EN 30 SECONDES
Transformez un mois de matchs en un reel de 30 secondes avec ses meilleurs échanges.
```

(g) 현재: `Échanges, courts, point le plus long et frappes par échange, mois par mois.` →
```
Matchs, échanges, votre plus long échange et les courts où vous avez joué, mois par mois. Si vous le souhaitez, un seul rappel le soir après le jour de match. Rien d'autre.
```

(h) What's New (2.3) — 639 chars
```
Droit aux échanges.

- « Uniquement les échanges » démarre dès la fin de la détection, pendant que les clips se créent encore.
- Résumé IA du match (iOS 26 avec Apple Intelligence) : deux phrases sur votre match, rédigées sur votre iPhone et ajoutées à ce que vous partagez. Gratuit.
- Votre mois en 30 secondes : un reel avec les meilleurs échanges du mois.
- Un rappel facultatif le soir après le jour de match.
- Ni publicité ni demande de suivi avant votre premier résultat.
- Plus simple : Défis, le fil des temps forts, l'enregistrement dans l'appli et les statistiques de frappes disparaissent. Importez la vidéo que vous avez déjà.
```

### Italiano (it)

(a) Promotional text — 교체 (162 chars)
```
Novità: Solo gli scambi parte appena finisce il rilevamento. Tutta la partita senza tempi morti, senza attese. E su iOS 26 un riepilogo IA gratis. Niente account.
```

(b) 현재: `Tocca «Solo gli scambi» per rivedere tutta la partita di fila, saltare da un punto all'altro e mandarla al tuo compagno o al tuo maestro. Pensato per il tennis, funziona anche con padel e pickleball.` →
```
Appena finisce il rilevamento, «Solo gli scambi» parte: tutta la partita di fila, da un punto all'altro, mentre le clip si stanno ancora creando. Quando sono pronte, mandala al tuo compagno o al tuo maestro. Pensato per il tennis, funziona anche con padel, pickleball e badminton.
```

(c) 삭제: `Gli scambi sono ordinati per colpi, durata e reazione del pubblico.`

(d) 현재: `Importa un video che hai già o riprendi dall'app. Tarato sul tennis all'aperto, con impostazioni per ogni sport con racchetta; rende meglio dove il colpo si sente bene.` →
```
Importa da Foto o File, più partite alla volta. Tarato sul tennis all'aperto; rende meglio dove il colpo si sente bene.
```

(e) 현재: `Si riempiono con quello che è stato rilevato: colpi, posizione, campo e data.` →
```
Si riempiono con quello che è stato rilevato: posizione, campo e data.
```

(f) `BATTI IL TUO MESE SCORSO` 단락 전체 →
```
RIEPILOGO IA DELLA PARTITA
Su iOS 26 con Apple Intelligence, il modello di Apple sull'iPhone scrive un riepilogo della partita in due frasi e lo aggiunge a ciò che condividi. Gratis, e scritto sul tuo iPhone.

IL TUO MESE IN 30 SECONDI
Trasforma un mese di partite in un reel da 30 secondi con gli scambi migliori.
```

(g) 현재: `Scambi, campi, punto più lungo e colpi per scambio, mese per mese.` →
```
Partite, scambi, il tuo scambio più lungo e i campi dove hai giocato, mese per mese. Se vuoi, un solo promemoria la sera dopo la partita. Nient'altro.
```

(h) What's New (2.3) — 604 chars
```
Dritti agli scambi.

- «Solo gli scambi» parte appena finisce il rilevamento, mentre le clip si stanno ancora creando.
- Riepilogo IA della partita (iOS 26 con Apple Intelligence): due frasi sulla tua partita, scritte sull'iPhone e aggiunte a ciò che condividi. Gratis.
- Il tuo mese in 30 secondi: un reel con gli scambi migliori del mese.
- Un promemoria facoltativo la sera dopo la partita.
- Niente pubblicità né richiesta di tracciamento prima del primo risultato.
- Più semplice: via Sfide, il feed dei momenti migliori, la ripresa nell'app e le statistiche dei colpi. Importa il video che hai già.
```

### 简体中文 (zh-Hans)

(a) Promotional text — 교체 (70 chars)
```
新功能：识别一结束，「只看回合」立刻开始播放。去掉空档的整场比赛，不用等。iOS 26 上还有免费的 AI 比赛总结。无需账号，不用三脚架。
```

(b) 현재: `点「只看回合」，就能把整场比赛连着看完，一分一分地跳着看，还能直接发给搭档或教练。专为网球打造，匹克球和板式网球也能用。` →
```
识别一结束，「只看回合」就能立刻播放：片段还在生成时，就能把整场比赛连着看完，一分一分地跳着看。生成完毕后，直接发给搭档或教练。专为网球打造，匹克球、板式网球和羽毛球也能用。
```

(c) 삭제: `回合按击球数、时长和现场欢呼排序。`

(d) 현재: `可以导入已有的视频，也可以在 App 里直接拍。以室外网球为基准调校，每个球拍项目都有对应设置；击球声越清楚，识别越准。` →
```
可以从照片或文件一次导入多场比赛。以室外网球为基准调校；击球声越清楚，识别越准。
```

(e) 현재: `字幕根据识别结果自动填写——击球数、排名、球场、日期。` →
```
字幕根据识别结果自动填写——排名、球场、日期。
```

(f) `超越上个月的自己` 단락 전체 →
```
AI 比赛总结
在支持 Apple Intelligence 的 iPhone 上（iOS 26 及以上），Apple 的设备端模型会用两句话总结你的比赛，并自动加进你分享的文字里。免费，在你的 iPhone 上生成。

一个月，30 秒
把一个月的比赛，做成一条只放最佳回合的 30 秒短片。
```

(g) 현재: `回合数、球场、最长的一分、每回合击球数，按月记录。` →
```
比赛场数、回合数、最长回合、去过的球场，按月记录。需要的话，比赛次日晚上提醒一次，没有别的通知。
```

(h) What's New (2.3) — 231 chars
```
打完球，直接看回合。

- 识别一结束，「只看回合」就能播放，不用等片段全部生成。
- AI 比赛总结（iOS 26，需 Apple Intelligence）：用两句话总结比赛，在 iPhone 上生成，自动加进分享文字。免费。
- 一个月，30 秒：用当月最佳回合做一条短片。
- 比赛次日晚上提醒（可选）。
- 拿到第一个结果之前，不显示广告，也不弹出跟踪授权。
- 更简单：去掉了挑战、高光滑动浏览、App 内拍摄和击球数统计。直接导入你已经拍好的视频。
```

### 국가별 추가 현지화(en-GB/AU/CA · es-MX · pt-PT · fr-CA)

- **en-GB/AU/CA**: 2절 영어 설명·What's New를 그대로 쓰고 `color`→`colour` 두 군데만 바꾼다.
- **es-MX**: es와 같은 교체를 하되 `vídeo`→`video`, `pista(s)`→`cancha(s)`. (d)는 `Importa desde Fotos o Archivos, varios partidos a la vez. Ajustado con tenis al aire libre; funciona mejor donde el golpeo se oye bien.`
- **pt-PT**: pt-BR 교체문을 기준으로 현지 표기만 바꾼다 — `partida`→`jogo`, `quadra`→`campo`, `batida`→`pancada`, `tênis`→`ténis`, `detecção`→`deteção`, `Arquivos`→`Ficheiros`, `você`→`o seu`/생략, `tocar`→`reproduzir`. 문장이 길어 오역 위험이 있으니 포르투갈어 화자에게 한 번 보이는 것을 권한다.
- **fr-CA**: fr과 같다.

---

## 4. 스크린샷 계획 변경

**현재 실사용 세트는 `marketing/screenshots-v3/` 7장**(2.2.1과 함께 올림). 7장을 하나씩 확인했다.

| # | 파일 | 빠진 기능이 보이나 | 조치 |
|---|---|---|---|
| 1 | 01_hero_still | 아니오 | 유지. 보조 문구만 즉시 재생으로 교체 |
| 2 | 02_s2_partner | 아니오 | 유지 |
| 3 | 03_s3_found | **예 — "★ Best · 14 shots", 클립마다 "2 shots"** | 다시 찍거나 교체(아래) |
| 4 | 04_s4_reel | 아니오 | 유지 |
| 5 | 05_s5_moments | 아니오 | AI 요약 프레임에 자리를 내줌(아래) |
| 6 | 06_s6_captions | 아니오 | 유지 |
| 7 | 07_s7_privacy | 아니오 | 유지. 보조 문구에 "계정 없음" 강조 |

- v3에는 도전 탭 프레임이 없다. **도전 프레임(`07_s8_challenges`)과 랠리당 타구 수가 보이는 시즌 프레임(`08_s4_season`)은 예전 세트 `marketing/screenshots/<locale>/`에 11개 로캘 모두 남아 있다.** 지금 올라가 있지는 않지만, 다시 올리지 않도록 그 폴더를 보관용으로 옮기거나 지우는 것을 오너가 정한다(이 초안에서는 건드리지 않음).
- 앱 미리보기 영상(`screenshots-v3/preview/preview_*.mp4`)은 프레임을 뽑아 확인했다: 랠리만 보기·파트너 공유·줌 편집기만 나오고 도전 탭·촬영 버튼·타구 수는 없다. **그대로 써도 된다.**
- 3번 프레임 주의: 세션 화면의 "14 shots" 표시는 지금 앱(`SessionDetailView`의 베스트 랠리 줄)에 아직 남아 있다. 시즌 탭에서 타구 수를 뺀 이유(옆 코트 소리로 틀릴 수 있음)가 여기에도 똑같이 적용되므로, 앱에서 이 표시를 뺄지 오너가 정한 뒤에 다시 찍는다. 빼지 않는다면 스토어용 캡처만이라도 베스트 랠리 카드를 아래로 잘라 타구 수가 안 보이게 한다.
- 4번 프레임의 "Save & open Instagram" 버튼은 실제 화면이고 2.2.1에서 이미 승인됐다. 위험은 낮지만 스크린샷도 메타데이터라 2.3.7을 엄격히 보면 걸릴 수 있다는 점만 알아 둔다.

### 2.3 프레임 순서 (7장)

| # | 캡처 | EN 헤드라인 / 보조 | KO 헤드라인 / 보조 |
|---|---|---|---|
| 1 | 01_hero_still (그대로) | YOUR WHOLE MATCH. / JUST THE RALLIES. — "Plays the moment detection ends. Example: 15:09 of video, 2:53 of rallies." | 경기 전체에서 / 랠리만 쏙. — "감지가 끝나면 바로 재생. 예시: 영상 15:09 → 랠리 2:53" |
| 2 | 02_s2_partner (그대로) | SEND IT TO / YOUR PARTNER — 그대로 | 복식 파트너에게 / 바로 보내기 — 그대로 |
| 3 | **새로 찍음: s3_found 재캡처** — 세션 화면, 타구 수가 안 보이게(위 주의). 랠리 수·실제 플레이 시간 요약 줄과 '랠리만 이어 보기' 버튼이 보이게 | NO TRIPOD. / ANY VIDEO YOU HAVE. — "Found by the sound of the ball. Prop the phone anywhere." | 삼각대 없이, / 찍어 둔 영상 그대로 — "공 소리로 랠리를 찾아요. 폰은 어디에 세워도 돼요." |
| 4 | **새로 찍음: s8_recap** — 세션 화면의 'AI 경기 요약' 카드가 위에 오게. iOS 26 + Apple Intelligence 시뮬레이터에서 테스트 샘플(IMG_0939)을 실제로 돌려 나온 문장을 그대로 쓴다. **손으로 쓴 요약 문장 금지**(지어낸 결과물이 됨) | AI MATCH RECAP, / WRITTEN ON YOUR IPHONE — "Two sentences about your match, added to what you share. iOS 26." | AI 경기 요약, / 아이폰 안에서 — "경기를 두 문장으로 정리해 공유 문구에 넣어 줘요. iOS 26." |
| 5 | 04_s4_reel (그대로) | A 30-SECOND REEL / IN ONE TAP — 그대로 | 탭 한 번에 / 30초 릴스 — 그대로 |
| 6 | 06_s6_captions (그대로) | CAPTIONS, ZOOM, / STICKERS. FREE. — 그대로 | 자막·줌·스티커, / 전부 무료 — 그대로 |
| 7 | 07_s7_privacy (그대로) | YOUR VIDEO / STAYS ON YOUR PHONE — "No account. Detection and editing run on your iPhone." | 영상은 / 내 폰에만 — "계정 없이, 감지와 편집이 모두 iPhone에서 돌아요." |

- 빠지는 것: `05_s5_moments`(슬로모·정지·리플레이). 편집기 프레임이 2장이던 것을 1장(6번)으로 줄이고 그 자리를 AI 요약에 쓴다. 편집기는 FACTS상 결정 요인이 아니다.
- 선택: 8번에 '이번 달 30초' 프레임(라이브러리의 "30초 릴스 만들기" 카드)을 더할 수 있다. EN "YOUR MONTH / IN 30 SECONDS" — "One reel from the month's best rallies." / KO "한 달을 / 30초로" — "그 달 베스트 랠리로 릴스 한 편." 데모용 여러 경기 기록이 필요해 비용이 커서 선택으로 뒀다.
- 1번 보조 문구의 15:09 / 2:53은 2.2.1 캡처 문구 그대로다. FACTS의 실측(15분 → 2분 53초)과 맞는다.
- 다른 7개 언어 헤드라인은 `ios/Tools/make_screenshots.swift`의 `copy`에서 3·4·7번만 바꾸면 된다(이 초안에서는 코드 파일을 고치지 않았다). 번역 기준: 3번은 "삼각대 없이 / 찍어 둔 영상 그대로", 4번은 앱의 `recap_title` 문자열(AI試合まとめ, Resumen IA del partido, Resumo IA da partida, KI-Spielbericht, Résumé IA du match, Riepilogo IA della partita, AI 比赛总结)을 헤드라인 첫 줄로 쓴다.
- `ios/Tools/make_screenshots.swift`의 `files` 목록이 바뀌면(`s8_recap.png` 추가, `s5_moments.png` 제거) 출력 번호가 밀린다. 생성 전에 `screenshots-v3/<locale>/`를 비울 것(예전 파일이 남아 같이 올라가는 사고 방지 — screenshot-plan.md에 적힌 그 문제).

---

## 5. Apple 피처링 추천 (App Store Connect "Nominate your app")

**Pitch (English)** — 639 chars
```
Ribatto turns a whole match video into just the rallies, entirely on iPhone. Club players prop the phone on a bag or fence, with no tripod and no account, and import the video they already shot. Ribatto keeps it in Photos by reference instead of copying gigabytes. Rallies are found by listening for the strike, cross-checked with Apple's built-in Sound Analysis classifier. Long 4K matches keep processing in the background with BGContinuedProcessingTask, so progress shows in system UI. On iOS 26, the Foundation Models framework writes a free two-sentence match recap on device. Tennis first; pickleball and padel work too. 9 languages.
```
코드에서 확인한 사실만 썼다: `Engine/MatchRecap.swift`(FoundationModels, `SystemLanguageModel`), `Store/BackgroundWork.swift`(BGContinuedProcessingTask — 진행 표시는 시스템이 잠금 화면 등에 그린다. 직접 만든 Live Activity가 아니므로 "Live Activity"라고 쓰지 않았다), `Engine/SoundCheck.swift`(SoundAnalysis 내장 분류기, 감지 자체는 자체 타구 감지기이고 분류기는 2차 확인), `Store/SessionStore.swift`(사진 앱 영상은 `assetIdentifier`만 저장, iCloud 원본은 필요할 때 받아 옴). 정확도 수치·사용자 수·리뷰는 넣지 않았다.

폼에서 같이 고르는 항목(제안)
- Nomination type: **App Enhancements**(새 버전 2.3) — 출시 일정이 확정되면 그 날짜를 적는다.
- 강조할 기술: Apple Intelligence(Foundation Models), Background Tasks, Sound Analysis, PhotoKit. 접근성·현지화(9개 언어)도 적는다.
- 지역: 전 세계, 특히 미국·한국·일본·스페인·이탈리아(파델)·브라질.

**시기**
- 테니스 시즌 시작은 1월 중순 호주 오픈 기간(2027년 정확한 날짜는 확인할 것). 오늘이 12월 19일이고 2.3은 아직 심사 전이라, 1월 피처링은 빠듯하다. 2.3 출시일이 잡히는 대로 바로 추천서를 낸다.
- 추천서를 얼마나 미리 내야 하는지는 App Store Connect 추천 화면과 developer.apple.com의 "Getting featured" 안내에서 확인할 것. 제가 정확한 기한을 확인하지 못했다.
- 1월을 놓치면 다음 대목은 5월 말 클레이 시즌(롤랑가로스)과 6월 말 잔디 시즌(윔블던)이다. 6월 WWDC 앞뒤는 Apple Intelligence를 쓴 앱 이야기가 많이 나오는 시기라, FoundationModels 요약을 내세운 추천서와 맞는다.
- 대회 이름은 추천서와 SNS의 시기 설명에만 쓴다. 스토어 문구와 스크린샷에는 쓰지 않는다(실존 대회·선수 사용 금지 규칙).
