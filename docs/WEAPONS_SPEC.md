# 무기 1차 묶음 설계서: 무기 틀 + 저승창 정비 + 천근 활

> 사용자 결정 (2026-12-06): 무기 8개 라인업 확정 방향, 만드는 순서 = **① 무기 틀 + 저승창 정비 + 천근 활** → ② 도깨비 방망이 + 쌍신칼 → ③ 벽력 총통 + 일륜패 → ④ 서천꽃 부채.
> 전체 라인업 문서: https://claude.ai/artifact/D8jmLT8Qf1RHhLQnBqUSHR
> 그림 요청문: `art/weapons/WEAPON_PROMPTS.md` (그림이 없어도 이 설계서대로 먼저 만들 수 있음)

이 묶음은 변경 대기열에서 **4칸**을 씁니다: (가) 무기 틀, (나) 저승창 정비, (다) 천근 활, (라) 무기에 맞춘 스킬(카드 문구 + 화살 수).

---

## (가) 무기 틀: 무기를 "동작 목록이 적힌 표"로

### 왜
지금은 무기가 숫자 4개(dmg·reach·arc·speed)만 다르고, Q는 `if GameData.weapon == "spear"` 로 갈라져 있음.
무기가 8개가 되면 이런 갈림길이 끝없이 늘어나므로, 평타 1·2·3타를 **모양(shape)이 적힌 목록**으로 바꾼다.

### GameData.WEAPONS 새 모양
```gdscript
const WEAPONS := {
	"sword": {"name": "월광검", "desc": "빠른 3연타, 넓은 베기", "shards": 0, "need_boss": "",
		"speed": 1.0, "proc": 1.0,
		"combo": [
			{"shape": "fan", "reach": 36.0, "arc": 80.0, "dmg": 10.0, "knock": 45.0, "anim": "attack1"},
			{"shape": "fan", "reach": 36.0, "arc": 80.0, "dmg": 10.0, "knock": 45.0, "anim": "attack2"},
			{"shape": "fan", "reach": 44.0, "arc": 80.0, "dmg": 18.0, "knock": 240.0, "anim": "attack3", "big": true},
		],
		"q": "spin", "dash_atk": "lunge", "perk": "q_refund"},
	"spear": { ... 아래 (나) },
	"bow":   { ... 아래 (다) },
}
```
- `shape` 4가지만: `fan` 부채꼴(reach, arc) / `line` 긴 네모(len, width) / `circle` 동그라미(radius) / `arrow` 날아가는 화살(speed, range, pierce).
- 앞으로 `spread`(산탄, 총통용)가 하나 더 붙을 예정. 지금은 만들지 않아도 됨.
- `proc` = 한 번 칠 때 쌓이는 원소 양 배수. `strike()` 에서 원소 상태 쌓을 때 곱함 (검 1.0, 창 1.2, 활 0.7).
- `need_boss` = 이 장 보스를 한 번이라도 잡아야 무쇠 장인이 팔아 줌. `GameData.boss_kills_by_stage`(새로 저장) 로 확인. 값: "" / "s0"(프롤로그) / "s1" / "s2" …
- 저장 파일에 이미 `weapon = "spear"` 가 있는 사람도 그대로 동작해야 함.

### player.gd 바꿀 곳
1. `_melee_attack()` → 이름을 `_basic_attack()` 으로 (무기 공용이므로 칼 이름을 쓰지 않음). 콤보 칸 수 = `weapon["combo"].size()` (지금은 3으로 고정).
2. `_melee_hit(step, aim)` → `_basic_hit(step, aim)`. 안에서 `combo[step]["shape"]` 에 따라 맞는 적 목록을 만듦:
   - `fan`: 지금 코드 그대로 (hugging 판정 포함)
   - `line`: `_dash_attack()` 에 이미 있는 "선에 가까운 적" 계산을 함수로 꺼내서 재사용 (`_enemies_in_line(start, dir, len, width)`)
   - `circle`: 거리만
   - `arrow`: 적을 바로 고르지 않고 `Projectile` 을 쏨 (team "player", `from_basic = true` 표시). 화살이 맞았을 때 아래 "맞은 적 처리"를 부름.
