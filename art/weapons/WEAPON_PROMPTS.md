# 무기 그림 요청문 (1차: 저승창 · 천근 활)

> 설계서: `docs/WEAPONS_SPEC.md` · 전체 라인업: https://claude.ai/artifact/D8jmLT8Qf1RHhLQnBqUSHR
> 그림이 없어도 게임은 먼저 만들 수 있어요 (검 그림을 빌려 씀). 그림이 오면 갈아 끼웁니다.

## 무엇이 필요한가

서기·달리기·대시·피격·쓰러짐은 **지금 대별왕 그림을 모든 무기가 같이** 써요. 무기마다 새로 필요한 것은:

| 무기 | 공격 동작 (SW·NW 각각) | 소품 |
|---|---|---|
| 저승창 | 1타 찌르기(4칸) · 2타 찌르기(4칸) · 3타 반원 휩쓸기(5칸) · Q 돌진 찌르기(4칸) | 무기 그림 1 |
| 천근 활 | 1타 쏘기(4칸) · 2타 쏘기(4칸) · 3타 굵은 화살(5칸) · 모아 당기기(3칸, 마지막 칸 유지) · Q 부채살 쏘기(4칸) | 무기 그림 1, 화살 2종 |

## 쓰는 방법 (초보용 순서)

1. 그림 도구 대화창을 **무기 하나당 하나** 엽니다.
2. 아래 파일 4개를 내려받아 첨부합니다 (GitHub 링크, 각 페이지의 다운로드 버튼):
   - 팔레트 38색: https://github.com/donkeyju/eclipse/blob/main/art/palette/eclipse38_palette.png
   - 대별왕 서기 (앞): https://github.com/donkeyju/eclipse/blob/main/art/sprites/daebyeol_SW/01_idle_SW_192x48.png
   - 대별왕 1타 (앞): https://github.com/donkeyju/eclipse/blob/main/art/sprites/daebyeol_SW/03_attack1_SW.png
   - 대별왕 1타 (뒤): https://github.com/donkeyju/eclipse/blob/main/art/sprites/daebyeol_NW/03_attack1_NW.png
3. **첫 메시지**(아래)를 붙여 넣고 → `무기 그림` → `전체 시트` 순서로 요청합니다.
4. 받은 한 장을 이 스레드에 올려 주세요. 칸을 잘라 48픽셀·38색으로 정리해서 `art/sprites/weapons/<무기>/` 에 넣어 드려요.

## 첫 메시지 (무기마다 새 대화창에서)

```
The attached images are: (1) the only palette allowed, (2)-(4) my game's hero, 대별왕, a shabby young Korean myth hero, as 48x48 pixel-art frames (idle facing south-west, attack facing south-west, attack facing north-west).
I need his attack animations with a NEW weapon. Keep his body, face, hair, clothes and colors EXACTLY as in the attached frames; only the weapon and the pose change.
Rules for this whole chat:
- One image per message of mine.
- "무기 그림" = the weapon alone, one 48x48 frame, grip centered at (24,24), lying diagonally pointing up-right.
- "전체 시트" = all animations in ONE PNG laid out as a table (see the weapon's row list); left half = facing south-west, right half = facing north-west (back 3/4 view, face mostly hidden). Solid #FF00FF background, the hero the SAME size in every cell, clear empty space between frames, no text inside the cells.
- Reply with the image only.
Weapon for this chat: [WEAPON]
[HERO WEAPON SPEC]
[STYLE]
```

## 무기별 [WEAPON]

### 저승창
```
저승창 (Underworld Spear): a long plain spear as tall as 1.3x the hero, dark iron shaft wrapped with faded grey cloth near the grip, a narrow leaf-shaped blade of dull blackened iron with one thin pale-cyan line (#a8d0e8) along its edge, a small tattered dark-red tassel under the blade. Shabby, old, heavy.
Rows of the 전체 시트:
1. weapon held at rest (1 frame)
2. attack 1 - straight thrust forward, both hands, front foot steps in (4 frames: pull back, lunge, full extension, recover)
3. attack 2 - second thrust, slightly lower, other foot forward (4 frames)
4. attack 3 - wide half-circle sweep from right to left at waist height, body turning (5 frames: wind-up, sweep start, middle, end, hold)
5. Q skill - running charge thrust: body low and stretched forward, spear fully extended (4 frames)
```

### 천근 활
```
천근 활 (Thousand-Weight Bow): the legendary bow the hero uses to shoot down the extra suns and moons. A tall recurved Korean horn bow (gakgung shape), dark wood with faded bone-white tips, the grip wrapped in old grey cloth, a thin string. A simple quiver with 4 arrows on his back (dark wood shafts, grey fletching). Shabby but sacred.
Rows of the 전체 시트:
1. bow held at rest, low at his side (1 frame)
2. attack 1 - quick shot: raise bow, draw, release, bow snaps forward (4 frames)
3. attack 2 - second quick shot with a small side step (4 frames)
4. attack 3 - heavy shot: deep draw with back leaning, release with recoil (5 frames)
5. charge - full draw held: frames 1-2 drawing, frame 3 = fully drawn pose that the game holds (3 frames)
6. Q skill - fan shot: draws three arrows at once and releases them in a fan (4 frames)
Also, in the bottom row: one normal arrow and one thicker glowing-less heavy arrow, each lying horizontally pointing right, 16x16 frames.
```

## [HERO WEAPON SPEC]
```
[HERO WEAPON SPEC]
- Strict pixel-art sprite frames for an isometric 3/4-view action game.
- Frame size: 48x48 art pixels, upscaled exactly 8x with nearest-neighbor (every art pixel is a perfect 8x8 block).
- Feet on the row 4 pixels above the bottom, horizontally centered, same spot in every frame (lunges may move the front foot only).
- The hero is about 36-40 pixels tall, same proportions as the attached frames.
- The weapon may stick out of the 48x48 cell edge only if unavoidable; prefer keeping it inside.
- No effects: no slash trails, no glow, no flying arrows in the attack frames, no element colors (the game draws them).
```

## [STYLE]
```
[STYLE]
- Strict pixel art. Use ONLY the colors in the attached 38-color palette image; no other colors.
- Dark night mood. Brightest colors only as tiny highlights.
- Shading in 2-3 hard steps, never smooth gradients. No anti-aliasing, blur, glow halos or noise.
- 1-pixel outline in the darkest palette color (#0d0a10).
- The two moon-violets (#4a3a5e, #6e5a86) are reserved for the hero; do not use them on the weapon.
```
