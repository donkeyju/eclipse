# 5스테이지 — 서천꽃밭 (소별왕에게 먹혀 썩어 가는 꽃밭): 몬스터 그림 요청문

> 만든 날: 2026-12-06 · 몬스터 설계: https://claude.ai/artifact/3Q2MBZHiaxbMqyPgU1Zf8w
> 같은 방법: **몬스터 하나당 새 대화창 1개 → ① 디자인 1장 → ② 전체 시트 1장(표 모양 PNG)**. 받으면 이 스레드에 올려 주세요.

## 매번 첨부할 파일 (GitHub에서 내려받기)

1. 팔레트: [eclipse38_palette.png](https://github.com/donkeyju/eclipse/blob/claude/project-thread-nk4g6n/art/palette/eclipse38_palette.png)
2. 픽셀 크기·외곽선 비교용: [불멧돼지 걷기](https://github.com/donkeyju/eclipse/blob/main/art/sprites/monsters/s3_fireboar/SW_walk.png)

## 5스테이지 분위기 — 가장 어두운 장 (사용자 요청)

- 스테이지가 갈수록 어두워지고, **5스테이지가 가장 어두워요.** 4스테이지보다 한 단계 더: 몸은 **거의 검정(#0d0a10, #1a1420, #2a1f2e, #2e2a33)**, 실루엣이 먼저 보여요.
- 꽃밭이지만 예쁜 꽃밭이 아니라 **썩고 시든 꽃밭**: 꽃은 검붉게 시들었고, 꽃 색은 **작은 꽃잎 점으로만** 남아요.
- 꽃 색은 계열 표시라서 꼭 남겨요: **붉은(#8a2a2a) = 해, 푸른(#2f6fb0) = 달, 노란(#b0844a 어두운 황토) = 천둥**. 밝은 분홍(#d87aa0, #f0c0d0)은 쓰지 않아요.
- 보라 2색(#4a3a5e, #6e5a86)은 주인공 전용이라 절대 안 씀.

---

## ① 디자인 공통 꼬리 — `[SPEC]` 자리에 붙여 넣기

```
[SPEC] Strict pixel art for a dark isometric action game. ONE frame, [SIZE]x[SIZE] art pixels, upscaled exactly 8x (every art pixel is a perfect 8x8 block). Facing south-west (lower-left), 3/4 view. Solid #FF00FF background, no text, no effects or glow. Use ONLY the attached 38-color palette; never the two violets #4a3a5e and #6e5a86 and never the pinks #d87aa0 and #f0c0d0. DARKEST TONE OF THE GAME: the body is almost black (#0d0a10, #1a1420, #2a1f2e, #2e2a33) and reads as a silhouette; rotten, withered flowers; color appears only as small petal accents (dark red #8a2a2a, deep blue #2f6fb0, dark ochre #b0844a) and tiny eye glints. NOT cute, NOT chibi: gaunt, decayed, unsettling proportions, no smiles except where stated. 1-pixel darkest outline (#0d0a10), 2-3 hard shading steps. Match ONLY the outline thickness and pixel size of the attached boar, not its colors.
```

## ② 전체 시트 공통 꼬리 — `[SHEET]` 자리에 붙여 넣기

```
[SHEET] ONE PNG laid out as a table: one row per action as listed, left half = facing south-west, right half = facing north-west (BACK 3/4 view, face hidden, looking up-left — never facing right). Solid #FF00FF background, the monster the SAME size in every cell. Leave a WIDE empty gap between rows and between frames: nothing may cross into another row or cell. Any thrown object goes alone in its own extra cell at the end of its row. Every art pixel a perfect 8x8 block, no text, same colors as the design.
```

---

## 1. 꽃송장 — 졸개 (48, 떼로 덤빔)

꽃 색이 계열이라 **붉은·푸른·노란 3가지 색 버전**이 필요해요. 시트 하나를 받은 뒤 `Same sheet, but the flowers are deep blue #2f6fb0` 처럼 색만 바꿔 두 번 더 요청하세요.

**① 디자인**
```
Design a flower corpse: a small shriveled dead body crawling hunched, dry black skin, withered flowers sprouting from its back, eye sockets and mouth, the flowers dark red #8a2a2a. Body about 24 pixels tall. SIZE=48. [SPEC]
```
**② 전체 시트**
```
꽃송장 전체 시트. Rows: design 1 / walk 4 (jerky shamble) / windup 2 (flowers on its back open wide) / attack 3 (lunging claw swipe) / hit 1 / death 4 (collapses into dry petals and dust). [SHEET]
```

## 2. 웃음꽃 탈 — 사수 (48)

**① 디자인**
```
Design a laughing-flower mask ghost: a thin figure in a long black rotted robe wearing a stiff, frozen grinning mask made of pale withered petals (the only smile in the game, and it is creepy, not happy), dark empty eye holes, holding a bundle of dark flowers that release pollen. Body about 38 pixels tall. SIZE=48. [SPEC]
```
**② 전체 시트**
```
웃음꽃 탈 전체 시트. Rows: design 1 / walk 4 (stiff swaying walk) / windup 2 (tilts its masked head, flowers raised) / attack 3 (blows a burst of pollen forward) plus ONE extra cell with a single pollen orb / hit 1 / death 4 (the mask falls and cracks, the body collapses empty). [SHEET]
```

## 3. 해무사 — 돌진 (48)

**① 디자인**
```
Design a sun guard of the false king: an empty suit of tarnished dark-bronze armor with no body inside, black thorny flower roots growing out of the joints and the empty helmet, carrying a round dull sun shield. Heavy and hollow. Body about 40 pixels tall. SIZE=48. [SPEC]
```
**② 전체 시트**
```
해무사 전체 시트. Rows: design 1 / walk 4 (heavy clanking steps) / windup 2 (shield forward, crouching) / charge 4 (shield-first rush) / hit 1 / death 4 (armor pieces fall apart, roots wither). [SHEET]
```

## 4. 싸움꽃 — 지원 (48, 제자리)

**① 디자인**
```
Design a battle flower from the mythic western flower garden: a tall thorny black stalk with a large blood-red flower that has a ring of jagged thorn teeth in its center, rooted in the ground, twitching leaves like hands. It has no legs. Body about 36 pixels tall. SIZE=48. [SPEC]
```
**② 전체 시트**
```
싸움꽃 전체 시트. Rows: design 1 / idle 4 (sways, petals twitch; it never walks) / cast 3 (flower opens wide and pulses, enraging nearby enemies) / hit 1 / death 4 (withers and droops to the ground). [SHEET]
```

## 5. 멸망꽃 — 자폭 (48)

**① 디자인**
```
Design a ruin flower bud (sure-myeolmang-aksim-kkot from Korean myth): a swollen rotten black flower bud crawling on root legs, dark veins, a faint deep-red glow leaking from cracks between the petals. Body about 26 pixels tall. SIZE=48. [SPEC]
```
**② 전체 시트**
```
멸망꽃 전체 시트. Rows: design 1 / walk 4 (crawls on roots) / swell 3 (bud swells, cracks glow — warning) / burst 3 (bud splits open, petals fly; no explosion flash) / hit 1 / death 4 (shrivels, if killed before bursting). [SHEET]
```

## 6. 뼈살이꽃 지기 — 엘리트·중간보스 (64)

**① 디자인** (일반 몬스터보다 확실히 크게)
```
Design an elite bone-reviving flower keeper: a tall skeleton held together and moved by black flower vines, a gardener's straw hat rotted through, carrying a long hooked pruning scythe, pale bone-white flowers (bbyeosari-kkot) blooming in its rib cage. Big and dreadful. Body about 54 pixels tall. SIZE=64. [SPEC]
```
**② 전체 시트**
```
뼈살이꽃 지기 전체 시트. Rows: design 1 / walk 4 / windup 2 (scythe raised) / slash 3 (wide scythe sweep) / revive 3 (kneels and plants a bone-white flower in the ground) / hit 1 / death 4 (vines let go, bones fall apart). [SHEET]
```

## 7. 소별왕 — 최종 보스

소별왕은 주인공의 쌍둥이 동생이라 **주인공 그림과 비율·그림체를 맞춰야** 해서, 요청문은 주인공 그림을 첨부하는 방식으로 따로 만들어요 (최종 보스라 나중에 따로).

---

## 받으면 확인할 것

- 북서 칸이 오른쪽을 보면, 보라·분홍이 섞이면, 너무 밝으면 → 그대로 올려 주세요. 제가 고쳐요.
- 칸마다 크기가 다르면 → `Same sheet again, but the monster must be the SAME size in every cell.`
- 너무 밝으면 → `Same design, but much darker: almost black body, color only on small petals and eye glints.`
- 너무 깜깜해서 모양이 안 보이면 → `Same design, slightly lighter dark greys so the shape reads.`