3. **맞은 적 처리를 한 함수로**: 지금 `_melee_hit` 안의 `extra` 계산(spring_slash, gust_slash, moon_edge, reaper_edge, swift_cut, shadow_step) + `chain_slash` 번개 + 불 피해 추가를 `_on_basic_hit(e, dmg, el, knock)` 로 꺼냄. 근접이든 화살이든 이 함수를 부름 → **축복 코드는 무기를 몰라도 됨**.
4. 범위 보너스(`bonus("range")`): fan·circle = 거리×, line = 길이×, **arrow = 화살 수** (아래 (라) 참고).
5. Q: `cast_q()` 안의 무기 갈림을 `match weapon["q"]` 로 바꾸고 기술마다 함수 하나 (`_q_spin()`, `_q_dash_thrust()`, `_q_volley()`).
   Q 강화 축복(whirl_spin 끌어당김, chain_spin 묶기, petal_spin 개화, thunder_spin 기절, rock_slam 충격파)은 **"Q에 맞은 적 목록"** 을 받는 `_on_q_hit(list, center)` 로 옮김. 끌어당김·충격파 중심 = Q가 끝난 자리(center).
6. 대시 공격: `match weapon["dash_atk"]` (`lunge` = 지금 것, `long_lunge` = 창, `back_shot` = 활).
7. HUD Q 이름: hud.gd 162줄 `"저승창 돌진" if ... else "회전 베기"` → `WEAPONS[id]["q_name"]` 로.
8. 그림: `art/sprites/weapons/<무기>/<SW|NW>/attack1.png …` 가 있으면 그걸, 없으면 지금 검 그림(`daebyeol_SW/03_attack1_SW.png` …)을 씀. `_load_sheets()` 를 무기 id별로 묶어 읽게(`sheets["spear/attack1@NW"]` 같은 키).

### 월광검 특성 (perk `q_refund`)
- 3타가 적을 1명 이상 맞히면 `q_cd -= 0.5` (한 번 휘두름에 한 번만).

### 확인할 것
- 월광검 손맛이 지금과 똑같아야 함 (숫자 그대로 옮김). HUGTEST(붙은 적 맞기) 10/10 유지.
- 원소 축복 35개가 무기를 바꿔도 다 동작 (dev 모드 "모두 열기" → 창/활로 한 판).

---

## (나) 저승창 정비

| 항목 | 값 |
|---|---|
| 이름 / 설명 | 저승창 / "멀리 찌르기, 창끝에 맞히면 강함" |
| 여는 조건 | 신물 조각 2 + 프롤로그 보스(불먹은 장승) 처치 |
| speed / proc | 0.8 / 1.2 |
| 1타 | `line` len 60, width 12, dmg 12, knock 60 |
| 2타 | `line` len 60, width 12, dmg 12, knock 60 |
| 3타 | `fan` reach 50, arc 90(반원), dmg 22, knock 240, big |
| Q `dash_thrust` (이름 "저승창 돌진") | 지금 코드 그대로: 앞으로 60 이동하며 길이 70 찌르기, 26 피해 |
| 대시 공격 `long_lunge` | 지금 대시 공격보다 길게: 앞으로 34 이동, 길이 64 찌르기, 18 피해 |
| 특성 `tip_bonus` | `line` 타격에서 맞은 적이 길이의 **끝 30%** 안이면 피해 ×1.3 + 작은 "칭" 효과(흰 점 반짝, 효과음 hit 높은 음) |

- 땅 궤적: `line` 은 지금 `thrust` 효과(대시 공격용)를 len 맞춰 재사용. `fan` 3타는 지금 `slash` 효과.
- 그림 오기 전에는 1·2타 = 검 attack2 그림, 3타 = 검 attack3 그림.

---

## (다) 천근 활 (새 무기)

| 항목 | 값 |
|---|---|
| 이름 / 설명 | 천근 활 / "멀리서 쏘기, 꾹 눌러 모아 쏘기" |
| 여는 조건 | 신물 조각 4 + 2장 보스(해문장·달문장) 처치 |
| speed / proc | 1.0 / 0.7 |
| 1타 | `arrow` speed 260, range 200, radius 3, dmg 8, pierce 0 |
| 2타 | `arrow` 같음 |
| 3타 | `arrow` speed 300, range 220, radius 5, dmg 16, pierce 1, knock 160, big ("굵은 화살") |
| Q `volley` (이름 "부채살 쏘기") | 앞쪽 60도 부채꼴로 화살 5발 (각 dmg 10, range 160). Q 강화 축복은 맞은 적마다 |
| 대시 공격 `back_shot` | 대시 방향 **반대쪽**(=조준 방향)으로 화살 1발 dmg 14, 쏘면서 뒤로 16 밀려남 |
| 특성 `charge_shot` | 공격 버튼을 **0.35초 넘게 누르고 있으면** 모으기 시작(최대 1.0초). 떼면 모아 쏘기: dmg 8→**30**(모은 비율로), pierce 무한, radius 5, 다 모으면 하얀 반짝 + 효과음 |
| 특성 `sun_moon_bane` | 해·달 계열 적에게 피해 +20%: 지금은 `sun_gen`, `moon_gen` (나중에 두 번째 해·두 번째 달·소별왕). enemy.gd 에 `CELESTIAL_KINDS` 목록 하나 만들기 |

