# 일식 : ECLIPSE — 스킬 아이콘 요청서 (초안)

> 2026-12-06. 스킬 구성도: https://claude.ai/artifact/6cXNHWwqyRoHcuBZoFE3sA
> 그림 규칙은 game/art/ART_PROMPTS.md 의 [STYLE] 블록과 공용 30색 팔레트를 그대로 따릅니다.

## 1. 구조: "틀 + 그림 + 표시"로 나눠서 개수를 줄임

| 무엇 | 크기 | 누가 그림 | 개수 (지금 / 원소 8개일 때) |
|---|---|---|---|
| 원소 문양 | 24x24 | AI | 3 / 8 |
| 원소 없는 신 문양 (삼승할망, 꽃감관, 마고할미) | 24x24 | AI | 3 / 3 |
| 축복(스킬) 그림 | 24x24 (32x32 틀 안) | AI | 21 / 약 56 |
| 슬롯 틀 (평타 원 · Q 마름모 · E 화살촉 · 대시 날개 · 항상 네모) | 32x32 | 코드 | 5 |
| 갈래 표시 (틀 아래 눈금 1~3개) | — | 코드 | 0 (그림 없음) |
| 궁극기 아이콘 | 40x40 | AI | 3 / 28 + 일월합벽 |

- **갈래(화염·햇빛·폭염 등)는 따로 그리지 않아요.** 틀 아래 작은 눈금 1·2·3개로 구분합니다.
- **틀 색 = 원소 색**, 오른쪽 위 구석에 원소 문양(작게)을 코드로 겹칩니다.
- 그래서 AI가 그릴 것은 "원소 문양 + 스킬 가운데 그림 + 궁극기"뿐입니다.

## 2. 아이콘용 팔레트 (확정 2026-12-06)
공용 30색에 아이콘·이펙트 전용 원소 색 6개를 더한 **36색**을 씁니다. 캐릭터·맵에는 원래 30색만 씁니다.
- 파일: `eclipse36_icons_palette.png` (AI 요청 때 첨부), `eclipse36_icons.hex` (변환용)
- 추가 색: 물 진함 #2f6fb0, 물 밝음 #5aa0d8, 얼음 #a8d0e8, 번개 #f2e060, 바람 #6fb8a0, 꽃 #d87aa0

## 3. 공통 요청 문구 (모든 아이콘 요청 끝에 붙이기)
```
[ICON]
- Pixel-art game icons on a transparent background, laid out in one row, each cell exactly the stated size, no gaps.
- Draw only the central symbol; no frame, no border, no background plate, no text.
- Symbol fits inside the central 24x24 of a 32x32 cell (or 14x14 of a 16x16 cell); centered.
- Same light direction (top-left) for every icon. 1-pixel outline in #0d0a10.
- Readable at 1x on a dark screen: one strong silhouette, at most 6 colors per icon.
[STYLE]
- Strict pixel art. Use ONLY the colors in the attached 36-color palette image; no other colors.
- Dark night mood. Shading in 2-3 hard steps, never smooth gradients. No anti-aliasing, blur, glow halos or noise.
- The two moon-violets (#4a3a5e, #6e5a86) are reserved for the hero; do not use them.
```

## 4. 요청 목록

### 4-1. 원소 문양 시트 (24x24, 가로 3칸) — 완료
```
Make a row of 3 element emblems, each drawn on an exact 24x24 pixel grid:
1) Fire of the second sun: a small sun disc with 4 short flame rays.
2) Lightning of the Sky King: a jagged bolt over a tiny cloud.
3) Water of the Mother's spring: a single drop with one ripple ring.
[ICON] [STYLE]
```
(2차) 바람 = 소용돌이 바람 세 줄 / 얼음 = 육각 서리 결정 + 초승달 / (3차) 어둠 = 저승 사슬 고리 / 대지 = 씨앗에서 나온 덩굴 / 꽃 = 다섯 잎 서천꽃

### 4-2. 원소 없는 신 문양 (24x24, 가로 3칸) — 완료
```
Make a row of 3 emblems, each drawn on an exact 24x24 pixel grid:
1) Samseung Halmang, goddess of birth: a red thread spool with a small flower.
2) Flower keeper of the western flower garden: a single magic flower bud.
3) Mago Halmi, primordial giantess: a stacked stone cairn.
[ICON] [STYLE]
```

