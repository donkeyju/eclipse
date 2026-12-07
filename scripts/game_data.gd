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
# v0.14 원소별 타격감 표 (1.0 = 지금 그대로)
#   stop  = 히트스톱(멈춤) 배수, shake = 화면 흔들림 배수, knock = 적이 밀려나는 배수
const EL_FEEL := {
	"fire": {"stop": 1.0, "shake": 1.0, "knock": 1.0},
	"lightning": {"stop": 1.4, "shake": 0.8, "knock": 0.7},
	"water": {"stop": 0.7, "shake": 0.9, "knock": 1.5},
	"wind": {"stop": 0.7, "shake": 0.8, "knock": 1.8},
	"ice": {"stop": 1.6, "shake": 1.0, "knock": 0.5},
	"dark": {"stop": 1.8, "shake": 1.0, "knock": 0.8},
	"earth": {"stop": 1.2, "shake": 1.9, "knock": 1.2},
	"flower": {"stop": 0.6, "shake": 0.6, "knock": 0.9},
}


static func feel(el: String, key: String) -> float:
	if el == "" or not EL_FEEL.has(el):
		return 1.0
	return EL_FEEL[el][key]


const ELEMENTS := {
	"fire": {"name": "불", "god": "해의 정령", "color": Color("ff6a2a"),
		"branches": ["화염", "햇빛", "폭염"]},
	"lightning": {"name": "번개", "god": "천지왕", "color": Color("ffe14d"),
		"branches": ["뇌전", "천둥", "질풍"]},
	"water": {"name": "물", "god": "총명부인", "color": Color("3fa9ff"),
		"branches": ["물결", "안개", "샘"]},
	# v0.11: 원소 8개 (설계서 docs/ELEMENTS_SPEC.md)
	"wind": {"name": "바람", "god": "영등할망", "color": Color("8fd8c0"),
		"branches": ["돌풍", "순풍", "회오리"]},
	"ice": {"name": "얼음", "god": "달의 정령", "color": Color("bfe4ff"),
		"branches": ["서리", "달빛", "빙벽"]},
	"dark": {"name": "어둠", "god": "강림차사", "color": Color("9a7ad8"),
		"branches": ["저승표", "사슬", "그림자"]},
	"earth": {"name": "대지", "god": "자청비", "color": Color("c49a5a"),
		"branches": ["덩굴", "씨앗", "바위"]},
	"flower": {"name": "꽃", "god": "서천꽃밭 꽃감관", "color": Color("f08cb8"),
		"branches": ["개화", "향기", "열매"]},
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
		"name": "햇살 칼날", "desc": "평타 범위 +%d%%", "bonus": {"range": 20}},
	"sunrise":      {"el": "fire", "branch": "햇빛", "slot": "q", "max": 5, "per": 14,
		"name": "해돋이 회전", "desc": "Q 회전 베기 뒤 햇살 4줄기\n(관통 피해 %d)"},
	"sun_crit":     {"el": "fire", "branch": "햇빛", "slot": "passive", "max": 5, "per": 8,
		"name": "한낮의 눈부심", "desc": "치명타 확률 +%d%%", "bonus": {"crit": 8}},
	"heat_blow":    {"el": "fire", "branch": "폭염", "slot": "attack", "max": 5, "per": 12,
		"name": "열풍 강타", "desc": "3타째에 작은 폭발\n(피해 %d)"},
	"heat_kill":    {"el": "fire", "branch": "폭염", "slot": "passive", "max": 5, "per": 10,
		"name": "불씨 터짐", "desc": "적을 쓰러뜨리면 폭발\n(피해 %d)"},
	"flame_dash":   {"el": "fire", "branch": "폭염", "slot": "dash", "max": 5, "per": 6,
		"name": "불꽃 걸음", "desc": "대시 지난 자리에 불길\n(화상 피해 %d)", "bonus": {"dash_dist": 6}},
	# --- 번개 (천지왕) ---
	"chain_slash":  {"el": "lightning", "branch": "뇌전", "slot": "attack", "max": 5, "per": 1,
		"name": "번개 튀는 베기", "desc": "평타가 근처 적 %d명에게 번개로 튐"},
	"bolt_spear":   {"el": "lightning", "branch": "뇌전", "slot": "e", "max": 5, "per": 1,
		"name": "번개 창", "desc": "E가 연쇄 번개로 바뀜\n튕김 +%d"},
	"thunder_hit":  {"el": "lightning", "branch": "천둥", "slot": "attack", "max": 5, "per": 10,
		"name": "천둥 일격", "desc": "3타째 베기에 낙뢰\n(피해 %d)", "bonus": {"crit": 3}},
	"thunder_spin": {"el": "lightning", "branch": "천둥", "slot": "q", "max": 5, "per": 6,
		"name": "천둥 회전", "desc": "Q 회전 베기에 충격파\n(기절 0.%d초)"},
	"gale_speed":   {"el": "lightning", "branch": "질풍", "slot": "attack", "max": 5, "per": 15,
		"name": "질풍 연타", "desc": "평타 속도 +%d%%", "bonus": {"range": 8}},
	"bolt_dash":    {"el": "lightning", "branch": "질풍", "slot": "dash", "max": 5, "per": 8,
		"name": "번개 걸음", "desc": "대시로 지나간 적 감전\n(피해 %d)", "bonus": {"dash_dist": 8}},
	# --- 물 (총명부인) ---
	"whirl_spin":   {"el": "water", "branch": "물결", "slot": "q", "max": 5, "per": 20,
		"name": "소용돌이 회전", "desc": "Q 회전 베기가 적을 끌어당기고 적심\n범위 +%d%%"},
	"wave_slash":   {"el": "water", "branch": "물결", "slot": "attack", "max": 5, "per": 40,
		"name": "파도 베기", "desc": "평타가 물 속성 (젖음)\n넉백 +%d%%", "bonus": {"range": 8}},
	"water_arrow":  {"el": "water", "branch": "물결", "slot": "e", "max": 5, "per": 25,
		"name": "물살 화살", "desc": "E가 꿰뚫는 물살로 바뀜\n피해 +%d%%", "bonus": {"e_return": 1}},
	"mist_step":    {"el": "water", "branch": "안개", "slot": "dash", "max": 5, "per": 7,
		"name": "물안개 걸음", "desc": "대시 끝에 물결\n(물 피해 %d)", "bonus": {"dash_count_at": [5]}},
	"water_veil":  {"el": "water", "branch": "안개", "slot": "passive", "max": 5, "per": 1,
		"name": "물 장막", "desc": "방마다 피해를 막는 물의 막\n막을 때 주변 적을 적시고 밀침\n(Lv1·3·5 에서 1·2·3번)"},
	"spring_heal":  {"el": "water", "branch": "샘", "slot": "passive", "max": 5, "per": 8,
		"name": "생명의 샘", "desc": "방을 깰 때 체력 %d 회복"},
	"spring_slash": {"el": "water", "branch": "샘", "slot": "attack", "max": 5, "per": 25,
		"name": "샘물 베기", "desc": "젖은 적에게 평타 피해 +%d%%", "bonus": {"crit": 3}},
	# --- 바람 (영등할망) ---
	"gust_slash": {"el": "wind", "branch": "돌풍", "slot": "attack", "max": 5, "per": 20,
		"name": "돌풍 베기", "desc": "3타째 적을 띄움 (부유)\n띄운 적에게 피해 +%d%%", "bonus": {"range": 8}},
	"wind_blade": {"el": "wind", "branch": "돌풍", "slot": "e", "max": 5, "per": 25,
		"name": "바람 칼날", "desc": "E가 되돌아오는 바람 칼날로 바뀜\n피해 +%d%%", "bonus": {"e_return": 1}},
	"tail_step": {"el": "wind", "branch": "순풍", "slot": "dash", "max": 5, "per": 10,
		"name": "순풍 걸음", "desc": "대시 횟수 +1\n대시 쿨타임 -%d%%", "bonus": {"dash_count_at": [1, 5], "dash_dist": 6}},
	"back_wind": {"el": "wind", "branch": "순풍", "slot": "passive", "max": 5, "per": 6,
		"name": "등바람", "desc": "이동 속도 +%d%%"},
	"swift_cut": {"el": "wind", "branch": "순풍", "slot": "attack", "max": 5, "per": 12,
		"name": "바람 가르기", "desc": "대시 직후 평타 피해 +%d%%", "bonus": {"crit": 3}},
	"whirl_gather": {"el": "wind", "branch": "회오리", "slot": "q", "max": 5, "per": 20,
		"name": "회오리 회전", "desc": "Q 회전 베기가 적을 한곳에 모음\n범위 +%d%%"},
	"eddy_kill": {"el": "wind", "branch": "회오리", "slot": "passive", "max": 5, "per": 8,
		"name": "회오리 자국", "desc": "적을 쓰러뜨리면 작은 회오리\n(피해 %d)"},
	# --- 얼음 (달의 정령) ---
	"frost_slash": {"el": "ice", "branch": "서리", "slot": "attack", "max": 5, "per": 1,
		"name": "서리 베기", "desc": "평타에 냉기 (3번 쌓이면 빙결)\n빙결 시간 +0.%d초"},
	"frost_spear": {"el": "ice", "branch": "서리", "slot": "e", "max": 5, "per": 25,
		"name": "서리 창", "desc": "E가 꽂힌 자리에 얼음 장판\n피해 +%d%%", "bonus": {"e_return": 1}},
	"shatter": {"el": "ice", "branch": "서리", "slot": "passive", "max": 5, "per": 15,
		"name": "서리 깨기", "desc": "빙결된 적을 쓰러뜨리면 얼음 파편\n(피해 %d)"},
	"moon_edge": {"el": "ice", "branch": "달빛", "slot": "attack", "max": 5, "per": 20,
		"name": "달빛 베기", "desc": "빙결된 적에게 평타 피해 +%d%%", "bonus": {"range": 8}},
	"full_moon": {"el": "ice", "branch": "달빛", "slot": "passive", "max": 5, "per": 6,
		"name": "보름달", "desc": "치명타 확률 +%d%%\n치명타는 냉기 1 추가", "bonus": {"crit": 6}},
	"ice_wall": {"el": "ice", "branch": "빙벽", "slot": "q", "max": 5, "per": 20,
		"name": "빙벽 세우기", "desc": "Q 뒤에 얼음 벽 (적 투사체를 막음)\n벽 체력 +%d"},
	"ice_mirror": {"el": "ice", "branch": "빙벽", "slot": "dash", "max": 5, "per": 10,
		"name": "얼음 거울", "desc": "대시 순간 맞은 공격을 얼려 되돌림\n(피해 %d)", "bonus": {"dash_dist": 5}},
	# --- 어둠 (강림차사) ---
	"mark_slash": {"el": "dark", "branch": "저승표", "slot": "attack", "max": 5, "per": 10,
		"name": "저승표 베기", "desc": "평타에 저승표 (3초 뒤 터짐)\n폭발 피해 +%d", "bonus": {"range": 8}},
	"deep_mark": {"el": "dark", "branch": "저승표", "slot": "passive", "max": 5, "per": 15,
		"name": "깊은 저승표", "desc": "저승표 폭발이 주변에 퍼짐\n범위 +%d%%"},
	"soul_chain": {"el": "dark", "branch": "사슬", "slot": "e", "max": 5, "per": 25,
		"name": "저승 사슬", "desc": "E가 맞은 적을 끌어오는 사슬로 바뀜\n피해 +%d%%", "bonus": {"e_return": 1}},
	"chain_spin": {"el": "dark", "branch": "사슬", "slot": "q", "max": 5, "per": 20,
		"name": "사슬 휘두르기", "desc": "Q 회전 베기가 적을 잠깐 묶음\n피해 +%d%%"},
	"shadow_step": {"el": "dark", "branch": "그림자", "slot": "dash", "max": 5, "per": 15,
		"name": "그림자 걸음", "desc": "대시 뒤 1초 동안 적이 못 봄\n다음 평타 피해 +%d%%", "bonus": {"dash_dist": 8, "dash_count_at": [5]}},
	"reaper_edge": {"el": "dark", "branch": "그림자", "slot": "attack", "max": 5, "per": 15,
		"name": "저승 낫", "desc": "체력 30%% 이하 적에게 평타 피해 +%d%%", "bonus": {"crit": 3}},
	"soul_reap": {"el": "dark", "branch": "그림자", "slot": "passive", "max": 5, "per": 2,
		"name": "넋 거두기", "desc": "적을 쓰러뜨리면 체력 %d 회복"},
	# --- 대지 (자청비) ---
	"thorn_vine": {"el": "earth", "branch": "덩굴", "slot": "e", "max": 5, "per": 25,
		"name": "가시 덩굴", "desc": "E가 땅을 따라 뻗는 덩굴로 바뀜 (속박)\n피해 +%d%%"},
	"vine_slash": {"el": "earth", "branch": "덩굴", "slot": "attack", "max": 5, "per": 1,
		"name": "덩굴 베기", "desc": "3타째 근처 적 %d명을 1초 묶음 (속박)", "bonus": {"range": 8}},
	"seed_plant": {"el": "earth", "branch": "씨앗", "slot": "attack", "max": 5, "per": 10,
		"name": "씨앗 심기", "desc": "3타째 씨앗을 심어 2초 뒤 터짐\n(피해 %d)", "bonus": {"crit": 3}},
	"seed_dash": {"el": "earth", "branch": "씨앗", "slot": "dash", "max": 5, "per": 6,
		"name": "씨앗 뿌리기", "desc": "대시 자리에 씨앗 3개\n(피해 %d)"},
	"sprout": {"el": "earth", "branch": "씨앗", "slot": "passive", "max": 5, "per": 3,
		"name": "새싹", "desc": "씨앗이 터질 때 체력 %d 회복"},
	"rock_slam": {"el": "earth", "branch": "바위", "slot": "q", "max": 5, "per": 20,
		"name": "땅 찍기", "desc": "Q가 땅을 찍어 충격파\n막은 직후면 피해 +%d%%"},
	"stone_skin": {"el": "earth", "branch": "바위", "slot": "passive", "max": 5, "per": 6,
		"name": "돌 피부", "desc": "받는 피해 -%d%%"},
	# --- 꽃 (서천꽃밭 꽃감관) ---
	"petal_slash": {"el": "flower", "branch": "개화", "slot": "attack", "max": 5, "per": 6,
		"name": "꽃잎 베기", "desc": "평타에 개화 (쓰러지면 꽃이 터짐)\n(피해 %d)", "bonus": {"range": 8}},
	"petal_spin": {"el": "flower", "branch": "개화", "slot": "q", "max": 5, "per": 20,
		"name": "꽃잎 회오리", "desc": "Q 회전 베기가 꽃잎을 흩뿌려 개화\n범위 +%d%%"},
	"seed_shot": {"el": "flower", "branch": "향기", "slot": "e", "max": 5, "per": 25,
		"name": "꽃씨 탄", "desc": "E가 꽃씨 탄으로 바뀜 (맞은 적 약화)\n피해 +%d%%"},
	"heavy_scent": {"el": "flower", "branch": "향기", "slot": "passive", "max": 5, "per": 6,
		"name": "짙은 향기", "desc": "약화된 적이 주는 피해 -%d%%", "bonus": {"crit": 3}},
	"bloom_heal": {"el": "flower", "branch": "향기", "slot": "passive", "max": 5, "per": 2,
		"name": "꽃향기", "desc": "개화가 터질 때 체력 %d 회복"},
	"ripe_fruit": {"el": "flower", "branch": "열매", "slot": "passive", "max": 5, "per": 10,
		"name": "탐스러운 열매", "desc": "엽전 얻는 양 +%d%%"},
	"flower_path": {"el": "flower", "branch": "열매", "slot": "dash", "max": 5, "per": 6,
		"name": "꽃길 걸음", "desc": "대시 자리에 꽃이 피어 적 약화\n(피해 %d)", "bonus": {"dash_dist": 6}},
}