### 주의: "꾹 누르기"
- 지금은 공격 버튼을 누르고 있으면 자동으로 계속 휘두름(player.gd 423줄 `Input.is_action_pressed("attack")`).
- **활만**: 누르고 0.35초 안에 떼면 = 보통 화살(콤보), 0.35초 넘게 누르면 = 모으기. 모으는 동안 이동 속도 ×0.5. 다른 무기는 지금처럼 자동 연타.
- 휴대폰 공격 버튼도 같은 입력이므로 그대로 동작해야 함 (touch_controls.gd 확인).
- 모으는 동안 주인공 발밑에 조준선(점선, 사거리 길이)을 그려 줌.

### 화살 처리
- `Projectile` 재사용: team "player", element = `attack_element()`, `from_basic = true`. 화살이 적에게 닿으면 `player._on_basic_hit(e, dmg, el, knock)` 호출 → 평타 축복이 그대로 붙음.
- 화살은 벽·조형물에 박히면 사라짐 (room_map 충돌, 지금 적 탄과 같은 방식). 항아리·상자도 깸.
- 그림 오기 전 화살 = 코드로 그린 가는 선 4px (흰색, 원소가 있으면 원소 색).
- 조준 보정: 지금 근접 조준 보정(55도)을 그대로 쓰되, 거리 200까지의 적을 찾음.

### 균형 메모 (첫 시험값)
- 활 평타 DPS ≈ 검의 75%, 대신 사거리 5배. 모아 쏘기 꽉 채우면 검 3타의 1.7배.
- 원소 상태가 화살 1발마다 쌓이므로 proc 0.7.

---

## (라) 무기에 맞춘 스킬: 카드 문구 + 원거리 화살 수

사용자 결정 (2026-12-06): "무기에 맞게 바꾸는 게 맞아 보여" + "원거리 무기는 투사체 수가 중요하니, 근거리 능력치 중 투사체 수로 바꿀 수 있는 걸 찾아 줘".

### 1. 범위 보너스 → 원거리 무기에선 화살 수
지금 축복의 `bonus.range` 는 Lv마다 8% (햇살 칼날만 20%). 근접 무기는 그대로 범위, **활(나중에 총통)은 같은 숫자를 화살 수로** 읽음.

| 근접 무기 | 활 | 총통 (나중) |
|---|---|---|
| 평타 범위 +N% | 평타 화살 수 = 1 + floor(N / 20), 최대 5발 | 산탄 알 수 = 5 + floor(N / 20), 최대 9알 |

- 예: 원소 하나 Lv3 (24%) → 2발, Lv5 (40%) → 3발. 햇살 칼날 Lv5 (100%) 혼자서도 최대 5발.
- 추가 화살은 가운데 화살 양옆으로 10도씩 벌어지고, **추가 화살 하나하나는 피해 60%** (한 적에게 다 맞으면 너무 세지 않게). 원소 상태도 화살마다 쌓이지만 proc 0.7 그대로.
- 3타 굵은 화살·모아 쏘기도 같은 수로 나감 (모아 쏘기 추가 화살은 관통 1).
- Q 부채살: 기본 5발 + floor(N / 40) (최대 7발).
- 카드에는 무기에 맞춰 "평타 화살 +1 (Lv3부터)" 처럼 보여 줌.

### 2. 카드 이름·설명을 무기에 맞게
- 축복 데이터에 무기별 바꿀 말만 적는 표 하나: `BOON_WORDS = {"bow": {"베기": "화살", "평타 범위": "평타 화살 수"}, "spear": {"베기": "찌르기"}}`.
- 카드·HUD·문 아이콘 설명을 그릴 때 지금 무기의 표로 낱말만 바꿈. 예: 활을 들면 "불 베기 → 불 화살: 화살에 맞은 적이 불탐", 창이면 "불 찌르기".
- 효과 숫자와 동작은 그대로. 이름만 바뀜 → 저장·궁극기 조건(Lv5)에는 영향 없음.
- 무기마다 어색한 카드가 없는지 dev 모드 "모두 열기"로 카드 35장을 무기 3개로 한 번씩 넘겨 보기.

## 무쇠 장인 대화창
- 무기 목록 8칸을 다 보여 주되, 아직 설계만 된 무기(방망이·신칼·총통·방패·부채)는 "???" 실루엣 + "아직 소문만 들었다." (만들 때 하나씩 열기)
- 잠긴 무기: "신물 조각 N개 · OO 보스를 쓰러뜨린 뒤" 처럼 필요한 것만 보여 줌.
- 장인 대사 예: 창 "장승 밑에서 저승 쇠를 주웠다고?", 활 "수문장 깃털로 시위를 맸다. 해를 쏜 활이야."
