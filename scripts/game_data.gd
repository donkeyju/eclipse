# game_data.gd
# ---------------------------------------------------------------
# "오토로드(Autoload)" 스크립트입니다.
# 게임이 켜지면 자동으로 하나 만들어지고, 어떤 스크립트에서든
# GameData.xxx 처럼 이름으로 바로 꺼내 쓸 수 있습니다.
# 여기에는 "게임 전체가 같이 쓰는 데이터"를 모아 둡니다.
#   1) 원소(불/번개/물) 정보
#   2) 조합 스킬 표
#   3) 키 설정(입력)
#   4) BM(수익화) 자리 — 아직 가짜(스텁)
# ---------------------------------------------------------------
extends Node

# ===== 1) 원소 정보 =====
# 키(이름표) -> 정보 묶음(딕셔너리)
const ELEMENTS := {
	"fire": {
		"name": "불",
		"color": Color("ff6a2a"),
		"skill": "화염구",
		"desc": "앞으로 불덩이를 던져 폭발.\n맞은 적은 [화상] (지속 피해)",
		"cooldown": 1.2,
	},
	"lightning": {
		"name": "번개",
		"color": Color("ffe14d"),
		"skill": "연쇄 번개",
		"desc": "가까운 적들에게 번개가 튕김.\n맞은 적은 [대전] 상태",
		"cooldown": 2.0,
	},
	"water": {
		"name": "물",
		"color": Color("3fa9ff"),
		"skill": "물결",
		"desc": "주변으로 물결을 퍼뜨려 밀쳐냄.\n맞은 적은 [젖음] (느려짐)",
		"cooldown": 3.0,
	},
}

# ===== 2) 조합 스킬 표 =====
# 원소 두 개를 가지면 R 키로 쓰는 강력한 스킬이 열립니다.
# 키는 두 원소 이름을 알파벳 순서로 "+"로 이은 것입니다. (combo_key 함수 참고)
const COMBOS := {
	"fire+lightning": {
		"name": "플라즈마 폭풍",
		"desc": "하늘에서 불벼락이 연속으로 떨어짐",
		"color": Color("ff9b3d"),
	},
	"fire+water": {
		"name": "증기 폭발",
		"desc": "뜨거운 증기 구름이 적을 계속 태움",
		"color": Color("d9e8f0"),
	},
	"lightning+water": {
		"name": "뇌전 해일",
		"desc": "전기 파도가 퍼지며 적을 기절시킴",
		"color": Color("7ff0ff"),
	},
}
const COMBO_COOLDOWN := 8.0

# ===== 2-2) 신의 축복 (v0.4, 1차 5명) =====
# 방 보상에서 고르는 "패시브 능력". 같은 축복을 또 고르면 레벨이 오름.
# 나중에 신 9명 + 태초의 신 마고할미까지 늘릴 예정.
const BLESSINGS := {
	"cheonji": {"god": "천지왕", "name": "천둥 일격", "color": Color("ffe14d"),
		"desc": "3타째 베기에 낙뢰가 떨어짐\n(번개 피해 %d)", "per_level": 10},
	"chongmyeong": {"god": "총명부인", "name": "물안개 걸음", "color": Color("3fa9ff"),
		"desc": "대시가 끝난 자리에 물결\n(물 피해 %d, 젖음)", "per_level": 7},
	"sun": {"god": "해의 정령", "name": "햇살 칼날", "color": Color("ff6a2a"),
		"desc": "기본 공격이 불 속성\n(화상, 공격력 +%d%%)", "per_level": 10},
	"moon": {"god": "달의 정령", "name": "달빛 보호막", "color": Color("c8d8ff"),
		"desc": "방마다 피해를 %d번 막아 줌", "per_level": 1},
	"samseung": {"god": "삼승할망", "name": "생명의 손길", "color": Color("60e080"),
		"desc": "방을 깰 때마다 체력 %d 회복", "per_level": 8},
}

# 두 원소로 조합표의 키를 만들어 줍니다. 순서가 달라도 같은 키가 나오게 정렬합니다.
func combo_key(a: String, b: String) -> String:
	var pair := [a, b]
	pair.sort()
	return pair[0] + "+" + pair[1]

# 화면에 글자를 직접 그릴 때 쓰는 픽셀 글꼴
var font: Font
var small_font: Font