# ===== 3) 궁극기 (R) =====
# 서로 다른 원소의 스킬 두 개를 각각 Lv5(최대)까지 올리면, 보상 3칸 중 하나로 나옴. 한 판에 하나만.
const ULT_NEED := 5
const ULT_MIN_STAGE := 3   # 궁극기는 스테이지 3부터 열림 (스테이지 3~4쯤 완성되도록)
const ULTIMATES := {
	"fire+lightning": {"name": "천벌의 화살", "desc": "하늘에서 불벼락 화살이 연달아 꽂힘", "color": Color("ff9b3d")},
	"fire+water":     {"name": "일월식", "desc": "해를 가리는 뜨거운 구름, 안의 적은 계속 탐", "color": Color("d9c8f0")},
	"lightning+water": {"name": "뇌우", "desc": "전기 비가 퍼지며 적을 기절시킴", "color": Color("7ff0ff")},
	"fire+ice": {"name": "해달 가르기", "desc": "뜨거움과 차가움이 번갈아 터지는 십자 베기", "color": Color("fdc5b2")},
	"fire+wind": {"name": "불바람 회오리", "desc": "불 회오리가 적을 쫓아다니며 태움", "color": Color("e5bf93")},
	"dark+fire": {"name": "저승불", "desc": "도깨비불이 주위를 돌다 저승표 찍힌 적에게 날아가 터짐", "color": Color("ea909f")},
	"earth+fire": {"name": "한라 분화", "desc": "앞쪽 땅이 갈라지며 용암이 일직선으로 솟음", "color": Color("ffa060")},
	"fire+flower": {"name": "멸망꽃", "desc": "서천꽃밭의 멸망꽃이 적 몸에 피었다가 불꽃으로 터짐", "color": Color("ff998f")},
	"lightning+wind": {"name": "뇌전 돌풍", "desc": "번개가 되어 적 사이를 연달아 돌진", "color": Color("e5faa4")},
	"ice+lightning": {"name": "우박 벼락", "desc": "우박과 벼락이 함께 쏟아져 얼리고 감전", "color": Color("fdffc4")},
	"dark+lightning": {"name": "강림의 쇠사슬", "desc": "번개 사슬이 적들을 한데 묶어 끌어모은 뒤 내리침", "color": Color("eacbb0")},
	"earth+lightning": {"name": "벼락 장승", "desc": "장승을 세우면 주변 적을 끌어당기며 계속 감전", "color": Color("ffdb71")},
	"flower+lightning": {"name": "번개꽃", "desc": "맞은 적마다 번개꽃이 피어 옆 적에게 전기를 튀김", "color": Color("ffd4a0")},
	"water+wind": {"name": "용오름", "desc": "물기둥 회오리가 솟아 적을 띄웠다 떨어뜨림", "color": Color("85defd")},
	"ice+water": {"name": "얼음 바다", "desc": "바닥이 얼어붙은 바다가 되어 젖은 적이 통째로 얼음", "color": Color("9de4ff")},
	"dark+water": {"name": "저승 강물", "desc": "검은 물살이 적을 휩쓸어 느리게 하고 저승표를 찍음", "color": Color("8aafff")},
	"earth+water": {"name": "진흙 늪", "desc": "늪에 빠진 적은 움직이지 못하고 서서히 가라앉음", "color": Color("9fbfca")},
	"flower+water": {"name": "환생꽃 비", "desc": "꽃잎 비가 내려 나는 회복, 적은 젖고 약해짐", "color": Color("b5b8f9")},
	"ice+wind": {"name": "눈보라", "desc": "넓은 눈보라 속 적이 점점 느려지다 얼어붙음", "color": Color("c5fcfd")},
	"dark+wind": {"name": "귀신 바람", "desc": "보이지 않는 바람이 적을 끌어당기고 겁먹게 함", "color": Color("b2c7ea")},
	"earth+wind": {"name": "모래 폭풍", "desc": "모래 폭풍 안에서 나는 피하기 쉬워지고 적은 앞을 못 봄", "color": Color("c7d7ab")},
	"flower+wind": {"name": "꽃보라", "desc": "꽃잎 폭풍이 적을 밀어내고 나를 감쌈", "color": Color("ddd0da")},
	"dark+ice": {"name": "월식", "desc": "달이 가려져 어둠 속 적이 얼어붙고, 깨질 때 큰 피해", "color": Color("cacdff")},
	"earth+ice": {"name": "서리 가시", "desc": "땅에서 얼음 가시가 줄지어 솟아 꿰뚫음", "color": Color("dfddca")},
	"flower+ice": {"name": "서리꽃", "desc": "얼음꽃이 피며 적을 가두고, 깨지면 주변까지 얼림", "color": Color("f5d6f9")},
	"dark+earth": {"name": "저승 문", "desc": "땅에 저승 문이 열려 적을 빨아들임", "color": Color("cda8b7")},
	"dark+flower": {"name": "싸움꽃", "desc": "서천꽃밭의 싸움꽃 향기에 적들이 서로 싸움", "color": Color("e3a1e6")},
	"earth+flower": {"name": "자청비 꽃밭", "desc": "덩굴이 적을 묶고 꽃이 피어 그 자리를 지킴", "color": Color("f8b1a7")},
	# 최종 진화: 해달 가르기(불+얼음) 강화 Lv5 + 스테이지 5 → 일월합벽
	"eclipse": {"name": "일월합벽", "desc": "화면 전체 일식, 걸린 모든 상태 반응이 한 번에 터짐", "color": Color("f2e060")},
}
const ULT_COOLDOWN := 9.0

