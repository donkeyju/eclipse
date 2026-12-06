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

# ===== 1) 원소 정보 (v0.5: 원소 = 신이 빌려주는 힘) =====
const ELEMENTS := {
	"fire": {"name": "불", "god": "해의 정령", "color": Color("ff6a2a"),
		"branches": ["화염", "햇빛", "폭염"]},
	"lightning": {"name": "번개", "god": "천지왕", "color": Color("ffe14d"),
		"branches": ["뇌전", "천둥", "질풍"]},
	"water": {"name": "물", "god": "총명부인", "color": Color("3fa9ff"),
		"branches": ["물결", "안개", "샘"]},
}

# ===== 2) 원소 강화(축복) 목록 =====
# 대부분은 "평타(기본 공격)를 바꾸는 효과". Q·E·대시를 바꾸는 것은 원소마다 몇 개만.
#   slot : attack(평타) / q(평타 스킬) / e(발사 스킬) / dash(대시) / passive(항상)
#   desc 의 %d 에는 "레벨 x per" 값이 들어감
const BOONS := {
	# --- 불 (해의 정령) ---
	"fire_slash":   {"el": "fire", "branch": "화염", "slot": "attack", "max": 5, "per": 4,
		"name": "불타는 베기", "desc": "평타가 불 속성 (화상)\n화상 피해 +%d"},
	"fire_ball":    {"el": "fire", "branch": "화염", "slot": "e", "max": 5, "per": 30,
		"name": "화염구", "desc": "E가 터지는 화염구로 바뀜\n폭발 피해 +%d%%"},
	"sun_edge":     {"el": "fire", "branch": "햇빛", "slot": "attack", "max": 5, "per": 20,
		"name": "햇살 칼날", "desc": "평타 범위 +%d%%"},
	"sunrise":      {"el": "fire", "branch": "햇빛", "slot": "q", "max": 5, "per": 14,
		"name": "해돋이 회전", "desc": "Q 회전 베기 뒤 햇살 4줄기\n(관통 피해 %d)"},
	"sun_crit":     {"el": "fire", "branch": "햇빛", "slot": "passive", "max": 5, "per": 8,
		"name": "한낮의 눈부심", "desc": "치명타 확률 +%d%%"},
	"heat_blow":    {"el": "fire", "branch": "폭염", "slot": "attack", "max": 5, "per": 12,
		"name": "열풍 강타", "desc": "3타째에 작은 폭발\n(피해 %d)"},
	"heat_kill":    {"el": "fire", "branch": "폭염", "slot": "passive", "max": 5, "per": 10,
		"name": "불씨 터짐", "desc": "적을 쓰러뜨리면 폭발\n(피해 %d)"},
	"flame_dash":   {"el": "fire", "branch": "폭염", "slot": "dash", "max": 5, "per": 6,
		"name": "불꽃 걸음", "desc": "대시 지난 자리에 불길\n(화상 피해 %d)"},
	# --- 번개 (천지왕) ---
	"chain_slash":  {"el": "lightning", "branch": "뇌전", "slot": "attack", "max": 5, "per": 1,
		"name": "번개 튀는 베기", "desc": "평타가 근처 적 %d명에게 번개로 튐"},
	"bolt_spear":   {"el": "lightning", "branch": "뇌전", "slot": "e", "max": 5, "per": 1,
		"name": "번개 창", "desc": "E가 연쇄 번개로 바뀜\n튕김 +%d"},
	"thunder_hit":  {"el": "lightning", "branch": "천둥", "slot": "attack", "max": 5, "per": 10,
		"name": "천둥 일격", "desc": "3타째 베기에 낙뢰\n(피해 %d)"},
	"thunder_spin": {"el": "lightning", "branch": "천둥", "slot": "q", "max": 5, "per": 6,
		"name": "천둥 회전", "desc": "Q 회전 베기에 충격파\n(기절 0.%d초)"},
	"gale_speed":   {"el": "lightning", "branch": "질풍", "slot": "attack", "max": 5, "per": 15,
		"name": "질풍 연타", "desc": "평타 속도 +%d%%"},
	"bolt_dash":    {"el": "lightning", "branch": "질풍", "slot": "dash", "max": 5, "per": 8,
		"name": "번개 걸음", "desc": "대시로 지나간 적 감전\n(피해 %d)"},
	# --- 물 (총명부인) ---
	"whirl_spin":   {"el": "water", "branch": "물결", "slot": "q", "max": 5, "per": 20,
		"name": "소용돌이 회전", "desc": "Q 회전 베기가 적을 끌어당기고 적심\n범위 +%d%%"},
	"wave_slash":   {"el": "water", "branch": "물결", "slot": "attack", "max": 5, "per": 40,
		"name": "파도 베기", "desc": "평타가 물 속성 (젖음)\n넉백 +%d%%"},
	"water_arrow":  {"el": "water", "branch": "물결", "slot": "e", "max": 5, "per": 25,
		"name": "물살 화살", "desc": "E가 꿰뚫는 물살로 바뀜\n피해 +%d%%"},
	"mist_step":    {"el": "water", "branch": "안개", "slot": "dash", "max": 5, "per": 7,
		"name": "물안개 걸음", "desc": "대시 끝에 물결\n(물 피해 %d)"},
	"water_veil":  {"el": "water", "branch": "안개", "slot": "passive", "max": 5, "per": 1,
		"name": "물 장막", "desc": "방마다 피해를 막는 물의 막\n막을 때 주변 적을 적시고 밀침\n(Lv1·3·5 에서 1·2·3번)"},
	"spring_heal":  {"el": "water", "branch": "샘", "slot": "passive", "max": 5, "per": 8,
		"name": "생명의 샘", "desc": "방을 깰 때 체력 %d 회복"},
	"spring_slash": {"el": "water", "branch": "샘", "slot": "attack", "max": 5, "per": 25,
		"name": "샘물 베기", "desc": "젖은 적에게 평타 피해 +%d%%"},
}

