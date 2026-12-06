# 2스테이지 — 천지왕의 궁전: 몬스터 그림 요청문 (바로 붙여 넣기용)

> 만든 날: 2026-12-06 · 몬스터 설계: https://claude.ai/artifact/3Q2MBZHiaxbMqyPgU1Zf8w
> 1스테이지에서 잘 됐던 방법을 그대로 넣었어요: **몬스터 하나당 새 대화창 1개 → ① 디자인 1장 → ② 전체 시트 1장(표 모양 PNG)**.
> 다 받으면 이 스레드에 표 그림을 올려 주세요. 칸을 잘라서 게임 크기로 정리해 드려요.

## 매번 첨부할 파일 (GitHub에서 내려받기)

1. 팔레트: [eclipse38_palette.png](https://github.com/donkeyju/eclipse/blob/claude/project-thread-nk4g6n/art/palette/eclipse38_palette.png) — 이 38색만 쓰게 해요
2. 그림체·크기 비교용: [굴러박 걷기](https://github.com/donkeyju/eclipse/blob/main/art/sprites/monsters/s1_gulleobak/SW_walk.png) — 1스테이지와 같은 그림체로 맞추려고

## 2스테이지 색 규칙 (요청문에 이미 들어 있어요)

- 천둥 계열: 몸은 **어두운 회색 돌·바랜 단청 빨강(#8a2a2a, #a8321c)·바랜 황토(#b0844a)**.
- **번개 노랑(#f2e060)은 눈·무늬의 작은 점에만.** 번쩍이는 번개 효과는 게임이 따로 그려요.
- 보라 2색(#4a3a5e, #6e5a86)은 주인공 전용이라 **절대 안 씀** (바람까마귀 때처럼 보라가 나오면 회색으로 바꿔요).

---

## ① 디자인 요청 공통 꼬리 — 아래 요청문 끝의 `[SPEC]` 자리에 이 문장을 붙여 넣어요

```
[SPEC] Strict pixel art for a dark isometric action game. ONE frame, [SIZE]x[SIZE] art pixels, upscaled exactly 8x (every art pixel is a perfect 8x8 block). Facing south-west (lower-left), 3/4 view. Solid #FF00FF background, no text, no effects or glow. Use ONLY the attached 38-color palette; never the two violets #4a3a5e and #6e5a86. 1-pixel darkest outline (#0d0a10), 2-3 hard shading steps, dark night mood, same art style as the attached gourd monster.
```

## ② 전체 시트 요청 공통 꼬리 — 아래 요청문 끝의 `[SHEET]` 자리에 이 문장을 붙여 넣어요

```
[SHEET] ONE PNG laid out as a table: one row per action as listed, left half = facing south-west, right half = facing north-west (BACK 3/4 view, face hidden, looking up-left — never facing right). Solid #FF00FF background, the monster the SAME size in every cell, clear empty space between frames, no text inside cells, every art pixel a perfect 8x8 block, same colors as the design.
```

---

## 1. 뇌졸 — 졸개 (48)

**① 디자인**
```
Design a small thunder imp, a Korean dokkaebi-like palace goblin: dark grey stone-like skin, one stubby horn, a tiny barrel drum tied to its belly, a jagged crackle-shaped hair tuft, two tiny yellow eye dots, mischievous grin. Body about 22 pixels tall. SIZE=48. [SPEC]
```
**② 전체 시트**
```
뇌졸 전체 시트. Rows: design 1 / walk 4 (scurrying) / windup 2 (crouch, drum glows dimly) / attack 3 (headbutt lunge) / hit 1 / death 4 (crumbles into stone bits). [SHEET]
```

## 2. 천둥북 고수 — 사수·광역 (48, 제자리)

**① 디자인**
```
Design a squat palace drummer spirit: faded red uniform, black gat-like hat, grey face with a stern frown, standing behind a large barrel drum (buk) on a small wooden stand, holding two drumsticks. The drum is part of the sprite. Body about 32 pixels tall. SIZE=48. [SPEC]
```
**② 전체 시트**
```
천둥북 고수 전체 시트. Rows: design 1 / idle 4 (sways in place, sticks bob; it does not walk) / windup 2 (both sticks raised high) / attack 3 (big drum hit: sticks down, drum skin dented) / hit 1 / death 4 (falls behind the drum, drum tips over). [SHEET]
```

## 3. 구름말 — 돌진 (48)

**① 디자인**
```
Design a horse made of dark storm clouds: grey-black cloud body with lumpy edges, a grey stone bridle and bit, cloud mane trailing back, tiny yellow eye dots, short cloud legs. Body about 36 pixels long. SIZE=48. [SPEC]
```
**② 전체 시트**
```
구름말 전체 시트. Rows: design 1 / walk 4 (trot) / windup 2 (rears up, front legs high) / charge 4 (full gallop, body stretched low and long) / hit 1 / death 4 (dissolves into small cloud puffs). [SHEET]
```

## 4. 궁전 창졸 — 방패 (48)

**① 디자인**
```
Design a heavenly palace guard soldier: faded red and dark grey lamellar armor, a round helmet, a large rectangular wooden shield with a faded cloud emblem held in front, a long spear held upright behind the shield. Body about 38 pixels tall. SIZE=48. [SPEC]
```
**② 전체 시트**
```
궁전 창졸 전체 시트. Rows: design 1 / walk 4 (shield always in front) / windup 2 (pulls spear back behind the shield) / attack 3 (long spear thrust past the shield) / shield down 2 (stunned: shield lowered, body open) / hit 1 / death 4. [SHEET]
```

## 5. 뇌고 동자 — 지원 (48, 도망 다님)

**① 디자인**
```
Design a small timid temple boy spirit: grey robe with faded red trim, shaved head with a tiny topknot, big worried eyes, holding a little hand drum (sogo) with one stick. Body about 26 pixels tall. SIZE=48. [SPEC]
```
**② 전체 시트**
```
뇌고 동자 전체 시트. Rows: design 1 / run 4 (fleeing, looking back over the shoulder) / cast 3 (raises the hand drum and taps it, used to shield allies) / hit 1 / death 4. [SHEET]
```

## 6. 뇌해태 — 엘리트·중간보스 (64)

**① 디자인** (1스테이지 엘리트처럼 일반 몬스터보다 확실히 크게)
```
Design an elite haetae, the Korean palace guardian lion-beast, made of grey stone: one horn on the forehead, curly carved mane, faded red cloud patterns painted on its body, thin glowing yellow crack lines (tiny pixels only), heavy paws. Big and menacing. Body about 50 pixels tall. SIZE=64. [SPEC]
```
**② 전체 시트**
```
뇌해태 전체 시트. Rows: design 1 / walk 4 / windup 2 (lowers head, horn forward) / charge 4 (horn-first rush) / hit 1 / death 4 (cracks and breaks into stone pieces). [SHEET]
```

## 7. 해문장·달문장 — 보스 둘 (각 96)

둘이 **한 쌍**이라 **같은 대화창**에서 해문장 → 달문장 순서로 받으세요 (크기·그림체가 맞게).

**① 디자인 (해문장)**
```
Design the Sun Gate General, a tall palace gate guardian general: rust-red and dull orange lamellar armor, a round sun disk on the helmet, heavy dark cape, stern face with a black beard, wielding a broad sword. Body about 80 pixels tall. SIZE=96. [SPEC]
```
**① 디자인 (달문장)** — 해문장 그림을 첨부한 채로
```
Design his matching partner, the Moon Gate General, same height, build and art style as the attached Sun Gate General: ash-grey and icy blue (#2f6fb0, #5aa0d8, #a8d0e8) lamellar armor, a crescent moon on the helmet, pale grey cape, calm cold face, wielding a long ice spear. Body about 80 pixels tall. SIZE=96. [SPEC]
```
**② 전체 시트 (해문장)**
```
해문장 전체 시트. Rows: design 1 / walk 4 / windup 2 (sword raised overhead) / slash 3 (big downward cut) / fire sword 3 (sword swept low along the ground) / enraged 1 (cape flaring, eyes glowing) / hit 1 / death 5 (kneels, then falls). [SHEET]
```
**② 전체 시트 (달문장)**
```
달문장 전체 시트. Rows: design 1 / walk 4 / windup 2 (spear pulled back) / thrust 3 (long spear stab) / throw 3 (hurls an ice spear) / enraged 1 / hit 1 / death 5 (kneels, then falls). [SHEET]
```

---

## 받으면 확인할 것 (1스테이지에서 자주 틀렸던 것)

- **북서 칸이 오른쪽을 보고 있으면?** → 그대로 올려 주세요. 좌우 반전으로 제가 고쳐요.
- **보라색이 섞여 있으면?** → 그대로 올려 주세요. 회색으로 바꿔요.
- **칸마다 크기가 들쭉날쭉하면?** → 그 시트만 다시 요청해요: `Same sheet again, but the monster must be the SAME size in every cell.`
- zip 말고 **표 PNG 한 장**으로 받기.