# 두 원소로 궁극기 표의 키를 만들어 줍니다. 순서가 달라도 같은 키가 나오게 정렬합니다.
func combo_key(a: String, b: String) -> String:
	var pair := [a, b]
	pair.sort()
	return pair[0] + "+" + pair[1]

# ===== v0.11 보조 능력치 (치명타·평타 범위·대시) =====
# 축복에 붙은 "bonus" 값을 레벨만큼 더함. 예: {"crit": 3} 인 축복 Lv2 → 치명타 +6%
const BONUS_IS_MAIN := ["sun_edge", "sun_crit", "full_moon"]   # 원래 효과가 곧 보조 능력치인 축복 (설명 줄 안 덧붙임)

func bonus_sum(boons: Dictionary, key: String) -> float:
	var t := 0.0
	for id in boons.keys():
		var b: Dictionary = BOONS[id].get("bonus", {})
		if b.has(key):
			t += float(b[key]) * boons[id]
	return t


# 대시 횟수 보너스: 그 레벨에 닿을 때마다 +1
func dash_count_bonus(boons: Dictionary) -> int:
	var n := 0
	for id in boons.keys():
		var at: Array = BOONS[id].get("bonus", {}).get("dash_count_at", [])
		for lvl in at:
			if boons[id] >= lvl:
				n += 1
	return n