# ===== 3) 궁극기 (R) =====
# 서로 다른 원소의 스킬 두 개를 각각 Lv5(최대)까지 올리면, 보상 3칸 중 하나로 나옴. 한 판에 하나만.
const ULT_NEED := 5
const ULT_MIN_STAGE := 3   # 궁극기는 스테이지 3부터 열림 (스테이지 3~4쯤 완성되도록)
const ULTIMATES := {
	"fire+lightning": {"name": "천벌의 화살", "desc": "하늘에서 불벼락 화살이 연달아 꽂힘", "color": Color("ff9b3d")},
	"fire+water":     {"name": "일월식", "desc": "해를 가리는 뜨거운 구름, 안의 적은 계속 탐", "color": Color("d9c8f0")},
	"lightning+water": {"name": "뇌우", "desc": "전기 비가 퍼지며 적을 기절시킴", "color": Color("7ff0ff")},
}
const ULT_COOLDOWN := 9.0

# 두 원소로 궁극기 표의 키를 만들어 줍니다. 순서가 달라도 같은 키가 나오게 정렬합니다.
func combo_key(a: String, b: String) -> String:
	var pair := [a, b]
	pair.sort()
	return pair[0] + "+" + pair[1]

# 화면에 글자를 직접 그릴 때 쓰는 픽셀 글꼴
var font: Font
var small_font: Font

# 게임 기본 속도 (히트스톱이 끝나면 이 값으로 돌아감. 테스트할 때만 바꿈)
var base_time_scale := 1.0
const VERSION := "v0.10"
var dev_mode := false        # 개발자 모드 (?dev=1 / --dev / F12)

# 마우스로 조준 중인지 (터치/키보드만 쓰면 false → 이동 방향으로 조준)
var mouse_aim := false


