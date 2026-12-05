# 도트 그림 요청 프롬프트 모음

그림 생성 도구에 그대로 붙여 넣어 쓰는 요청문입니다.
**항상 같은 대화창에서, 1단계 결과 이미지를 첨부한 채로** 2단계를 요청하세요. (얼굴·옷이 덜 바뀝니다)

## 공통 규칙 (모든 요청 끝에 붙이기)

```
[공통 규격]
- 한 프레임 = 정확히 48x48 픽셀, 프레임 사이 여백 없음, 가로 한 줄로 나열
- 배경 완전 투명
- 모든 프레임에서 발 위치 동일: 아래에서 4픽셀 위, 가로 가운데
- 캐릭터 키 약 36~40픽셀, 모든 프레임에서 얼굴·머리·옷·무기 모양 동일
- 안티에일리어싱 없음, 1픽셀 어두운 외곽선, 색 16색 이내
- 어두운 바닥 위에서도 보이도록 머리·어깨에 밝은 1픽셀 테두리빛
- 시점: 아이소메트릭 쿼터뷰, 캐릭터는 왼쪽 아래(남서)를 바라봄
- 이펙트(검기, 빛)는 그리지 말 것 (게임에서 따로 그림)
```

## 1단계: 허름한 기본형 디자인 (대별왕)

```
첨부한 대별왕 스프라이트 시트의 체형·비율·얼굴·포니테일 머리는 그대로 두고,
"아직 축복을 받기 전의 가난한 소년" 버전으로 바꿔서 48x48 도트 기본 디자인 1장을 그려 줘.
- 옷: 해지고 기운 자국이 있는 바랜 무명 저고리와 바지, 소매를 걷어 올림, 낡은 천 허리띠
- 발: 짚신, 발목에 감은 낡은 천
- 무기: 들지 않음. 오른손은 무언가를 쥔 주먹 모양으로 비워 둠 (무기는 따로 겹쳐 그림)
- 소품: 허리춤에 작은 박(조롱박) 하나
- 머리끈: 흰 리본 대신 낡은 회색 천 끈
- 초승달 문양, 어깨 장식, 남보라 겉옷은 모두 없음 (나중에 성장하면 붙음)
- 색: 바랜 남색·회색·베이지 위주, 채도 낮게, 달 기운을 암시하는 아주 옅은 보라 한 색만
- 프레임 1개 (48x48)
[공통 규격 붙이기]
```

## 무기는 따로 (칼·창·활·총·방패 공용 몸통)

몸통과 무기를 분리합니다. 그래야 무기가 늘어도 몸통 그림을 다시 그리지 않습니다.

| 동작 | 몸통 | 무기 |
|---|---|---|
| 대기, 달리기, 대시, 피격, 다운·기상 | **모든 무기 공용 1벌** (빈손) | 무기 그림만 손 위치에 겹침 |
| 공격 3타, 특수 공격 | **무기마다 따로** (베기·찌르기·쏘기·막기 동작이 다름) | 몸통과 함께 그림 |

무기 그림 요청 (무기마다 1장):
```
48x48 도트 [무기 이름] 1개를 그려 줘. 손잡이(쥐는 곳)가 정확히 그림 가운데(24,24)에 오게,
오른쪽 위 45도 방향으로 놓인 모습. 배경 투명, 안티에일리어싱 없음, 1픽셀 어두운 외곽선, 8색 이내.
```

## 2단계: 동작별 시트 (1단계 결과를 첨부하고 하나씩)

```
첨부한 허름한 대별왕 디자인 그대로 [동작] [프레임수]프레임 스프라이트 시트를 만들어 줘.
[공통 규격 붙이기]
```

| 순서 | 동작 | 프레임 | 이미지 크기 |
|---|---|---|---|
| 1 | 대기 (숨쉬기, 1~2픽셀 오르내림) | 4 | 192x48 |
| 2 | 달리기 | 6 | 288x48 |
| 3~5 | 공격 1~3타 — **무기별로 따로** (칼이면 가로 베기·반대 베기·내려찍기) | 4·4·5 | 192/192/240x48 |
| 6 | 대시 (몸을 낮춰 앞으로) | 3 | 144x48 |
| 7 | 피격 | 2 | 96x48 |
| 8 | 다운 → 기상 | 6 | 288x48 |

## 3단계: 방향 늘리기 (동작이 다 나온 뒤)

남서 방향이 다 되면 같은 요청에서 방향만 바꿔 **남(정면), 서(옆), 북서(뒤 대각), 북(뒤)** 4개를 더 받습니다.
나머지 3방향(남동, 동, 북동)은 게임에서 좌우 반전으로 만듭니다.

## 성장 장식 (나중에)

몸통 애니메이션은 그대로 두고, 위에 겹칠 장식만 따로 받습니다:
초승달 어깨 장식 / 흰 리본 / 남보라 겉옷 자락 — 각각 같은 프레임 수, 투명 배경, 장식만 그린 시트.

---

## English version (추천: 8배 확대 격자 방식)

### Common spec (paste at the end of every request)
```
[SPEC]
- Strict 48x48 pixel grid per frame, upscaled exactly 8x with nearest-neighbor
  (each frame = 384x384, every art pixel is a perfect 8x8 block).
- No anti-aliasing, no blur, no gradients, no noise. Max 16 colors, 1-pixel dark outline.
- Transparent background (or solid #FF00FF).
- Character height 40 art pixels, feet on row 44 (4 px above bottom), horizontally centered.
- Same size, proportions, face, clothes as the reference in every frame.
- Isometric 3/4 view. No effects (no slash trails, no glow).
```

### Per-request line (change only this part)
```
Using the attached character exactly: [DIRECTION], [ACTION], frame [N] of [TOTAL]. [POSE NOTE]
```
- DIRECTION: facing south (front) / south-west / west / north-west / north (back)
- examples:
  - `facing south-west, idle, frame 1 of 4. Standing relaxed, empty fists.`
  - `facing south-west, idle, frame 2 of 4. Breathing in: body 1 pixel lower.`
  - `facing south-west, run, frame 1 of 6. Left foot forward, arms swinging.`
