# 도트 그림 요청 프롬프트 모음

그림 생성 도구에 그대로 붙여 넣어 쓰는 요청문입니다.
**항상 같은 대화창에서, 1단계 결과 이미지를 첨부한 채로** 2단계를 요청하세요. (얼굴·옷이 덜 바뀝니다)

## ★ 그림체 기준 (2026-12-06 확정: "엄격한 픽셀아트" A안)

HD 그림체 대신 **엄격한 픽셀아트**로 가기로 했어요. 아래 규칙은 주인공·NPC·적·맵·아이콘 **모든 요청에 공통**이에요.
비교 시안: 프로젝트 파일 `game/art/style-compare/` (A_strict_pixel.png 가 기준 그림)

1. **공용 팔레트 38색만 사용** (2026-12-06 사용자 결정: 30색 + 원소 색 6개 + 바람·꽃 밝은색 2개 #b8e0cc · #f0c0d0) — `art/palette/eclipse38_palette.png` (색 견본), `art/palette/eclipse38.hex` (색 코드). 예전 30색·36색 파일(`eclipse30*`, `eclipse36*`)은 기록용.
   요청할 때 견본 그림을 **같이 첨부**하고 "이 색만 써 줘"라고 붙이면 가장 잘 지켜져요. 장(챕터)마다 팔레트를 따로 만들지 않아요.
2. **불·초가지붕·짚처럼 원래 밝은 것도 어둡게** — 가장 밝은 노랑(#f2c46a)은 불꽃 한가운데 아주 작은 점에만. 지붕·짚은 바랜 갈색(#86603a, #b0844a)까지만.
3. **주인공 색 보호** — 달 보라 2색(#4a3a5e, #6e5a86)은 대별왕 전용. 다른 그림에는 쓰지 않아요. 주인공 그림에 조명·불빛 색을 입히지 않아요 (원래 옷 색 그대로).
4. **모든 그림 같은 외곽선** — 1픽셀, 가장 어두운 색(#0d0a10). 바닥 타일만 외곽선 없음.
5. **부드러운 그라데이션 금지** — 명암은 2~3단계 계단처럼 끊어서. 안티에일리어싱·흐림·노이즈 없음.
6. **같은 픽셀 크기** — 모든 그림은 게임 1픽셀 = 그림 1픽셀 기준(8배 확대 격자로 받기). 큰 그림을 줄여서 쓰지 않아요.
7. 받은 그림은 넣기 전에 정리 스크립트로 한 번 더 38색에 맞춰요 (참고: `art/palette/pixelize_mockup.py`). 그래도 원본이 규칙을 지킬수록 결과가 깨끗해요.
8. 38색 = 30색 + 원소 색 6개 (물 진함 #2f6fb0, 물 밝음 #5aa0d8, 얼음 #a8d0e8, 번개 #f2e060, 바람 #6fb8a0, 꽃 #d87aa0) + 바람 밝음 #b8e0cc, 꽃 밝음 #f0c0d0. 캐릭터·맵·몬스터·아이콘 모두 같은 38색. 아이콘 요청서: `art/icons/ICON_PROMPTS.md`

모든 영어 요청 끝에 붙이는 문장:
```
[STYLE]
- Strict pixel art. Use ONLY the colors in the attached 36-color palette image; no other colors.
- Dark night mood. Fire, thatch and straw stay muted: the brightest yellow appears only as tiny flame cores.
- Shading in 2-3 hard steps, never smooth gradients. No anti-aliasing, blur, glow halos or noise.
- 1-pixel outline in the darkest palette color (#0d0a10) on characters, props and walls (none on floor tiles).
- The two moon-violets (#4a3a5e, #6e5a86) are reserved for the hero; do not use them on anything else.
```

## 공통 규칙 (모든 요청 끝에 붙이기)

```
[공통 규격]
- 한 프레임 = 정확히 48x48 픽셀, 프레임 사이 여백 없음, 가로 한 줄로 나열
- 배경 완전 투명
- 모든 프레임에서 발 위치 동일: 아래에서 4픽셀 위, 가로 가운데
- 캐릭터 키 약 36~40픽셀, 모든 프레임에서 얼굴·머리·옷·무기 모양 동일
- 안티에일리어싱 없음, 1픽셀 외곽선(#0d0a10), 첨부한 공용 팔레트 색만 사용 (한 캐릭터 16색 이내)
- 어두운 바닥 위에서도 보이도록 머리·어깨에 1픽셀 테두리빛 (팔레트 안의 색으로, 하얗게 날리지 않게)
- 불빛·조명 색을 옷에 입히지 말 것 (원래 옷 색 그대로)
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
오른쪽 위 45도 방향으로 놓인 모습. 배경 투명, 안티에일리어싱 없음, 1픽셀 외곽선(#0d0a10), 공용 팔레트 색만 8색 이내.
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
- No firelight or colored lighting on the clothes; keep the hero's own colors.
[STYLE]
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

---

# 맵 그림 요청 (단계별 타일 세트)

맵은 통째로 한 장을 받지 않고 **조각(타일·벽·소품)으로 받아서 코드로 방을 조립**합니다.
그래야 방 모양을 매번 바꿀 수 있고(로그라이크), 캐릭터가 소품 앞뒤로 자연스럽게 지나갑니다.

단계마다 이 순서로 요청하세요.
1. (선택) 분위기 컨셉 1장 — 색과 느낌만 정하는 그림. 도트가 아니어도 됨
2. 바닥 타일 시트
3. 벽·경계 시트
4. 소품 시트
5. 함정(맵 기믹) 타일 — 움직이는 것은 프레임으로

받으면 저에게 올려 주세요. 격자 확인 → 48x24 조각으로 잘라 → 게임 바닥 크기를 그림에 맞춰 조립합니다.

## Map common spec (모든 맵 요청 끝에 붙이기)
```
[MAP SPEC]
- Pixel art on a strict grid, upscaled exactly 8x with nearest-neighbor
  (every art pixel is a perfect 8x8 block). No anti-aliasing, blur, gradients or noise.
- Isometric 2:1 projection (edges go 2 pixels across for 1 pixel down), camera from the south.
- Floor tile = flat diamond 48 px wide x 24 px tall (art pixels). Edges must tile seamlessly.
- Wall block = 48 px wide x 64 px tall (24 px diamond top + 40 px front faces).
- Props sit on one or two 48x24 footprints, max 96 px tall, base touching the bottom of their box.
- Light from the top-left. Use only the shared 36-color palette (same for every chapter). 1-pixel dark outline on props and walls, none on floor tiles.
- Floor colors darker and less saturated than characters, so a 48 px tall hero stands out.
- Solid #FF00FF background. Each piece separated by at least 8 empty art pixels, laid out in a neat grid, no text or labels.
- MOOD: dark, moody dusk-to-night palette for every chapter. Low brightness, muted desaturated colors,
  deep purple-blue shadows; only small warm accents (fire, glowing flowers, lanterns) are bright. Never a bright daytime look.
- Thatch, straw and wood are dull brown, not yellow. Flames are mostly deep orange-red; bright yellow only in tiny cores.
- FLOOR: simple and calm. Large flat shapes, low contrast, very little texture; no busy patterns.
  Make 6 almost-plain variants and only 2 detailed accent tiles.
- WALLS: modular. Each wall block covers exactly ONE floor tile edge (48 px along the diagonal),
  so blocks snap together end to end. Give two directions: a block running up-right (/) and a block running down-right (\),
  plus one outer corner and one inner corner. Same height (40 px front face) for every block.
[STYLE]
```

## Per-request lines (이 부분만 바꿔서)
```
Chapter: [CHAPTER MOOD]. Make a [SHEET TYPE]: [CONTENTS].
```

## 프롤로그 — 불타는 마을 (먼저 이것부터)
분위기: 제주 초가 마을이 두 번째 해의 열기로 타는 중. 검은 현무암 돌담, 그을린 흙길, 주황빛 불씨.

1) 분위기 컨셉 (선택, 도트 아님)
```
Concept art, isometric view of a small Jeju-style thatched-roof village on fire at dusk,
black basalt stone walls, scorched dirt paths, a wooden jangseung totem pole glowing with embers,
two suns in an orange sky. Muted dark palette with orange fire accents. 16:9, no text.
```

2) 바닥 타일 시트
```
Chapter: burning Jeju village, scorched earth and black basalt, orange embers. Make a floor tile sheet:
4x4 grid of floor diamonds — 6 scorched dirt variants, 4 basalt flagstone variants,
2 cracked dirt with glowing ember lines, 2 ash patches, 2 dirt-to-flagstone edge tiles.
[MAP SPEC]
```

3) 벽·경계 시트
```
Chapter: burning Jeju village. Make a wall sheet: black basalt stone wall (batdam) blocks —
straight block, corner block, end block, broken low block, and the same wall seen from the left and from the right.
[MAP SPEC]
```

4) 소품 시트
```
Chapter: burning Jeju village. Make a prop sheet: small thatched-roof house corner (2 footprints),
straw pile, clay water jar (onggi), wooden jangseung totem pole (normal), the same totem pole charred and cracked,
stone dol-hareubang statue, burning wooden fence piece, bundle of firewood, red hongsalmun gate (2 footprints, exit door).
[MAP SPEC]
```

5) 함정 타일 (불이 번지는 바닥)
```
Chapter: burning Jeju village. Make a hazard sheet: a floor diamond catching fire, 6 frames in one row —
frame 1 faint ember glow, frames 2-3 small flames, frames 4-5 full flames (max 20 px tall), frame 6 burnt-out ash.
[MAP SPEC]
```

## 1장 — 박 넝쿨 길 (v2: 어두운 밤 하늘 버전)
```
Chapter: giant gourd vine climbing into the night sky, thick dark-green vines as walkways, grey-violet clouds below under faint moonlight, small glowing white gourd flowers as the only bright accents.
```
- 바닥: `floor tile sheet: woven vine platform variants, leafy variants, vine knot tiles, platform-edge tiles with a drop below`
- 벽·경계: `edge sheet: vine railing pieces, cloud bank blocks seen from the side, hanging leaves`
- 소품: `prop sheet: small gourds, a huge white gourd (2 footprints), vine coil, gourd flower, crow nest, wooden ladder piece`
- 함정: `hazard sheet: platform edge crumbling into the clouds, 5 frames`

## 2장 — 천지왕의 궁전
```
Chapter: heavenly palace above the clouds, dancheong-painted wooden pillars, blue roof tiles, polished stone floor, storm light.
```
- 바닥: `floor tile sheet: polished grey stone, patterned stone with cloud motif, red carpet tiles, gold-trim edge tiles`
- 벽: `wall sheet: palace wall with dancheong pattern, pillar block, railing, roof-eave block`
- 소품: `prop sheet: thunder drum on a stand, incense burner, guardian lion statue, banner pole, lantern, throne steps (2 footprints)`
- 함정: `hazard sheet: floor rune charging then a lightning strike, 6 frames (warning glow, strike, scorch mark)`

## 3장 — 해 사냥 (동쪽 모래벌판)
```
Chapter: scorched eastern shore at dusk under the second sun, dark rust-red sand, black-red rocks, heat haze; still a dark scene — only the sun spots on the ground glow.
```
- 바닥: `floor tile sheet: hot sand variants, cracked dry ground, red rock flat tiles, cloud-shade tiles (darker cool sand)`
- 벽: `wall sheet: red rock cliff blocks, sun-bleached driftwood barrier`
- 소품: `prop sheet: bleached bones, dead tree, sun altar stone, burning cactus-like plant, broken boat`
- 함정: `hazard sheet: sunbeam spot heating the sand, 5 frames from dull red to deep orange (tiny yellow core only in the last frame)`

## 4장 — 달 사냥 (얼어붙은 호수)
```
Chapter: frozen lake at night under the second moon, pale blue ice, deep navy darkness, silver moonlight.
```
- 바닥: `floor tile sheet: clear ice variants, snowy ice, cracked ice, frozen reeds tiles, ice-edge tiles`
- 벽: `wall sheet: frozen rock blocks, ice crystal wall pieces`
- 소품: `prop sheet: frozen tree, ice crystals, moonlit stone pillar, frozen boat, snow mound`
- 함정: `hazard sheet: ice cracking and breaking into water, 6 frames`

## 5장 — 서천꽃밭
```
Chapter: the western flower garden between life and death, glowing flowers of many colors, pale mist, soft twilight.
```
- 바닥: `floor tile sheet: grass variants, flower bed tiles (red, white, blue), stepping-stone path tiles, mist tiles`
- 벽: `wall sheet: low flowering hedge blocks, white stone fence`
- 소품: `prop sheet: flower of life (glowing), flower of death (withered black), stone lantern, old willow tree (2 footprints), the flower-keeper's bench`
- 함정: `hazard sheet: flower blooming in 4 frames, and the same flower withering in 4 frames`

## 다시 요청 (2026-12-05 확인 결과)
- 프롤로그 벽: 위 MAP SPEC 의 WALLS 줄대로 모듈형으로
```
Chapter: burning Jeju village. Make a wall sheet: black basalt stone wall (batdam) modules — 4 blocks running up-right (/), 4 blocks running down-right (\), 2 outer corners, 2 inner corners, 2 broken low blocks. Every block covers exactly one floor tile edge and has the same 40 px front face.
[MAP SPEC]
```
- 1장 바닥: 단순하게
```
Chapter: giant gourd vine in the night sky. Make a floor tile sheet: 6 almost-plain dark woven-vine diamonds with very soft texture, 2 accent tiles with a small leaf, 4 edge tiles with short vines hanging into dark clouds.
[MAP SPEC]
```

---

# 아이콘 요청 (게이트 보상·원소·축복)

게이트 위에 떠서 "이 문 뒤에 무슨 보상이 있는지" 보여 주는 그림입니다. 보상 카드와 화면 아래 스킬 칸에도 같이 씁니다.

## Icon common spec
```
[ICON SPEC]
- Pixel art icon on a strict 32x32 grid, upscaled exactly 8x with nearest-neighbor (256x256 per icon).
- No anti-aliasing, blur or gradients. Max 12 colors per icon, 1-pixel dark outline.
- Centered symbol inside a round medallion frame, readable at small size.
- Dark moody palette; the symbol itself glows in its element color.
- Solid #FF00FF background, icons in one row with 8 empty art pixels between them, no text.
[STYLE]
```

## 요청 줄
1) 원소 (신) 아이콘
```
Make 5 icons: fire of the sun spirit (orange sun with flame rays), lightning of Cheonjiwang (yellow thunderbolt with cloud),
water of Lady Chongmyeong (blue water drop with wave), ice of the moon spirit (pale crescent moon with frost), wind of Yeongdeung (green swirl).
[ICON SPEC]
```
2) 게이트 보상 아이콘
```
Make 7 icons: extra life (pink thread spool with a heart), healing (green gourd bottle), coins (string of old Korean brass coins, yeopjeon),
gourd seed (one large glowing gourd seed), relic shard (broken golden fragment), ultimate (sun and moon overlapping, eclipse),
market (small lantern above a goblin's straw mat).
[ICON SPEC]
```
3) 원소 갈래 아이콘 (나중에)
```
Make 9 small icons, 3 per element — fire: flame, sunbeam, explosion; lightning: chain spark, thunder drum, gust; water: wave, mist, spring.
[ICON SPEC]
```

---

## v0.6 시작 마을 NPC 요청 (지금은 코드로 그린 임시 사람)

공통 규칙은 주인공 시트와 같아요: 48x48 칸, 발은 아래에서 4픽셀 위 줄(44), 왼쪽 아래(SW)를 봄, 어두운 밤 분위기, #FF00FF 배경.
각 NPC마다 **대기 4칸**(숨쉬기) + **말하기 4칸**(손짓) 시트 2장이면 돼요.

```
[NPC SPEC]
- Pixel art character sprite sheet, 48x48 per frame, feet on row 44, facing south-west (3/4 view), isometric game.
- Row of 4 frames, no gaps, transparent or solid #FF00FF background, no text.
- Max 24 colors, 1-pixel dark outline, dark moody night palette with a faint warm rim light (no washed-out clothes).
[STYLE]
- Korean Jeju-island folk style clothing (hanbok / jeju galot), 1800s village.
```
1) 삼승할망 (체력·회복): `old grandmother goddess of birth, white hair bun, pale pink hanbok, holding red thread spool, gentle smile. Idle breathing 4 frames + talking 4 frames. [NPC SPEC]`
2) 무쇠 장인 (공격력·무기): `burly blacksmith, leather apron, black headband, hammer on shoulder, soot on face. Idle 4 + talking 4. [NPC SPEC]` + 무기걸이 소품 1개 `wooden weapon rack with a sword and a spear, 48x48`
3) 촌장 (이야기·팁): `old village chief, black gat hat, blue-gray hanbok, long white beard, walking stick. Idle 4 + talking 4. [NPC SPEC]`
4) 도깨비 상인 (엽전·장식): `small mischievous dokkaebi goblin merchant, green skin, one small horn, yellow headscarf, sack of goods, grin. Idle 4 + talking 4. [NPC SPEC]`
5) 바람 아이 (대시): `small child messenger of the wind goddess Yeongdeung, light blue clothes, white headband, scarf flowing in wind. Idle 4 + talking 4. [NPC SPEC]`
6) 기록지기 하르방 (기록): 지금 쓰는 돌하르방 그림 그대로 써도 돼요. 원하면 `stone hareubang statue with faint glowing carved runes, eyes glow softly when talking, 4 frames` 
