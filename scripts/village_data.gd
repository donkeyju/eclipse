# village_data.gd
# ---------------------------------------------------------------
# v0.6: 시작 마을(프롤로그) 사람들의 정보와 대사.
#
# 대사는 "조건"이 맞는 것 중에서 아직 안 들은 것을 먼저 보여 줍니다.
# 모두 들었으면 팁을 돌아가며 보여 줘서 매번 같은 말만 하지 않아요.
# 조건에 쓰는 기록: runs(출발 횟수), deaths(쓰러진 횟수), boss_kills(보스 처치), best_room(최고 방)
#
# 새 대사를 넣고 싶으면 아래 lines 목록에 한 줄 추가하면 됩니다.
#   {"id": "고유이름", "if": "조건", "text": "대사"}
#   조건 예: "first"(처음 봤을 때), "runs>=3", "deaths>=1", "boss_kills>=1", "best_room>=4", ""(언제나)
# ---------------------------------------------------------------
class_name VillageData

const NPCS := {
	"1": {
		"name": "삼승할망", "role": "체력·회복 (박씨 나무)", "color": Color("f0a0c0"), "hat": Color("e8e0f0"),
		"shop": ["hp", "bloom"],
		"lines": [
			{"id": "hm_first", "if": "first", "text": "아이고, 대별왕 도령. 몸은 좀 어떠신가. 박씨를 가져오면 내가 명줄을 튼튼히 이어 줌세."},
			{"id": "hm_death", "if": "deaths>=1", "text": "쓰러졌다 돌아왔구먼. 괜찮네, 실은 끊어지지 않았어. 다음엔 불씨 바닥을 조심하게."},
			{"id": "hm_boss", "if": "boss_kills>=1", "text": "문지기를 쓰러뜨렸다니! 보스를 깨면 내 실타래(목숨 +1)를 고를 수 있다네."},
		],
		"tips": [
			"방을 깨고 나오는 빛나는 구슬은 직접 가서 집어야 한다네.",
			"'꽃피는 가지'를 키우면 방을 깰 때마다 조금씩 회복되지.",
		],
	},
	"2": {
		"name": "무쇠 장인", "role": "공격력 (박씨 나무) · 무기 바꾸기", "color": Color("c08050"), "hat": Color("404048"),
		"shop": ["power", "weapons"],
		"lines": [
			{"id": "bs_first", "if": "first", "text": "월광검이 무뎌졌군. 여기 무기걸이에서 무기를 바꿀 수 있소. 신물 조각을 모아 오면 새 무기를 벼려 주지."},
			{"id": "bs_spear", "if": "boss_kills>=1", "text": "신물 조각이 두 개면 저승창을 쓸 수 있소. 창은 멀리서 찌르고, Q는 앞으로 크게 돌진하지."},
		],
		"tips": [
			"3타째 큰 베기로 적을 벽에 날려 보내 보시오. 벽에 부딪히면 '쾅!' 하고 더 아프지.",
			"휘두르는 중에 공격을 미리 눌러 두면 다음 타가 끊김 없이 이어지오.",
			"대시로 공격 후딜레이를 끊을 수 있소. 대시 직후 공격은 내려찍기!",
		],
	},
	"3": {
		"name": "촌장", "role": "이야기 · 길잡이", "color": Color("8090c0"), "hat": Color("202028"),
		"shop": [],
		"lines": [
			{"id": "ch_first", "if": "first", "text": "하늘에 해가 둘, 달이 둘 떠오른 뒤로 낮엔 타 죽고 밤엔 얼어 죽게 되었네. 넘치는 해와 달의 힘이 괴물이 되어 마을까지 내려오고 있어."},
			{"id": "ch_first2", "if": "first", "text": "도령은 천지왕의 아들, 대별왕이지. 마을길 끝 박씨 나무 덩굴을 타고 오르면 괴물들의 땅이 시작되네. 언제나 처음부터 다시 걸어야 하는 길이지만, 마을 사람들이 힘을 보태 줄 걸세."},
			{"id": "ch_death", "if": "deaths>=1", "text": "돌아왔군. 마을은 언제나 여기 있네. 박씨를 모아 사람들에게 가 보게. 조금씩 강해질 걸세."},
			{"id": "ch_runs3", "if": "runs>=3", "text": "문 위의 그림을 잘 보게. 원소 신을 고르면 그 신의 기술이, 장터 문엔 도깨비가 기다리지."},
			{"id": "ch_boss", "if": "boss_kills>=1", "text": "문지기를 넘다니! 하지만 해와 달을 쏘려면 아직 멀었네. 소별왕도 그 너머 어딘가에 있다 하더군."},
		],
		"tips": [
			"서로 다른 원소의 기술 두 개를 끝까지(Lv5) 키우면, 먼 땅(3단계)에서 궁극기가 깨어난다 하네.",
			"젖은 적에게 번개를 치면 감전, 불붙은 적에게 번개를 치면 폭발한다네.",
			"대시는 두 번까지 연달아 쓸 수 있네. 위험할 땐 아끼지 말게.",
		],
	},
	"4": {
		"name": "도깨비 상인", "role": "시작 엽전 (박씨 나무) · 장식", "color": Color("60b070"), "hat": Color("e0c040"),
		"shop": ["coin", "decor"],
		"lines": [
			{"id": "dk_first", "if": "first", "text": "히히, 손님! 반짝이는 장식 하나 걸치면 힘도 세지고 멋도 나지. 영혼석만 있으면 돼!"},
			{"id": "dk_runs", "if": "runs>=2", "text": "길에서 항아리랑 상자를 깨면 엽전이 나와. 남은 엽전은 돌아올 때 영혼석으로 바꿔 주지, 히히."},
		],
		"tips": [
			"장터 문으로 들어오면 내 동생이 엽전 받고 물건을 판다구.",
			"'열매 주머니'를 키우면 엽전을 들고 출발하지.",
		],
	},
	"5": {
		"name": "바람 아이", "role": "대시 (박씨 나무)", "color": Color("a0d0e0"), "hat": Color("ffffff"),
		"shop": ["dash"],
		"lines": [
			{"id": "wd_first", "if": "first", "text": "형아! 영등할망이 바람을 조금 나눠 줬어. 박씨 주면 대시를 더 자주 쓰게 해 줄게!"},
		],
		"tips": [
			"대시하는 동안은 아무것도 안 맞아! 빨간 돌진 표시가 보이면 옆으로 슝!",
			"불씨 바닥은 불길이 높이 솟을 때만 뜨거워. 대시로 건너면 안 뜨거워!",
		],
	},
	"6": {
		"name": "기록지기 하르방", "role": "기록 보기", "color": Color("8a8a90"), "hat": Color("6a6a70"),
		"shop": ["stats"],
		"lines": [
			{"id": "rc_first", "if": "first", "text": "...나는 이 마을 돌하르방. 도령이 걸어간 길을 모두 새겨 두지."},
		],
		"tips": [
			"...기록은 거짓말을 하지 않네.",
		],
	},
}


