# 3스테이지 — 해 사냥 (동쪽 모래벌판): 몬스터 그림 요청문 (바로 붙여 넣기용)

> 만든 날: 2026-12-06 · 몬스터 설계: https://claude.ai/artifact/3Q2MBZHiaxbMqyPgU1Zf8w
> 2스테이지와 같은 방법이에요: **몬스터 하나당 새 대화창 1개 → ① 디자인 1장 → ② 전체 시트 1장(표 모양 PNG)**.
> 다 받으면 이 스레드에 표 그림을 올려 주세요. 칸을 잘라서 게임 크기로 정리해 드려요.

## 매번 첨부할 파일 (GitHub에서 내려받기)

1. 팔레트: [eclipse38_palette.png](https://github.com/donkeyju/eclipse/blob/claude/project-thread-nk4g6n/art/palette/eclipse38_palette.png) — 이 38색만 쓰게 해요
2. 픽셀 크기·외곽선 비교용: [굴러박 걷기](https://github.com/donkeyju/eclipse/blob/main/art/sprites/monsters/s1_gulleobak/SW_walk.png) — **외곽선 두께와 픽셀 크기만** 맞추려고 (귀여운 비율은 따라 하지 말라고 요청문에 적었어요)

## 3스테이지 분위기 — 귀엽지 않게, 무겁게 (사용자 요청)

- 1·2스테이지는 동글동글 귀여운 비율이었지만, **3스테이지부터는 중압감**이 있어야 해요.
- 그래서 모든 요청문에: **귀엽지 않게, 큰 머리·큰 눈 금지, 실제에 가까운 비율(머리는 키의 1/4쯤), 각진 실루엣, 짙은 그림자, 위협적인 표정**을 넣었어요.
- 몸집도 조금 키웠어요 (졸개 20→24, 나머지 30~34 → 36~40픽셀).

## 3스테이지 색 규칙 (요청문에 이미 들어 있어요)

- 해 계열이지만 **화면은 어둡게**: 몸은 **숯검정·탄 갈색(#1a1420, #3a2421, #5a342a)**, 그 위에 **잉걸불 빨강·주황(#a8321c, #d0561c)** 금과 테두리.
- **밝은 주황·노랑(#e8892e, #f2c46a)은 눈·불씨 같은 작은 점에만.** 큰 불길, 광선, 폭발, 김(증발)은 게임이 따로 그려요.
- 보라 2색(#4a3a5e, #6e5a86)은 주인공 전용이라 **절대 안 씀**.

## 2스테이지에서 배운 것 (요청문 꼬리에 이미 넣었어요)

- 해문장 시트는 **줄끼리 붙어 있어서** 자르기가 어려웠어요 → 줄 사이를 넉넉히 비우라고 적었어요.
- 달문장의 던진 창처럼 **날아가는 물건은 그 줄 맨 끝 칸에 따로** 그리게 했어요. 게임에서 따로 날려 보내요.

---

## ① 디자인 요청 공통 꼬리 — 아래 요청문 끝의 `[SPEC]` 자리에 이 문장을 붙여 넣어요

```
[SPEC] Strict pixel art for a dark isometric action game. ONE frame, [SIZE]x[SIZE] art pixels, upscaled exactly 8x (every art pixel is a perfect 8x8 block). Facing south-west (lower-left), 3/4 view. Solid #FF00FF background, no text, no effects or glow. Use ONLY the attached 38-color palette; never the two violets #4a3a5e and #6e5a86. Fire creatures stay DARK: charcoal and burnt-brown bodies with thin ember-red/orange cracks and edges; bright orange/yellow only for tiny eye or ember dots, never large bright areas. 1-pixel darkest outline (#0d0a10), 2-3 hard shading steps, dark night mood. GRIM AND OPPRESSIVE: NOT cute, NOT chibi, NOT a mascot. Realistic proportions (head about 1/4 of the body height), no big round eyes, no smiles, no blush; sharp angular silhouette, gaunt or heavy forms, deep shadows, threatening pose and expression. Match ONLY the outline thickness and pixel size of the attached gourd monster, NOT its cute proportions.
```

## ② 전체 시트 요청 공통 꼬리 — 아래 요청문 끝의 `[SHEET]` 자리에 이 문장을 붙여 넣어요

```
[SHEET] ONE PNG laid out as a table: one row per action as listed, left half = facing south-west, right half = facing north-west (BACK 3/4 view, face hidden, looking up-left — never facing right). Solid #FF00FF background, the monster the SAME size in every cell. Leave a WIDE empty gap between rows and between frames: nothing (weapons, flames, feathers) may cross into another row or cell. Any thrown object goes alone in its own extra cell at the end of its row. No text inside cells, every art pixel a perfect 8x8 block, same colors as the design.
```

---

## 1. 불똥이 — 졸개 (48)

**① 디자인**
```
Design a small scuttling ember husk: the charred, hunched corpse-like body of a fire imp, black cracked skin with ember-red veins, hollow eye sockets with tiny orange glows, thin clawed limbs, wisps of dark-red flame on its back. Feral and creepy. Body about 24 pixels tall. SIZE=48. [SPEC]
```
**② 전체 시트**
```
불똥이 전체 시트. Rows: design 1 / walk 4 (fast low scuttling) / windup 2 (crouches, claws raised, veins glow) / attack 3 (pounces with claws) / hit 1 / death 4 (cracks apart into a small pile of embers). [SHEET]
```

## 2. 볕살 거울 — 사수 (48, 제자리)

**① 디자인**
```
Design a cursed bronze sun mirror rising from the sand: a round tarnished copper mirror held up by a charred, skeletal arm that grows out of the ground, jagged sun-ray spikes around the rim, a single burning eye faintly visible inside the dark mirror face. Eerie and ominous; it has no legs. Body about 38 pixels tall. SIZE=48. [SPEC]
```
**② 전체 시트**
```
볕살 거울 전체 시트. Rows: design 1 / idle 4 (tiny glint moves across the mirror face; it never walks) / windup 2 (mirror center glows dull orange, rim rays light up) / attack 3 (mirror flashes, then dims; no beam, the game draws the beam) / hit 1 / death 4 (mirror cracks and falls off the post). [SHEET]
```

## 3. 불멧돼지 — 돌진 (48)

**① 디자인**
```
Design a fire war boar: a huge scarred wild boar with sooty black hide, burnt patches showing charred ribs, a ridge of smoldering ember-red bristles, long cracked tusks, small furious orange eyes, heavy smoking hooves. Brutal and heavy, realistic boar proportions. Body about 40 pixels long. SIZE=48. [SPEC]
```
**② 전체 시트**
```
불멧돼지 전체 시트. Rows: design 1 / walk 4 (heavy trot) / windup 2 (head low, scraping the ground with a front hoof) / charge 4 (full rush, body low and stretched) / stunned 2 (dazed after hitting a wall, wobbling) / hit 1 / death 4 (collapses, bristles go dark). [SHEET]
```

## 4. 화로 지기 — 지원 (48)

**① 디자인**
```
Design a tall gaunt brazier-keeper: a stooped figure in a long ragged soot-black hooded robe, the face hidden in shadow except two ember eyes, long bony grey arms carrying an iron brazier (hwaro) of dark-red coals hanging on chains. Silent and menacing, like a funeral priest. Body about 40 pixels tall. SIZE=48. [SPEC]
```
**② 전체 시트**
```
화로 지기 전체 시트. Rows: design 1 / walk 4 (shuffling, keeping the brazier close) / cast 3 (raises the brazier high on its chains, coals glow brighter) / broken 2 (holding a cracked empty brazier, hunched and weakened) / hit 1 / death 4 (drops the brazier and crumbles into ash). [SHEET]
```

## 5. 흑점 덩이 — 자폭 (48)

**① 디자인**
```
Design a crawling sunspot mass: a heavy lump of black tar-like burning flesh with a cracked crust, glowing ember-orange fissures, several small mismatched eyes, a wide jagged mouth full of ember teeth. Disgusting and dangerous. Body about 28 pixels tall. SIZE=48. [SPEC]
```
**② 전체 시트**
```
흑점 덩이 전체 시트. Rows: design 1 / walk 4 (slow oozing crawl) / swell 3 (inflates to 1.5x size, cracks brighten — the warning before it explodes) / burst 3 (the crust breaks open into chunks; no explosion flash, the game draws it) / fizzle 4 (deflates and goes grey, as if put out by water) / hit 1. [SHEET]
```

## 6. 삼족오 — 엘리트·중간보스 (64, 날아다님)

**① 디자인** (일반 몬스터보다 확실히 크게)
```
Design an elite samjogo, the legendary three-legged crow of the sun, as a terrifying predator: huge gaunt black crow with ragged soot-black feathers edged in ember red, a long sharp hooked beak, three long taloned legs, a cracked bronze sun halo behind its head, small burning eyes. Flying, wings half open, aggressive pose. Body about 54 pixels wide. SIZE=64. [SPEC]
```
**② 전체 시트**
```
삼족오 전체 시트. It is always flying; keep one empty pixel row under it for the shadow the game draws. Rows: design 1 / fly 4 (wing flaps) / rise 2 (climbs straight up, wings down) / dive 3 (plunges diagonally down, claws first) / feather fan 3 (wings spread wide, throwing feathers) plus ONE extra cell with a single fire feather / hit 1 / death 4 (falls and crumples on the ground). [SHEET]
```

## 7. 두 번째 해 — 보스 (128, 제자리에 떠 있음)

화면 위에 떠 있는 **거대한 해**라서 칸을 **128**로 크게 잡았어요 (초안 — 너무 크면 96으로 줄여요).

**① 디자인**
```
Design the Second Sun, a huge ancient sun-god that floats in the sky and fills the player with dread: a round disk of scorched, cracked stone-like crust over molten fire, a crown of long jagged flame rays (dark red to orange), a terrifying face carved into the disk with hollow deep-set burning eyes and a wide open mouth showing fire inside. Oppressive and godlike, never cheerful or cartoonish; the disk is mostly dark red-brown with orange cracks. Body about 110 pixels wide. SIZE=128. [SPEC]
```
**② 전체 시트** (뒷모습이 필요 없어서 **남서쪽만** 그려요)
```
두 번째 해 전체 시트. It never moves and only faces the player, so draw ONLY the south-west column (no north-west half). Rows: design 1 / idle 4 (rays slowly pulse) / windup 2 (glares, mouth opens) / sunspots 3 (three black spots open on the disk one by one — its weak moment) / blast charge 3 (swells and cracks glow brighter, warning before the screen-wide blast) / hit 1 / death 6 (rays go out, the disk cools to grey stone, cracks and breaks apart). [SHEET]
```

---

## 받으면 확인할 것

- **북서 칸이 오른쪽을 보고 있으면?** → 그대로 올려 주세요. 좌우 반전으로 제가 고쳐요.
- **보라색이 섞여 있거나 너무 밝으면?** → 그대로 올려 주세요. 팔레트로 맞추면서 어둡게 낮춰요.
- **칸마다 크기가 들쭉날쭉하면?** → 그 시트만 다시 요청해요: `Same sheet again, but the monster must be the SAME size in every cell.`
- **줄끼리 붙어 있으면?** → 대부분 제가 떼어 낼 수 있어요. 안 되면 `Same sheet again with much wider gaps between rows.`
- zip 말고 **표 PNG 한 장**으로 받기.