# 카드에 보여 줄 보조 능력치 한 줄 (그 레벨 기준 합계)
func bonus_text(id: String, level: int) -> String:
	if id in BONUS_IS_MAIN:
		return ""
	var b: Dictionary = BOONS[id].get("bonus", {})
	var parts := []
	if b.has("crit"):
		parts.append("치명타 +%d%%" % (b["crit"] * level))
	if b.has("range"):
		if WEAPONS[weapon]["combo"][0]["shape"] == "arrow":   # 활: 범위 대신 화살 수 (이 축복 하나만 따졌을 때)
			parts.append("평타 범위 +%d%% (활: 20%%마다 화살 +1)" % (b["range"] * level))
		else:
			parts.append("평타 범위 +%d%%" % (b["range"] * level))
	if b.has("dash_dist"):
		parts.append("대시 거리 +%d%%" % (b["dash_dist"] * level))
	if b.has("dash_count_at"):
		var got := 0
		for lvl in b["dash_count_at"]:
			if level >= lvl:
				got += 1
		parts.append("대시 +%d (Lv%s)" % [got, "·".join(b["dash_count_at"].map(func(x): return str(x)))])
	if b.has("e_return"):
		parts.append("달 조각 자동 복귀 (레벨마다 1초 빨라짐)")
	return " · ".join(parts)