# 조건 글자 하나를 검사
static func check(cond: String, seen_ids: Array, line_id: String) -> bool:
	if cond == "":
		return true
	if cond == "first":
		return true
	for key in ["runs", "deaths", "boss_kills", "best_room"]:
		if cond.begins_with(key + ">="):
			var need := int(cond.substr(key.length() + 2))
			return int(GameData.get(key)) >= need
	return false


# 이 NPC가 이번에 할 말을 고름
static func next_line(npc_id: String) -> String:
	var npc: Dictionary = NPCS[npc_id]
	for line in npc["lines"]:
		if line["id"] in GameData.seen_lines:
			continue
		if check(line["if"], GameData.seen_lines, line["id"]):
			GameData.seen_lines.append(line["id"])
			GameData.save_game()
			return line["text"]
	var tips: Array = npc["tips"]
	var i := int(GameData.talk_count.get(npc_id, 0)) % tips.size()
	GameData.talk_count[npc_id] = int(GameData.talk_count.get(npc_id, 0)) + 1
	return tips[i]


# 아직 안 들은 새 대사가 있나? (머리 위 "!" 표시용)
static func has_new(npc_id: String) -> bool:
	for line in NPCS[npc_id]["lines"]:
		if not line["id"] in GameData.seen_lines and check(line["if"], GameData.seen_lines, line["id"]):
			return true
	return false
