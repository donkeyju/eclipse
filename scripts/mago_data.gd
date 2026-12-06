# mago_data.gd
# ---------------------------------------------------------------
# v0.9: 마고할미 방의 보상 8가지와 저주 8가지.
# 마고할미가 내미는 선택지 하나 = "매혹적인 보상 1개 + 저주 1개" (무작위로 짝지음)
#   rooms = 저주가 이어지는 방 개수 (-1 = 이번 판 끝까지)
# ---------------------------------------------------------------
class_name MagoData

const REWARDS := {
	"element2":  {"name": "원소의 힘 두 번",     "desc": "원소 보상을 두 번 연달아 고름"},
	"bless2":    {"name": "축복 두 번",          "desc": "삼승할망·꽃감관의 축복을 두 번 고름"},
	"skill_up2": {"name": "스킬 두 개 강화",     "desc": "가진 스킬 2개가 Lv+1"},
	"coins":     {"name": "엽전 200 + 박씨",     "desc": "엽전 200닢, 박씨 1알"},
	"maxhp":     {"name": "튼튼한 몸",           "desc": "최대 체력 +30 (이번 판)"},
	"dash_plus": {"name": "바람 같은 발",        "desc": "대시 +1회 (이번 판)"},
	"shard":     {"name": "신물 조각",           "desc": "신물 조각 +1 (무기 해금 재료)"},
	"extra_gate":{"name": "갈림길 하나 더",      "desc": "이번 단계 동안 보상 문 +1"},
}

const CURSES := {
	"dmg_up":       {"name": "받는 피해 +25%",   "rooms": 3},
	"no_heal":      {"name": "회복 안 됨",       "rooms": 3},
	"maxhp_down":   {"name": "최대 체력 -20",    "rooms": -1},
	"dash_one":     {"name": "대시 1번만",       "rooms": 3},
	"no_coins":     {"name": "엽전 못 얻음",     "rooms": 4},
	"enemy_fast":   {"name": "적 속도 +20%",     "rooms": 3},
	"more_enemies": {"name": "방마다 적 +2",     "rooms": 3},
	"hide_gates":   {"name": "보상 문 그림 숨김", "rooms": 3},
}

# 서로 안 맞는 짝 (보상 → 저주). 이런 짝이 나오면 저주를 다시 뽑음
const CONFLICTS := {
	"dash_plus": ["dash_one"],
	"coins": ["no_coins"],
	"maxhp": ["maxhp_down"],
	"bless2": ["no_heal"],
	"extra_gate": ["hide_gates"],
}


# 저주 설명 한 줄 ("받는 피해 +25% (방 3개)")
static func curse_text(id: String) -> String:
	var c: Dictionary = CURSES[id]
	if c["rooms"] < 0:
		return "%s (이번 판)" % c["name"]
	return "%s (방 %d개)" % [c["name"], c["rooms"]]


# 선택지 n개 만들기: 선택지끼리 보상은 겹치지 않고, 저주는 보상과 맞지 않으면 다시 뽑음
# can_upgrade = 업그레이드할 스킬이 2개 이상 있는지 (없으면 "스킬 두 개 강화"는 빼기)
static func make_options(n: int, can_upgrade: bool) -> Array:
	var rewards: Array = REWARDS.keys()
	if not can_upgrade:
		rewards.erase("skill_up2")
	rewards.shuffle()
	var out := []
	for i in mini(n, rewards.size()):
		var r: String = rewards[i]
		var curses: Array = CURSES.keys()
		curses.shuffle()
		var c: String = curses[0]
		for cand in curses:
			if not cand in CONFLICTS.get(r, []):
				c = cand
				break
		out.append({"reward": r, "curse": c})
	return out