# 화면에 글자를 직접 그릴 때 쓰는 픽셀 글꼴
var font: Font
var small_font: Font

# 게임 기본 속도 (히트스톱이 끝나면 이 값으로 돌아감. 테스트할 때만 바꿈)
var base_time_scale := 1.0
const VERSION := "v0.16"
var dev_mode := false        # 개발자 모드 (?dev=1 / --dev / F12)

# 마우스로 조준 중인지 (터치/키보드만 쓰면 false → 이동 방향으로 조준)
var mouse_aim := false
var auto_fullscreen_tried := false


func _ready() -> void:
	# v0.11: 글꼴 = 도스명조 (고전 느낌, 사용자 선택). 이 글꼴에 없는 기호(—, → 등)는 갈무리로 대신 그림(예비 글꼴)
	var classic: FontFile = load("res://fonts/DOSMyungjo.ttf")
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
		# 휴대폰 웹: 처음 화면을 누르면 자동으로 전체화면 (브라우저는 "누른 순간"에만 전체화면을 허락함)
		if event.pressed and not auto_fullscreen_tried and OS.has_feature("web_android"):
			auto_fullscreen_tried = true
			DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_FULLSCREEN)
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
var stage_bosses: Array = []   # v0.14 잡아 본 장 보스 (1 = 1장 보스 …). 무기 여는 조건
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
# v0.14 무기 틀: 무기 = "동작 목록이 적힌 표" (설계서 docs/WEAPONS_SPEC.md)
#   combo  = 평타 1·2·3타. shape 는 4가지:
#            fan(부채꼴: reach, arc) / line(긴 네모: len, width) / circle(동그라미: radius) / arrow(화살: speed, range, radius, pierce)
#   q      = Q 기술 이름 (spin 회전 베기 / dash_thrust 돌진 찌르기 / volley 부채살 쏘기)
#   dash_atk = 대시 공격 (lunge / long_lunge / back_shot)
#   perk   = 무기 특성 (q_refund / tip_bonus / charge_shot)
#   proc   = 한 번 칠 때 쌓이는 원소 양 배수
#   need_boss = 이 장 보스를 한 번이라도 잡아야 팔아 줌 ("" = 조건 없음, 2 = 2장 보스)
const WEAPONS := {
	"sword": {"name": "월광검", "desc": "빠른 3연타, 넓은 베기", "shards": 0, "need_boss": 0,
		"speed": 1.0, "proc": 1.0, "q": "spin", "q_name": "회전 베기", "dash_atk": "lunge", "perk": "q_refund",
		"combo": [
			{"shape": "fan", "reach": 36.0, "arc": 80.0, "dmg": 10.0, "knock": 45.0, "anim": "attack1"},
			{"shape": "fan", "reach": 36.0, "arc": 80.0, "dmg": 10.0, "knock": 45.0, "anim": "attack2"},
			{"shape": "fan", "reach": 44.0, "arc": 80.0, "dmg": 18.0, "knock": 240.0, "anim": "attack3", "big": true},
		]},
	# 여는 조건의 "프롤로그 보스"는 아직 없어서, 그 보스가 생길 때까지는 조각만 있으면 열림
	"spear": {"name": "저승창", "desc": "멀리 찌르기, 창끝에 맞히면 강함", "shards": 2, "need_boss": 0,
		"speed": 0.8, "proc": 1.2, "q": "dash_thrust", "q_name": "저승창 돌진", "dash_atk": "long_lunge", "perk": "tip_bonus",
		"combo": [
			{"shape": "line", "len": 60.0, "width": 12.0, "dmg": 12.0, "knock": 60.0, "anim": "attack2"},
			{"shape": "line", "len": 60.0, "width": 12.0, "dmg": 12.0, "knock": 60.0, "anim": "attack2"},
			{"shape": "fan", "reach": 50.0, "arc": 90.0, "dmg": 22.0, "knock": 240.0, "anim": "attack3", "big": true},
		]},
	"bow": {"name": "천근 활", "desc": "멀리서 쏘기, 꾹 눌러 모아 쏘기", "shards": 4, "need_boss": 2,
		"speed": 1.0, "proc": 0.7, "q": "volley", "q_name": "부채살 쏘기", "dash_atk": "back_shot", "perk": "charge_shot",
		"combo": [
			{"shape": "arrow", "speed": 260.0, "range": 200.0, "radius": 3.0, "dmg": 8.0, "pierce": 0, "knock": 40.0, "anim": "attack1"},
			{"shape": "arrow", "speed": 260.0, "range": 200.0, "radius": 3.0, "dmg": 8.0, "pierce": 0, "knock": 40.0, "anim": "attack2"},
			{"shape": "arrow", "speed": 300.0, "range": 220.0, "radius": 5.0, "dmg": 16.0, "pierce": 1, "knock": 160.0, "anim": "attack3", "big": true},
		]},
}