# 게임 기본 속도 (히트스톱이 끝나면 이 값으로 돌아감. 테스트할 때만 바꿈)
var base_time_scale := 1.0

# 마우스로 조준 중인지 (터치/키보드만 쓰면 false → 이동 방향으로 조준)
var mouse_aim := false


func _ready() -> void:
	font = load("res://fonts/Galmuri11.ttf")
	small_font = load("res://fonts/Galmuri9.ttf")
	_setup_input()
	load_save()


# ===== 3) 키 설정 =====
# 원래는 "프로젝트 설정 > 입력 맵"에서 마우스로 설정하지만,
# 초보자가 실수 없이 쓰도록 코드로 한 번에 등록합니다.
func _setup_input() -> void:
	_add_keys("move_left", [KEY_A, KEY_LEFT])
	_add_keys("move_right", [KEY_D, KEY_RIGHT])
	_add_keys("move_up", [KEY_W, KEY_UP])
	_add_keys("move_down", [KEY_S, KEY_DOWN])
	_add_keys("attack", [KEY_J])
	_add_mouse("attack", MOUSE_BUTTON_LEFT)
	_add_keys("dash", [KEY_SPACE, KEY_SHIFT])
	_add_keys("skill_1", [KEY_Q, KEY_K])
	_add_mouse("skill_1", MOUSE_BUTTON_RIGHT)
	_add_keys("skill_2", [KEY_E, KEY_L])
	_add_keys("combo", [KEY_R, KEY_I])


func _add_keys(action: String, keys: Array) -> void:
	if not InputMap.has_action(action):
		InputMap.add_action(action)
	for k in keys:
		var ev := InputEventKey.new()
		ev.physical_keycode = k
		InputMap.action_add_event(action, ev)


func _add_mouse(action: String, button: MouseButton) -> void:
	if not InputMap.has_action(action):
		InputMap.add_action(action)
	var ev := InputEventMouseButton.new()
	ev.button_index = button
	InputMap.action_add_event(action, ev)


func _input(event: InputEvent) -> void:
	# 마우스를 움직이면 마우스 조준, 화면을 터치하면 이동방향 조준으로 바꿉니다.
	if event is InputEventMouseMotion:
		mouse_aim = true
	elif event is InputEventScreenTouch:
		mouse_aim = false


# ===== 4) BM(수익화) 자리 — 스텁(가짜 동작) =====
# 아직 어떤 BM으로 갈지 정하지 않았습니다. (광고? 스킨 판매? 시즌패스?)
# 그래서 진짜 결제/광고 SDK 없이 "여기에 붙일 예정"이라는 자리만 만들어 둡니다.
# 나중에 정해지면 이 함수들의 속만 바꾸면 됩니다.

# 메타 재화: 한 판이 끝나면 쌓이는 "영혼석". 다음 판에도 남습니다.
var soul_gems := 0

# 상점 예시 (아직 화면 없음, 데이터만)
const SHOP_ITEMS_EXAMPLE := [
	{"id": "skin_red", "name": "붉은 망토 스킨", "price_gems": 200, "real_money": false},
	{"id": "gem_pack_s", "name": "영혼석 500개", "price_krw": 1200, "real_money": true},
	{"id": "start_element_pick", "name": "시작 원소 2개 선택권", "price_gems": 500, "real_money": false},
]


func bm_reward_run_end(rooms_cleared: int, victory: bool) -> int:
	var earned := rooms_cleared * 10 + (50 if victory else 0)
	soul_gems += earned
	save_game()
	return earned


# 광고 보고 부활 — 지금은 광고 없이 바로 성공 처리
func bm_try_ad_revive() -> bool:
	print("[BM 스텁] 여기서 보상형 광고를 띄울 예정. 지금은 바로 성공 처리.")
	return true


# ===== 5) 영구 성장 (v0.4) =====
# 한 판이 끝나도 남는 것들입니다. 로그라이크에서 "다음 판은 조금 더 강하게"를 만들어 줍니다.
#   박씨      : 단계(보스)를 깨면 받는 포인트 → 박씨 나무(영구 능력치)에 심음
#   신물 조각 : 보스를 쓰러뜨리면 떨어짐 → 모으면 새 무기 해금
#   장식      : 영혼석으로 사는 아이템 → 장착하면 영구 능력치 + 겉모습
var baksi := 0                 # 가진 박씨
var tree_levels := {}          # 박씨 나무 칸별 레벨 예: {"hp": 2}
var relic_shards := 0          # 신물 조각
var unlocked_weapons := ["sword"]
var weapon := "sword"          # 지금 고른 무기
var owned_decor := []          # 산 장식 id 목록 (산 것은 자동 장착)

