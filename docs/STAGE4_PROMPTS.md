# 4스테이지 — 달 사냥 (얼어붙은 호수): 몬스터 그림 요청문 (바로 붙여 넣기용)

> 만든 날: 2026-12-06 · 몬스터 설계: https://claude.ai/artifact/3Q2MBZHiaxbMqyPgU1Zf8w
> 같은 방법: **몬스터 하나당 새 대화창 1개 → ① 디자인 1장 → ② 전체 시트 1장(표 모양 PNG)**. 받으면 이 스레드에 올려 주세요.

## 매번 첨부할 파일 (GitHub에서 내려받기)

1. 팔레트: [eclipse38_palette.png](https://github.com/donkeyju/eclipse/blob/claude/project-thread-nk4g6n/art/palette/eclipse38_palette.png)
2. 픽셀 크기·외곽선 비교용: [불멧돼지 걷기](https://github.com/donkeyju/eclipse/blob/main/art/sprites/monsters/s3_fireboar/SW_walk.png) — 3스테이지에서 가장 깔끔하게 나온 시트라서 이걸로 바꿨어요

## 4스테이지 분위기 — 단계마다 한 칸씩 더 어둡게 (사용자 요청)

- 규칙: **스테이지가 갈수록 점점 어두워져요. 가장 어두운 건 5스테이지.** 그래서 4스테이지는 3스테이지보다 한 단계 어둡지만, 5스테이지가 더 내려갈 여지를 남겨 둬요.
- 3스테이지가 "귀엽지 않게, 무겁게"였다면, 4스테이지는 **차갑고 음산하게**: 몸은 **짙은 회색·짙은 청색(#1a1420, #2e2a33, #45404a, #615a63, #2f6fb0)**이 중심이고, 중간 밝기 회색(#615a63)으로 형태는 읽히게 해요.
- 몬스터는 **어두운 실루엣 + 빛나는 눈**이 먼저 보이지만, 완전히 깜깜하지는 않아요 (그건 5스테이지 몫).
- **창백한 달빛(#a8d0e8)은 가장자리를 스치는 가는 테두리 빛과 눈에만.** 몸 전체를 밝게 칠하지 않아요.
- 따뜻한 색은 **불개의 눈·입 속 불씨**만 (#a8321c, #d0561c 작은 점).
- 보라 2색(#4a3a5e, #6e5a86)은 주인공 전용이라 절대 안 씀.

---

## ① 디자인 공통 꼬리 — `[SPEC]` 자리에 붙여 넣기

```
[SPEC] Strict pixel art for a dark isometric action game. ONE frame, [SIZE]x[SIZE] art pixels, upscaled exactly 8x (every art pixel is a perfect 8x8 block). Facing south-west (lower-left), 3/4 view. Solid #FF00FF background, no text, no effects or glow. Use ONLY the attached 38-color palette; never the two violets #4a3a5e and #6e5a86. COLD, EERIE TONE, one step darker than the previous stage but not pitch black: the body is cold dark grey and deep blue (#1a1420, #2e2a33, #45404a, #615a63, #2f6fb0), with enough mid-grey that the shape still reads; pale moonlight #a8d0e8 ONLY as a thin rim light on one edge and in the eyes; dark silhouette with glowing eyes. NOT cute, NOT chibi: realistic or gaunt, unsettling proportions, no smiles, no big round eyes. 1-pixel darkest outline (#0d0a10), 2-3 hard shading steps. Match ONLY the outline thickness and pixel size of the attached boar, not its colors.
```

## ② 전체 시트 공통 꼬리 — `[SHEET]` 자리에 붙여 넣기

```
[SHEET] ONE PNG laid out as a table: one row per action as listed, left half = facing south-west, right half = facing north-west (BACK 3/4 view, face hidden, looking up-left — never facing right). Solid #FF00FF background, the monster the SAME size in every cell. Leave a WIDE empty gap between rows and between frames: nothing may cross into another row or cell. Any thrown object goes alone in its own extra cell at the end of its row. Every art pixel a perfect 8x8 block, no text, same colors as the design.
```

---

## 1. 물귀신 — 졸개 (48, 떼로 덤빔) · 바뀐 초안

**① 디자인**
```
Design a drowned water ghost (mulgwisin) crawling out of a hole in the ice: a gaunt grey-blue corpse-like figure, soaked ragged white-grey clothes, long wet black hair hanging over the face, thin grasping arms reaching forward, crawling low on the ground. Body about 24 pixels tall. SIZE=48. [SPEC]
```
**② 전체 시트**
```
물귀신 전체 시트. Rows: design 1 / emerge 3 (rises out of a dark ice hole, hands first) / walk 4 (crawling fast on all fours) / windup 2 (rears up, both hands reaching) / attack 3 (grabs forward at the ankles) / hit 1 / death 4 (sinks back down and melts into dark water). [SHEET]
```

## 2. 얼음 손각시 — 사수 (48) · 바뀐 초안

**① 디자인**
```
Design an ice maiden ghost (songaksi): a thin young woman spirit in a faded, frost-covered wedding hanbok, extremely long wet black hair falling to the ground and hiding her face except one pale eye, hands hidden in long sleeves, floating slightly. Silent and chilling. Body about 38 pixels tall. SIZE=48. [SPEC]
```
**② 전체 시트**
```
얼음 손각시 전체 시트. Rows: design 1 / walk 4 (gliding, hair dragging) / windup 2 (her hair lifts and spreads like needles) / attack 3 (hair whips forward, shooting ice needles) plus ONE extra cell with a single ice needle / hit 1 / death 4 (hair falls limp, she fades into frost). [SHEET]
```

## 3. 불개 — 돌진 (48, 2마리 짝)

**① 디자인**
```
Design a fire dog of Kkamak-nara, the land of darkness: a lean, wolf-like black hound almost invisible in the dark, smoky shadow fur, only two burning ember eyes and a mouth glowing with embers inside are clearly visible, long legs, low predatory stance. Body about 34 pixels long. SIZE=48. [SPEC]
```
**② 전체 시트**
```
불개 전체 시트. Rows: design 1 / walk 4 (stalking) / windup 2 (crouches, mouth opening, ember glow) / charge 4 (full sprint, body stretched) / hit 1 / death 4 (dissolves into black smoke, the eyes fade last). [SHEET]
```

## 4. 그슨대 — 방패 (48) · 바뀐 초안

어둠 속에선 커져서 정면을 막고, **달빛 원 안에서는 작게 줄어들어 무방비**가 되는 그림자 거인이에요. 그래서 큰 모습·작은 모습 줄이 따로 있어요.

**① 디자인**
```
Design a geuseundae, a Korean shadow giant spirit: a tall hunched figure made of thick black shadow and tattered dark cloth, very long arms, a featureless head with two small pale eyes, edges dissolving into smoke. Towering and oppressive. Body about 42 pixels tall. SIZE=48. [SPEC]
```
**② 전체 시트**
```
그슨대 전체 시트. Rows: design 1 / walk 4 (tall, slow looming steps) / guard 2 (spreads its long arms in front like a wall) / attack 3 (long arm sweep forward) / shrunk 2 (caught in moonlight: shrinks to half height, cowering, edges burning away) / hit 1 / death 4 (tears apart into black smoke). [SHEET]
```

## 5. 달무리 무녀 — 지원 (48)

**① 디자인**
```
Design a drowned moon shaman: a tall thin woman spirit in a soaked, tattered dark hanbok, long wet black hair covering most of her face, one pale eye visible, holding a shaman's bell rattle (bangul), a faint pale halo ring above her head. Silent and haunting. Body about 40 pixels tall. SIZE=48. [SPEC]
```
**② 전체 시트**
```
달무리 무녀 전체 시트. Rows: design 1 / walk 4 (gliding, feet barely move) / cast 3 (raises the bell, halo brightens) / teleport 3 (fades to a thin dark silhouette and vanishes) / hit 1 / death 4 (sinks down and dissolves like mist). [SHEET]
```

## 6. 까막나라 큰불개 — 엘리트·중간보스 (64)

**① 디자인** (불개보다 확실히 크게)
```
Design an elite great fire dog of Kkamak-nara: a huge black hound the size of a horse, shadow fur like smoke, a jaw full of ember-lit teeth, two burning eyes, a broken chain collar, scars of old moon bites. It is the beast that swallows the moon. Body about 54 pixels long. SIZE=64. [SPEC]
```
**② 전체 시트**
```
큰불개 전체 시트. Rows: design 1 / walk 4 / windup 2 (lowers head, ember breath) / charge 4 / bite 3 (huge jaw lunge, as if swallowing the moon) / howl 2 (head raised, howling) / hit 1 / death 4 (collapses into smoke and embers). [SHEET]
```

## 7. 두 번째 달 — 보스 (128, 제자리에 떠 있음, 남서쪽만)

달 모양이 **초승달 → 반달 → 보름달**로 바뀌는 보스라서 모양별 줄이 따로 있어요.

**① 디자인**
```
Design the Second Moon, a huge dead moon spirit floating in the night sky: a pale cold disk of cracked frozen stone, deep shadowed craters, a gaunt sorrowful-yet-terrifying face carved into it with hollow black eyes and a slack open mouth, faint frost mist around the edge. Mostly dark grey-blue with only the lit edge pale. Body about 110 pixels wide. SIZE=128. [SPEC]
```
**② 전체 시트**
```
두 번째 달 전체 시트. It never moves and only faces the player, so draw ONLY the south-west column. Rows: design 1 / crescent 4 (only a thin lit crescent, the rest of the face in black shadow, eyes faintly visible) / half 4 (half lit, half dark) / full 4 (fully lit, face clear) / windup 2 (eyes glow, mouth opens wider) / hit 1 / death 6 (light drains away, the disk freezes, cracks and shatters). [SHEET]
```

---

## 받으면 확인할 것

- 북서 칸이 오른쪽을 보면, 보라색이 섞이면, 너무 밝으면 → 그대로 올려 주세요. 제가 고쳐요.
- 칸마다 크기가 다르면 → `Same sheet again, but the monster must be the SAME size in every cell.`
- 너무 밝게 나오면 → `Same design, but darker: dark grey-blue body, moonlight only as a thin rim and the eyes.`
- 너무 깜깜해서 모양이 안 보이면 → `Same design, slightly lighter mid-greys so the shape reads.`