func _ready() -> void:
	# v0.11: 글꼴 = 삼국지3 글꼴 (고전 느낌). 이 글꼴에 없는 기호(—, → 등)는 갈무리로 대신 그림(예비 글꼴)
	var classic: FontFile = load("res://fonts/Sam3KRFont.ttf")
	classic.fallbacks = [load("res://fonts/Galmuri11.ttf")]
	font = classic
	small_font = load("res://fonts/Galmuri9.ttf")   # 아주 작은 글자(HUD 숫자 등)는 갈무리가 더 또렷해서 그대로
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
	_add_keys("skill_1", [KEY_Q, KEY_K])          # Q: 평타 스킬
	_add_keys("skill_2", [KEY_E, KEY_L])          # E: 발사 스킬
	_add_mouse("skill_2", MOUSE_BUTTON_RIGHT)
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
	# 진짜 마우스를 움직이면 마우스 조준, 화면 터치나 이동 키를 쓰면 이동 방향 조준으로 바꿉니다.
	# v0.8 버그 수정: 휴대폰에서 터치하면 Godot 가 "가짜 마우스 움직임"도 함께 보내서
	# 공격 버튼을 누를 때마다 버튼 쪽(오른쪽 아래)으로 조준이 바뀌던 문제 → 가짜 마우스는 무시
	if event is InputEventMouseMotion and event.device != InputEvent.DEVICE_ID_EMULATION:
		if event.relative.length() > 2.0:
			mouse_aim = true
	elif event is InputEventScreenTouch:
		mouse_aim = false
	elif event is InputEventKey and event.pressed:
		for a in ["move_left", "move_right", "move_up", "move_down"]:
			if event.is_action(a):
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


func bm_reward_run_end(rooms_cleared: int, victory: bool, coins_left: int = 0) -> int:
	# 남은 엽전 5개 = 영혼석 1개
	var earned := rooms_cleared * 8 + (50 if victory else 0) + int(coins_left / 5)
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
var owned_decor := []
# v0.6 마을 기록 (기록지기 하르방이 알려 줌, NPC 대사 조건에도 씀)
var runs := 0                  # 출발 횟수
var deaths := 0                # 쓰러진 횟수
var boss_kills := 0            # 보스 처치 횟수
var best_room := 0             # 가장 멀리 간 방 번호
var total_kills := 0           # 쓰러뜨린 적 수 (전체)
var seen_lines := []           # 이미 들은 대사 id
var talk_count := {}           # NPC별 말 건 횟수 (팁 돌려 보여 주기)          # 산 장식 id 목록 (산 것은 자동 장착)

# 박씨 나무: 칸마다 최대 레벨과 레벨당 효과, 박씨 비용
const BAKSI_TREE := {
	"hp":    {"name": "튼튼한 뿌리", "desc": "최대 체력 +10", "max": 5, "cost": 1},
	"power": {"name": "날 선 줄기", "desc": "공격력 +5%", "max": 5, "cost": 1},
	"dash":  {"name": "가벼운 잎", "desc": "대시 쿨타임 -8%", "max": 5, "cost": 1},
	"bloom": {"name": "꽃피는 가지", "desc": "방 클리어 때 체력 +4", "max": 5, "cost": 1},
	"coin":  {"name": "열매 주머니", "desc": "시작 엽전 +15", "max": 5, "cost": 1},
}

# 무기: 신물 조각을 모으면 열림. (그림은 아직 검 하나 → 창도 검 그림으로 보임)
const WEAPONS := {
	"sword": {"name": "월광검", "desc": "빠른 3연타, 넓은 베기", "shards": 0,
		"dmg": 1.0, "reach": 1.0, "arc": 80.0, "speed": 1.0},
	"spear": {"name": "저승창", "desc": "멀리 찌르기, 좁고 묵직함", "shards": 2,
		"dmg": 1.25, "reach": 1.4, "arc": 32.0, "speed": 0.8},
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
	cfg.set_value("meta", "dev_mode", dev_mode)
	for k in ["runs", "deaths", "boss_kills", "best_room", "total_kills", "seen_lines", "talk_count"]:
		cfg.set_value("village", k, get(k))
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
		dev_mode = cfg.get_value("meta", "dev_mode", false)
		for k in ["runs", "deaths", "boss_kills", "best_room", "total_kills", "seen_lines", "talk_count"]:
			set(k, cfg.get_value("village", k, get(k)))
		owned_decor = cfg.get_value("meta", "owned_decor", [])
