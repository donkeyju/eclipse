# 몬스터 그림 요청 프롬프트 (초안)

> 만든 날: 2026-12-06 · 기준 도감: https://claude.ai/artifact/3Q2MBZHiaxbMqyPgU1Zf8w
> 몬스터 이름·설정은 스토리 정리에 따라 바뀔 수 있어요. 바뀌면 이 파일의 해당 줄만 고치면 돼요.
> 첨부 파일은 모두 GitHub 링크로 받아요 (링크 열기 → 오른쪽 위 다운로드 버튼).
> 그림체 규칙은 `docs/ART_PROMPTS.md` 맨 위 "그림체 기준"과 같아요 (1픽셀 외곽선, 계단식 명암). **단, 팔레트는 2026-12-06부터 38색(eclipse38)이 기본**이에요.

## 가장 쉬운 방법: md를 통째로 주고 이름만 말하기

그림 AI에게 이 파일 전체를 한 번에 "다 그려 줘"라고 하면 잘 안 돼요. 한 번에 그림 한 장만 만들 수 있고, 여러 마리를 한 장에 섞거나 크기·색이 제멋대로 바뀌어요.
대신 **md를 규칙서로 먼저 주고, 그다음엔 이름과 동작만 말하는 방식**은 잘 돼요.

1. 새 대화창에 이 md 파일(GitHub에서 내려받기)과 [38색 팔레트](https://github.com/donkeyju/eclipse/blob/claude/project-thread-nk4g6n/art/palette/eclipse38_palette.png)를 첨부하고, 아래 첫 메시지를 붙여 넣어요.
```
The attached markdown file is the art spec for my game's monsters, and the attached image is the only palette allowed.
Rules for this whole chat:
- Make exactly ONE image per message of mine, for exactly ONE monster.
- When I write "<monster name> <action>", find that monster's [DESCRIPTION] and size in the file, and follow the action table and the [MONSTER SPEC] and [STYLE] blocks exactly.
- "<name> 디자인" = one design frame. After the design, keep that monster's look identical in every later sheet.
- Reply with the image only, no explanation.
Wait for my first request.
```
2. **추천: 한 장짜리 통합본 PNG로 받기.** 디자인이 정해지면 `<이름> 전체 시트` 라고 하고 아래 문장을 붙여요. 받은 한 장을 올려 주면 칸을 잘라서 48픽셀로 정리해 드려요. (zip은 AI가 줄이다가 망가질 때가 있어요)
```
Now draw ALL animations of this monster in ONE PNG laid out as a table: rows = design(1), walk(4), windup(2), attack(3), hit(1), death(4); left half = facing south-west, right half = facing north-west (back 3/4 view, face mostly hidden, facing up-left). Solid #FF00FF background, the monster the SAME size in every cell, clear empty space between frames, no text inside the cells.
```
   한 장씩 따로 받고 싶으면 그다음처럼 짧게만 쓰면 돼요: `박벌레 디자인` → `박벌레 걷기` → `박벌레 예고` → `박벌레 공격` → `박벌레 피격` → `박벌레 쓰러짐`
3. 몬스터가 바뀌면 **새 대화창**에서 1번부터 다시 (한 창에 여러 마리를 그리면 모양이 섞여요).

## 쓰는 방법 (초보용 순서)

1. 그림 도구 대화창을 **몬스터 하나당 하나** 엽니다.
2. **팔레트 견본** [eclipse38_palette.png](https://github.com/donkeyju/eclipse/blob/claude/project-thread-nk4g6n/art/palette/eclipse38_palette.png) (38색) 를 내려받아 첨부합니다. (이 색만 쓰게 하려고)
3. 아래 **디자인 1장 요청**을 붙여 넣어 기본 모습 1칸을 받습니다. 마음에 들 때까지 여기서 고칩니다.
4. 같은 대화창에서, 3번 결과를 첨부한 채로 **동작 시트 요청**을 하나씩 붙여 넣습니다. (모양이 덜 바뀝니다)
5. 받은 그림을 프로젝트 파일 `game/art/monsters/<스테이지>/<이름>/` 에 올리거나 채팅에 바로 붙이고 이 스레드에 알려 주세요. 크기·색·발 위치를 검사하고 30색으로 정리해 드려요.

**먼저 그릴 것 (게임에 바로 넣을 수 있는 순서):** 1스테이지 박벌레 → 씨앗 뱉개 → 굴러박 → 대박 괴물. 이 넷은 지금 게임의 슬라임·궁수·돌격병·보스 자리에 그림만 바꿔 끼우면 돼요.

## 팔레트: 38색이 기본 (2026-12-06 결정)

원래 30색에 물 #2f6fb0·#5aa0d8, 얼음 #a8d0e8, 번개 #f2e060, 바람 #6fb8a0, 꽃 #d87aa0 6색, 그리고 밝은 바람색 #b8e0cc·밝은 꽃색 #f0c0d0 2색을 더한 **38색**을 몬스터·캐릭터·맵 모두의 기본 팔레트로 써요.
- **달 계열** 몬스터: 잿빛 회색 + 물·얼음 3색으로 차갑게.
- **번개·바람·꽃** 색은 몸의 작은 포인트(눈, 무늬, 꽃잎)에만. 빛나는 효과·탄은 게임 이펙트가 따로 그려요.
- 어두운 분위기 규칙은 그대로: 가장 밝은 색(#f2c46a, #f2e060, #a8d0e8, #b8e0cc, #f0c0d0)은 아주 작은 점에만.
- 달 보라 2색(#4a3a5e, #6e5a86)은 여전히 대별왕 전용.

## 공통 규격 (모든 몬스터 요청 끝에 붙이기)

```
[MONSTER SPEC]
- Strict pixel-art monster sprite sheet for an isometric 3/4-view action game.
- Frame size: [SIZE]x[SIZE] art pixels, upscaled exactly 8x with nearest-neighbor (every art pixel is a perfect 8x8 block).
- Frames in one horizontal row, no gaps, no text, solid #FF00FF background.
- Facing south-west (toward the lower-left), unless told otherwise.
- Ground monsters: feet on the row 4 pixels above the bottom, horizontally centered, same spot in every frame.
- Flying monsters: body centered 10 pixels above the feet line; do NOT draw a shadow (the game draws it).
- Same shape, size and colors in every frame. Max 12 colors per monster (elites 14, bosses 20).
- No effects: no slash trails, no glow, no projectiles, no element colors on the body (the game draws them).
[STYLE]
- Use ONLY the colors in the attached 38-color palette image; no other colors.
- Dark night mood, readable silhouette on a dark floor: a 1-pixel lighter rim on the top edge only.
- Shading in 2-3 hard steps, never smooth gradients. No anti-aliasing, blur or noise.
- 1-pixel outline in the darkest palette color (#0d0a10).
- The two moon-violets (#4a3a5e, #6e5a86) are reserved for the hero; never use them.
- Korean folklore creature design, a little cute but menacing; not copied from any existing game.
```

## 크기와 동작

| 종류 | [SIZE] | 몸 크기 (칸 안에서) |
|---|---|---|
| 일반 몬스터 | 48 | 졸개 20~26픽셀, 사수·지원 28~34, 돌진·방패 34~40 |
| 엘리트 | 64 | 같은 몬스터를 1.3배 + 장식 추가 |
| 보스 | 96 | 칸을 거의 채움 (두 번째 해·달은 128) |

동작 시트 (몬스터마다 같은 순서로 요청):

| 순서 | 동작 | 칸 수 | 설명 |
|---|---|---|---|
| 0 | 디자인 | 1 | 기본 자세 1칸. 이게 기준 |
| 1 | 걷기(이동) | 4 | 제자리 걸음/굴러감/날갯짓 |
| 2 | 예고 | 2 | 공격 직전 움츠림 (게임이 빨간 예고선을 따로 그림) |
| 3 | 공격 | 3 | 박치기·쏘기·휘두르기 |
| 4 | 피격 | 1 | 뒤로 젖혀짐 |
| 5 | 쓰러짐 | 4 | 마지막 칸은 사라지기 직전 납작한 모습 |

방향: 먼저 **남서(SW)** 만. 게임에 들어가서 괜찮으면 **북서(NW)** 를 같은 요청에 방향만 바꿔 받아요. 동쪽은 좌우 반전.

### 요청 줄 형식 (이 부분만 바꿔서)

디자인 1장:
```
Design ONE frame of this monster: [DESCRIPTION]. Neutral idle pose. [MONSTER SPEC with SIZE=48]
```
동작 시트 (디자인 그림 첨부):
```
Using the attached monster design exactly, draw its [ACTION] animation, [N] frames. [POSE NOTE] [MONSTER SPEC with SIZE=48]
```
예: `Using the attached monster design exactly, draw its windup animation, 2 frames. Crouches low and pulls back before ramming. [MONSTER SPEC with SIZE=48]`

---

## 프롤로그 — 불타는 마을

**불먹은 장승 (프롤로그 보스, SIZE=96)**
```
A Korean wooden village guardian totem (jangseung) come alive after swallowing fire: tall carved pole body with a grim carved face, bulging eyes and a wide toothy grin, charred black cracks with dull ember-orange glowing inside the cracks, two stubby wooden root-legs, an ink-painted title band on its chest left blank (no letters), wisps of dark smoke as pixel clusters. Heavy, slow, menacing. [MONSTER SPEC with SIZE=96]
```
보스 동작: 디자인 1 / 걷기 4 / 몽둥이 내려찍기(예고 2 + 공격 3) / 불길 뿜기 3 / 분노(몸에 불 붙음) 디자인 1 + 걷기 4 / 피격 1 / 쓰러짐 6

---

## 1스테이지 — 박 넝쿨 길 (풀·박 계열: 어두운 올리브 초록 #3f4a2e + 바랜 갈색 + 박꽃 흰색은 아이보리 #e8c2a0)

| 이름 | 역할 | [DESCRIPTION] |
|---|---|---|
| 박벌레 | 졸개 | `a small gourd-seed bug the size of a fist: pale ivory seed-shaped shell, tiny dark olive legs, two short feelers, beady eyes; scurries in swarms` |
| 씨앗 뱉개 | 사수 | `a gourd-flower bud monster rooted on a short vine stalk: closed ivory petals that open into a round mouth to spit seeds, two leaf arms, dark olive stem` |
| 굴러박 | 돌진 | `a large round gourd with an angry carved face and stubby vine legs; it curls up and rolls to charge; dull ochre-brown rind with darker stripes` |
| 넝쿨손 | 덫 | `a cluster of thorny dark-olive vines bursting from the floor shaped like a grasping hand, no face, three thorny fingers; stationary` (걷기 대신 꿈틀 4칸) |
| 바람까마귀 | 견제 (날아다님) | `a gaunt night crow with ragged grey-black feathers and pale bone beak, wings spread wide to beat gusts of wind; flying` |
| **가시박 왕** | 엘리트 (64) | `an elite giant rolling gourd covered with dark thorn vines and a crown of dried gourd leaves, cracked ivory rind, glowing ember eyes` |

**대박 괴물 (보스, SIZE=96)**
```
A huge gourd monster from the sky vine: a giant cracked ivory-and-ochre gourd body with a jagged mouth full of seeds, thick vine arms and legs, dark olive leaves like a mane, a visible crack line down the middle (it will split in two). [MONSTER SPEC with SIZE=96]
```
추가: 반쪽 박 2종 (SIZE=64) — `left half of the giant gourd monster walking on vine legs, fast melee` / `right half of the giant gourd monster with a seed-spitting mouth`
보스 동작: 디자인 1 / 걷기 4 / 씨앗 난사(예고 2 + 공격 3) / 굴러 돌진(예고 2 + 굴러감 4) / 쪼개짐 5 / 피격 1

---

## 2스테이지 — 천지왕의 궁전 (천둥 계열: 번개 노랑 #f2e060은 작은 점만, 단청 붉은색 #8a2a2a·#a8321c, 금빛 대신 바랜 황토 #b0844a, 회색 돌)

| 이름 | 역할 | [DESCRIPTION] |
|---|---|---|
| 뇌졸 | 졸개 | `a small thunder imp (dokkaebi-like) with a single stubby horn, dark grey skin, a tiny drum tied to its belly, crackle-shaped hair tuft` |
| 천둥북 고수 | 사수 (광역) | `a squat palace drummer spirit in a faded red uniform and black hat, beating a large barrel drum (buk) on a stand with two sticks` |
| 구름말 | 돌진 | `a horse made of dark storm clouds with a grey stone bridle, cloud mane trailing, glowing tiny yellow eye dots` |
| 궁전 창졸 | 방패 | `a heavenly palace guard soldier in faded red and dark grey armor, holding a large rectangular shield with a cloud emblem and a long spear` |
| 뇌고 동자 | 지원 | `a small temple boy spirit in a grey robe carrying a little hand drum, frightened face, runs away a lot` |
| **뇌해태** | 엘리트 (64) | `an elite haetae (Korean palace guardian lion-beast) made of grey stone, a single horn, curly mane, faded red cloud patterns, crackle cracks on its body` |

**해문장·달문장 (보스 둘, 각 SIZE=96)** — 짝이 되게 한 대화창에서 연달아 요청
```
Two palace gate generals that are a matched pair, drawn in the same style and size:
(1) Sun Gate General: tall armored general in rust-red and dull orange armor, a round sun disk on the helmet, wielding a broad sword.
(2) Moon Gate General: tall armored general in ash-grey and icy blue armor, a crescent on the helmet, wielding a long ice spear.
Stern faces, heavy capes. [MONSTER SPEC with SIZE=96]
```
보스 동작(각각): 디자인 1 / 걷기 4 / 휘두르기(예고 2 + 공격 3) / 던지기(달문장) 또는 불칼(해문장) 3 / 분노 1 / 피격 1 / 쓰러짐 5

---

## 3스테이지 — 해 사냥 (해 계열: 녹슨 빨강·짙은 주황 #6e1f1a·#a8321c·#d0561c, 노랑 #f2c46a는 아주 작은 점만)

| 이름 | 역할 | [DESCRIPTION] |
|---|---|---|
| 불똥이 | 졸개 | `a small living ember: a lump of dark red coal with cracks, tiny flame tuft on top, two dot eyes, hops around` |
| 볕살 거울 | 사수 | `an ancient bronze ritual mirror stuck upright in the sand, dull bronze-brown rim with engraved patterns, a dark reflecting face with one small hot spot; stationary` (걷기 대신 흔들림 4칸) |
| 불멧돼지 | 돌진 | `a scorched wild boar with charred black bristles, ember-red cracks along its back, curved bone tusks` |
| 화로 지기 | 지원 | `a hunched desert spirit carrying a large iron brazier of embers on its back, wrapped in rust-red rags, face hidden` |
| 흑점 덩이 | 자폭 | `a round blob of dark molten sun-matter with a black spot in the center, bubbling surface, it swells before exploding` (예고 = 부풀기 3칸) |
| **삼족오** | 엘리트 (64, 날아다님) | `an elite three-legged crow (samjogo), sun bird of Korean myth: black-red feathers, a dull gold sun disk behind its head, three clawed legs, fierce eye` |

**두 번째 해 (보스, SIZE=128)**
```
The second sun as a living boss: a huge dark-red sun disk with a stern ancient face, rings of jagged rust-orange flame rays, cracked surface; three spots on the face can open as black sunspots (weak points). Still a dark scene: only the very center has a few small yellow pixels. It floats and does not walk. [MONSTER SPEC with SIZE=128]
```
보스 동작: 디자인 1 / 떠 있기 4 / 흑점 열림 3 / 햇살 기둥 예고 2 + 공격 3 / 열기 폭발 충전 4 / 피격 1 / 쓰러짐(꺼짐) 6

---

## 4스테이지 — 달 사냥 (달 계열: 잿빛 회색 #45404a·#615a63·#857c80 + 물·얼음 #2f6fb0·#5aa0d8·#a8d0e8)

| 이름 | 역할 | [DESCRIPTION] |
|---|---|---|
| 옥토끼 | 졸개 | `a small frost moon rabbit with ash-white fur with icy blue shading, long ears, cold pale blue eyes, sharp tiny teeth; hops in packs` |
| 방아 토끼 | 사수 (곡사) | `a moon rabbit standing at a wooden mortar with a long pestle (the rabbit pounding rice on the moon), grey fur, ready to fling chunks of ice` |
| 불개 | 돌진 | `a gaunt black dog from the dark kingdom (bulgae) that bites the sun and moon: shaggy soot-black fur, glowing ember-red eyes and mouth, long legs, low hunting pose` |
| 얼음 거북 | 방패 | `a big frozen turtle with a thick pale-blue cracked ice shell, stubby legs, it can pull into its shell` (추가: 웅크림 2칸, 뒤집힘 2칸) |
| 달무리 무녀 | 지원 | `a pale shaman spirit in a grey-white hanbok with long sleeves and a moon-halo headdress, holding a bell rattle, face half hidden by hair` |
| **까막나라 큰불개** | 엘리트 (64) | `an elite giant bulgae fire-dog: huge soot-black wolf-like dog with a mane of dark smoke, ember-red eyes and burning mouth, chains of the dark kingdom on its neck` |

**두 번째 달 (보스, SIZE=128)**
```
The second moon as a living boss: a huge ash-white moon with icy blue shadows and a sorrowful stern face, cracked like ice, floating; draw 3 versions of the same moon face: crescent, half moon, full moon. Cold, silent, dark around it. [MONSTER SPEC with SIZE=128]
```
보스 동작: 모양별 디자인 3 / 떠 있기 4 / 초승달 낫 베기 4 / 반달 얼음 폭풍 예고 2 + 공격 3 / 보름달 얼음 기둥 3 / 지침(그로기) 2 / 쓰러짐 6

---

## 5스테이지 — 서천꽃밭 (섞임: 꽃 색으로 계열 표시 — 붉은 꽃 #a8321c = 해, 푸른 꽃 #5aa0d8 = 달, 노란 꽃 #f2e060 = 천둥, 분홍 #d87aa0 장식)

| 이름 | 역할 | [DESCRIPTION] |
|---|---|---|
| 시든 꽃망울 | 졸개 | `a small wilted flower bud creature with drooping petals and root legs; draw 3 color variants side by side: red, blue, yellow` |
| 꽃가루 사수 | 사수 | `a tall flower spirit with a wide open blossom head that shoots pollen, thin stem body, leaf arms` |
| 해무사 | 돌진·방패 | `an elite sun soldier of the rival prince: dull gold and rust-red armor, a sun disk shield, a plumed helmet, proud stance` |
| 싸움꽃 | 지원 | `a fierce red flower of strife from the western flower garden: jagged red petals like flames, thorny stem, an angry face in the center` |
| 멸망꽃 | 자폭 | `a black withered flower of ruin: drooping black petals, a skull-like seed pod center, dark roots; leaves a curse when it dies` |
| **환생꽃 지기** | 엘리트 (64) | `an elite flower-of-rebirth keeper: a robed garden spirit carrying a glowing white flower of life in its hands, vines wrapped around its body` |

**소별왕 (최종 보스, SIZE=96)** — 주인공 대별왕과 쌍둥이라 **대별왕 그림** [SW_01_idle_DESIGN_x8.png](https://github.com/donkeyju/eclipse/blob/main/art/reference/hero_v2/SW_01_idle_DESIGN_x8.png) 을 같이 첨부하고 요청
```
The hero's twin brother as the final boss, same height, face shape and proportions as the attached hero, but flashy and proud: a dull gold sun crown, rust-red and gold royal robe, long hair tied with a red ribbon, holding a sword. Arrogant expression. Do NOT use the hero's moon-violet colors. [MONSTER SPEC with SIZE=96]
```
보스 동작: 1단계(검술) 디자인 1 / 달리기 6 / 3연타 4·4·5 / 돌진 3 · 2단계 분신은 같은 그림을 게임에서 반투명으로 · 3단계(해의 일격) 충전 4 + 내려치기 4 / 피격 2 / 쓰러짐 6

---

## 정할 것

1. ~~달 몬스터 색~~ → **결정: 38색(eclipse38)을 기본 팔레트로** (2026-12-06).
2. **보스 크기:** 일반 보스 96, 해·달 128로 잡았어요. 휴대폰 화면(780x360)에서 너무 크면 줄일게요.