# 무기에 맞춰 카드·HUD 낱말만 바꾸기 (효과 숫자는 그대로)
const BOON_WORDS := {
	"bow": {"평타 범위": "평타 화살 수", "베기": "화살", "벤 ": "맞힌 ", "휘두르기": "쏘기"},
	"spear": {"베기": "찌르기", "벤 ": "찌른 "},
}


func weapon_words(text: String) -> String:
	var table: Dictionary = BOON_WORDS.get(weapon, {})
	for k in table.keys():
		text = text.replace(k, table[k])
	return text


# 원거리 무기: 범위 보너스 N% → 화살 수 (1 + N/20, 최대 5발)
static func arrow_count(range_bonus: float) -> int:
	return mini(1 + int(floor(range_bonus / 20.0)), 5)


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


# 무기를 열려면 그 장 보스를 한 번 잡아야 하는가?
func weapon_boss_ok(id: String) -> bool:
	var need: int = WEAPONS[id].get("need_boss", 0)
	return need <= 0 or need in stage_bosses


func try_unlock_weapon(id: String) -> bool:
	if not weapon_boss_ok(id):
		return false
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
	cfg.set_value("meta", "stage_bosses", stage_bosses)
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
		stage_bosses = cfg.get_value("meta", "stage_bosses", [])
		if not weapon in WEAPONS:
			weapon = "sword"