### 4-3. 불 축복 그림 (32x32, 가로 8칸) — 완료
```
Make a row of 8 skill symbols, 32x32 cells, fire element (orange/red/ember tones only):
1) Burning slash: a sword blade wrapped in flames.
2) Fireball: a round exploding fireball.
3) Sun-edge: a wide arc of sunlight like a blade.
4) Sunrise spin: a circle of sword swipes with 4 sun rays.
5) Noon glare: an eye with a bright star glint.
6) Heat blow: a fist-shaped burst on the third hit (three small marks).
7) Ember burst: a falling enemy skull bursting into embers.
8) Flame step: a footprint trail leaving fire.
[ICON] [STYLE]
```

### 4-4. 번개 축복 그림 (32x32, 가로 6칸) — 완료
```
Make a row of 6 skill symbols, 32x32 cells, lightning element (pale yellow and grey tones):
1) Chain slash: a blade with a bolt jumping to two dots.
2) Bolt spear: a spear made of lightning.
3) Thunder strike: a bolt hitting the ground from a cloud.
4) Thunder spin: a ring shockwave with small stars (stun).
5) Gale flurry: three fast slash lines.
6) Bolt step: a footprint trail crackling with sparks.
[ICON] [STYLE]
```

### 4-5. 물 축복 그림 (32x32, 가로 7칸) — 완료
```
Make a row of 7 skill symbols, 32x32 cells, water element (blue tones from the added water colors):
1) Wave slash: a blade riding a breaking wave.
2) Whirlpool spin: a spiral whirlpool pulling inward.
3) Water arrow: a piercing arrow of flowing water.
4) Mist step: a footprint fading into mist.
5) Water veil: a round water bubble shield with a splash.
6) Spring of life: a small spring with a heart-shaped ripple.
7) Spring slash: a blade dripping water over a wet target mark.
[ICON] [STYLE]
```

### 4-6. 궁극기 아이콘 (40x40, 가로 3칸) — 두 원소 색을 섞음, 틀은 코드 — 완료
```
Make a row of 3 ultimate skill symbols, 40x40 cells, more detailed and dramatic than normal icons,
each mixing two element colors:
1) Arrows of heavenly punishment (fire + lightning): burning arrows falling from a thunder cloud.
2) Eclipse of sun and moon (fire + water): a dark disc covering a burning sun, steam around it.
3) Thunderstorm (lightning + water): rain clouds with lightning and falling drops.
Symbol fits inside the central 32x32.
[ICON] [STYLE]
```
(나중) 일월합벽: 해와 달이 완전히 겹친 금빛 고리 일식 — 최종 궁극기라 다른 궁극기보다 크게(48x48) 그려도 좋음.

## 5. 받은 뒤 처리 (스레드에서)
1. 팔레트 색으로 다시 맞춤(quantize) → 칸 크기 검사 → 외곽선 1px 확인
2. 코드가 틀·원소 색·갈래 눈금·원소 문양을 겹쳐서 최종 아이콘을 만듦
3. 저장 위치(안): art/icons/elements/, art/icons/boons/<원소>/, art/icons/ult/

## 6. 진행 상황
- 2026-12-06 원소 문양 불·번개·물 완료 (24x24): art/icons/elements/ — 사용자 확인 대기. 16px는 너무 작아 24px로 바꿈 (스킬 아이콘 구석엔 원소 색 점만).
- 2026-12-06 원소 없는 신 문양 완료: art/icons/gods/ (실타래 옆 꽃 흔적 지움, 잎맥 청록→어두운 색으로 손봄)
- 2026-12-06 불 축복 그림 8개 완료: art/icons/boons/fire/ (파일 이름 = 게임 속 축복 id). 팔레트 색에 1씩 어긋난 것만 맞춤
- 2026-12-06 번개 축복 그림 6개 완료: art/icons/boons/lightning/
- 2026-12-06 물 축복 그림 7개 완료: art/icons/boons/water/ (water_veil = 물 장막)
- 2026-12-06 궁극기 3개 완료: art/icons/ult/ (fire_lightning=천벌의 화살, fire_water=일월식, lightning_water=뇌우). 지금 게임의 아이콘 전부 완료