# 박씨 나무: 칸마다 최대 레벨과 레벨당 효과, 박씨 비용
const BAKSI_TREE := {
	"hp":    {"name": "튼튼한 뿌리", "desc": "최대 체력 +10", "max": 5, "cost": 1},
	"power": {"name": "날 선 줄기", "desc": "공격력 +5%", "max": 5, "cost": 1},
	"dash":  {"name": "가벼운 잎", "desc": "대시 쿨타임 -8%", "max": 3, "cost": 1},
	"bloom": {"name": "꽃피는 가지", "desc": "방 클리어 때 체력 +4", "max": 3, "cost": 1},
	"life":  {"name": "열매 하나", "desc": "시작할 때 목숨 +1", "max": 1, "cost": 3},
}

# 무기: 신물 조각을 모으면 열림. (그림은 아직 검 하나 → 창도 검 그림으로 보임)
const WEAPONS := {
	"sword": {"name": "월광검", "desc": "빠른 3연타, 넓은 베기", "shards": 0,
		"dmg": 1.0, "reach": 1.0, "arc": 65.0, "speed": 1.0},
	"spear": {"name": "저승창", "desc": "멀리 찌르기, 좁고 묵직함", "shards": 2,
		"dmg": 1.25, "reach": 1.5, "arc": 25.0, "speed": 0.8},
}

# 장식: 영혼석으로 구매 (재화는 임시로 영혼석. 나중에 바뀔 수 있음)
const DECOR := {
	"crescent": {"name": "초승달 장식", "desc": "최대 체력 +15", "price": 40, "color": Color("e8e4c0")},
	"ribbon":   {"name": "붉은 댕기", "desc": "이동 속도 +8%", "price": 30, "color": Color("d04050")},
	"robe":     {"name": "달빛 두루마기", "desc": "공격력 +8%", "price": 60, "color": Color("7aa0e0")},
}


func tree_level(id: String) -> int:
	return tree_levels.get(id, 0)


func buy_tree(id: String) -> bool:
	var node: Dictionary = BAKSI_TREE[id]
	if tree_level(id) >= node["max"] or baksi < node["cost"]:
		return false
	baksi -= node["cost"]
	tree_levels[id] = tree_level(id) + 1
	save_game()
	return true


func buy_decor(id: String) -> bool:
	if id in owned_decor or soul_gems < DECOR[id]["price"]:
		return false
	soul_gems -= DECOR[id]["price"]
	owned_decor.append(id)
	save_game()
	return true


func try_unlock_weapon(id: String) -> bool:
	if id in unlocked_weapons or relic_shards < WEAPONS[id]["shards"]:
		return false
	relic_shards -= WEAPONS[id]["shards"]
	unlocked_weapons.append(id)
	save_game()
	return true


# ===== 저장/불러오기 =====
const SAVE_PATH := "user://save.cfg"

func save_game() -> void:
	var cfg := ConfigFile.new()
	cfg.set_value("meta", "soul_gems", soul_gems)
	cfg.set_value("meta", "baksi", baksi)
	cfg.set_value("meta", "tree_levels", tree_levels)
	cfg.set_value("meta", "relic_shards", relic_shards)
	cfg.set_value("meta", "unlocked_weapons", unlocked_weapons)
	cfg.set_value("meta", "weapon", weapon)
	cfg.set_value("meta", "owned_decor", owned_decor)
	cfg.save(SAVE_PATH)


func load_save() -> void:
	var cfg := ConfigFile.new()
	if cfg.load(SAVE_PATH) == OK:
		soul_gems = cfg.get_value("meta", "soul_gems", 0)
		baksi = cfg.get_value("meta", "baksi", 0)
		tree_levels = cfg.get_value("meta", "tree_levels", {})
		relic_shards = cfg.get_value("meta", "relic_shards", 0)
		unlocked_weapons = cfg.get_value("meta", "unlocked_weapons", ["sword"])
		weapon = cfg.get_value("meta", "weapon", "sword")
		owned_decor = cfg.get_value("meta", "owned_decor", [])
