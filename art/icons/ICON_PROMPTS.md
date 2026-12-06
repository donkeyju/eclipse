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
공용 30색에 아이콘·이펙트 전용 원소 색 6개를 더한 **38색**을 씁니다 (2026-12-06 바람 연초록 b8e0cc, 꽃 연분홍 f0c0d0 추가). 캐릭터·맵에는 원래 30색만 씁니다.
- 파일: `eclipse38_palette.png` (AI 요청 때 첨부), `eclipse38.hex` (변환용). 예전 36색 파일은 참고용으로 남김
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
- Strict pixel art. Use ONLY the colors in the attached 38-color palette image; no other colors.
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

## 7. 원소 8개 추가분 (2026-12-06 확정)

### 7-1. 원소 문양 5개 (24x24, 가로 5칸)
```
Make a row of 5 element emblems, each drawn on an exact 24x24 pixel grid (chunky pixels), transparent background:
1) Wind of Yeongdeung Halmang: three curling wind strokes.
2) Ice of the moon spirit: a hexagonal frost crystal with a small crescent moon.
3) Darkness of the underworld messenger Gangnim: a black iron chain ring with a red glint.
4) Earth of Jacheongbi: a seed sprouting a thorny vine.
5) Flower of the western flower garden: a five-petal magic flower.
Use only dark, muted colors from the attached palette.
[ICON] [STYLE]
```

### 7-2. 바람 축복 그림 (32x32, 가로 7칸, 파일 이름 순서: gust_slash, wind_blade, tail_step, back_wind, swift_cut, whirl_gather, eddy_kill)
```
Make a row of 7 skill symbols, 32x32 cells, 바람 element (teal-green wind tones):
1) 돌풍 베기: a blade with a gust lifting a small figure upward.
2) 바람 칼날: a curved boomerang-like wind blade.
3) 순풍 걸음: a footprint with two speed lines behind.
4) 등바람: a pair of wind swooshes pushing forward.
5) 바람 가르기: a quick diagonal slash after a dash trail.
6) 회오리 회전: a whirlwind pulling dots to its center.
7) 회오리 자국: a small tornado rising from a fallen skull.
Symbol fits inside the central 24x24. Use only dark, muted colors from the attached palette.
[ICON] [STYLE]
```

### 7-3. 얼음 축복 그림 (32x32, 가로 7칸, 파일 이름 순서: frost_slash, frost_spear, shatter, moon_edge, full_moon, ice_wall, ice_mirror)
```
Make a row of 7 skill symbols, 32x32 cells, 얼음 element (pale ice-blue and white-blue tones):
1) 서리 베기: a blade with frost crystals growing on it.
2) 서리 창: an ice spear stuck in an icy floor patch.
3) 서리 깨기: an ice block breaking into shards.
4) 달빛 베기: a crescent-moon shaped blade hitting an ice cube.
5) 보름달: a full moon with a sharp star glint.
6) 빙벽 세우기: a thick ice wall blocking an arrow.
7) 얼음 거울: an ice mirror reflecting a projectile.
Symbol fits inside the central 24x24. Use only dark, muted colors from the attached palette.
[ICON] [STYLE]
```

### 7-4. 어둠 축복 그림 (32x32, 가로 7칸, 파일 이름 순서: mark_slash, deep_mark, soul_chain, chain_spin, shadow_step, reaper_edge, soul_reap)
```
Make a row of 7 skill symbols, 32x32 cells, 어둠 element (black, dark grey and deep red underworld tones):
1) 저승표 베기: a blade leaving a glowing underworld mark (circle with a sigil).
2) 깊은 저승표: a mark sigil bursting in a ring.
3) 저승 사슬: a dark chain with a hook pulling.
4) 사슬 휘두르기: a chain swung in a circle.
5) 그림자 걸음: a footprint turning into shadow.
6) 저승 낫: a reaper scythe blade.
7) 넋 거두기: a small soul wisp flowing into a heart.
Symbol fits inside the central 24x24. Use only dark, muted colors from the attached palette.
[ICON] [STYLE]
```

### 7-5. 대지 축복 그림 (32x32, 가로 7칸, 파일 이름 순서: thorn_vine, vine_slash, seed_plant, seed_dash, sprout, rock_slam, stone_skin)
```
Make a row of 7 skill symbols, 32x32 cells, 대지 element (brown, ochre and dark olive tones):
1) 가시 덩굴: a thorny vine snaking along the ground.
2) 덩굴 베기: a blade wrapped by a vine binding a foot.
3) 씨앗 심기: a seed in the ground about to burst.
4) 씨앗 뿌리기: three seeds scattered behind a footprint.
5) 새싹: a sprout with a small heart.
6) 땅 찍기: a fist slamming rocks with a shockwave.
7) 돌 피부: a stone shield with cracks.
Symbol fits inside the central 24x24. Use only dark, muted colors from the attached palette.
[ICON] [STYLE]
```

### 7-6. 꽃 축복 그림 (32x32, 가로 7칸, 파일 이름 순서: petal_slash, petal_spin, seed_shot, heavy_scent, bloom_heal, ripe_fruit, flower_path)
```
Make a row of 7 skill symbols, 32x32 cells, 꽃 element (pink and dark olive tones):
1) 꽃잎 베기: a blade trailing flower petals.
2) 꽃잎 회오리: a spiral of petals.
3) 꽃씨 탄: a flower seed projectile with a scent trail.
4) 짙은 향기: a thick scent cloud around a wilted claw.
5) 꽃향기: a blooming flower with a heart.
6) 탐스러운 열매: a ripe fruit with coins.
7) 꽃길 걸음: a path of small flowers behind a footprint.
Symbol fits inside the central 24x24. Use only dark, muted colors from the attached palette.
[ICON] [STYLE]
```

### 7-7. 궁극기 25개 (40x40, 한 번에 5개씩, 그림은 가운데 32px)
목록과 효과는 docs/ELEMENTS_SPEC.md 5장. 요청 문구 틀:
```
Make a row of 5 ultimate skill symbols, 40x40 cells, dramatic, each mixing two element colors:
1) [이름 영어 뜻] ([원소+원소]): [효과 한 줄 영어]
...
Symbol fits inside the central 32x32.
[ICON] [STYLE]
```