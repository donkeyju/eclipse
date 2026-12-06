# enemy.gd
# ---------------------------------------------------------------
# 적 하나입니다. kind(종류)에 따라 행동이 달라집니다.
#   slime  : 주인공을 졸졸 쫓아와 몸통 박치기
#   archer : 거리를 두고 화살(탄)을 쏨
#   brute  : 잠깐 힘을 모았다가 돌진
#   boss   : 탄막 / 돌진 / 졸개 소환을 번갈아 사용
#
# ★ 원소 반응 (이 게임의 핵심 재미) ★
#   적에게 원소 상태가 남아 있을 때 "다른 원소"로 때리면 반응이 터집니다.
#   - 젖음 + 번개  → 감전 : 피해 2배 + 1초 기절
#   - 화상 + 물 / 젖음 + 불 → 증발 : 추가 피해 15
#   - 대전 + 불 / 화상 + 번개 → 과부하 : 주변 폭발 (다른 적도 피해)
# ---------------------------------------------------------------
class_name Enemy
extends Node2D

const STATS := {
	"slime":  {"hp": 30.0, "speed": 34.0, "radius": 9.0, "dmg": 10.0},
	"archer": {"hp": 24.0, "speed": 30.0, "radius": 9.0, "dmg": 8.0},
	"brute":  {"hp": 70.0, "speed": 26.0, "radius": 12.0, "dmg": 18.0},
	"boss":   {"hp": 900.0, "speed": 26.0, "radius": 20.0, "dmg": 22.0},
	# v0.11 새 몬스터
	"vinehand": {"hp": 40.0, "speed": 0.0, "radius": 10.0, "dmg": 12.0},   # 넝쿨손: 제자리 덫
	"crow":   {"hp": 22.0, "speed": 48.0, "radius": 8.0, "dmg": 8.0},      # 바람까마귀: 날아다님
	"elite":  {"hp": 210.0, "speed": 30.0, "radius": 15.0, "dmg": 20.0},   # 가시박 왕 (엘리트)
	"boss_l": {"hp": 270.0, "speed": 44.0, "radius": 14.0, "dmg": 16.0},   # 대박 괴물 왼쪽 반쪽 (근접)
	"boss_r": {"hp": 270.0, "speed": 26.0, "radius": 14.0, "dmg": 12.0},   # 오른쪽 반쪽 (씨앗 쏘기)
	# v0.12 2장 천지왕의 궁전
	"s2_jol":   {"hp": 30.0, "speed": 38.0, "radius": 9.0, "dmg": 11.0},    # 뇌졸: 몰려와 박치기
	"s2_drum":  {"hp": 46.0, "speed": 0.0, "radius": 11.0, "dmg": 12.0},    # 천둥북 고수: 제자리 충격파
	"s2_horse": {"hp": 60.0, "speed": 30.0, "radius": 12.0, "dmg": 16.0},   # 구름말: 돌진 + 전기 줄
	"s2_guard": {"hp": 64.0, "speed": 24.0, "radius": 11.0, "dmg": 16.0},   # 궁전 창졸: 정면 방패 + 긴 창
	"s2_boy":   {"hp": 30.0, "speed": 40.0, "radius": 8.0, "dmg": 6.0},     # 뇌고 동자: 동료에게 번개 껍질
	"s2_elite": {"hp": 230.0, "speed": 30.0, "radius": 16.0, "dmg": 20.0},  # 뇌해태 (엘리트)
	"sun_gen":  {"hp": 560.0, "speed": 30.0, "radius": 18.0, "dmg": 20.0},  # 해문장 (보스)
	"moon_gen": {"hp": 560.0, "speed": 30.0, "radius": 18.0, "dmg": 18.0},  # 달문장 (보스)
	# v0.13 3장 해 사냥
	"s3_bul":    {"hp": 26.0, "speed": 40.0, "radius": 8.0, "dmg": 10.0},   # 불똥이: 몰려와 박치기, 죽은 자리에 불씨
	"s3_mirror": {"hp": 40.0, "speed": 0.0, "radius": 10.0, "dmg": 14.0},   # 볕살 거울: 제자리 광선
	"s3_boar":   {"hp": 70.0, "speed": 28.0, "radius": 12.0, "dmg": 18.0},  # 불멧돼지: 돌진 + 불길, 벽에 쾅 → 기절
	"s3_hwaro":  {"hp": 50.0, "speed": 26.0, "radius": 10.0, "dmg": 8.0},   # 화로 지기: 동료 공격력 올림
	"s3_heuk":   {"hp": 34.0, "speed": 22.0, "radius": 10.0, "dmg": 22.0},  # 흑점 덩이: 부풀었다 폭발
	"s3_elite":  {"hp": 240.0, "speed": 44.0, "radius": 15.0, "dmg": 20.0}, # 삼족오 (엘리트, 날아다님)
	"second_sun": {"hp": 1100.0, "speed": 0.0, "radius": 30.0, "dmg": 22.0}, # 두 번째 해 (보스, 떠 있음)
}
const BOSS_KINDS := ["boss", "boss_l", "boss_r", "sun_gen", "moon_gen", "second_sun"]
const ELITE_KINDS := ["elite", "s2_elite", "s3_elite"]
const ELITE_NAMES := {"elite": "가시박 왕", "s2_elite": "뇌해태", "s3_elite": "삼족오"}
const SUN_KIN := ["s3_bul", "s3_mirror", "s3_boar", "s3_hwaro", "s3_heuk", "s3_elite", "second_sun", "sun_gen"]   # 해 계열: 화상 안 걸림, 물은 증발
const FLYERS := ["crow", "s3_elite"]      # 날아서 벽을 넘음
const STAGE_HP := {2: 1.5, 3: 2.1, 4: 2.8}        # 장마다 일반 몬스터 체력 배율
const THUNDER_KIN := ["s2_jol", "s2_drum", "s2_horse", "s2_guard", "s2_boy", "s2_elite"]   # 천둥 계열: 대전 상태로 시작, 번개 피해 절반
const CELESTIAL_KINDS := ["sun_gen", "moon_gen", "second_sun"]   # 해·달 계열 (천근 활 +20%)
const STATIONARY := ["vinehand", "s2_drum", "s3_mirror", "second_sun"]
# 엘리트 특성 (하나를 무작위로)
const ELITE_TRAITS := {"swift": "날쌘", "tough": "단단한", "rage": "성난"}

var main
var kind := "slime"
var hp := 30.0
var max_hp := 30.0
var speed := 40.0
var radius := 6.0
var contact_dmg := 10.0

var knock_vel := Vector2.ZERO   # 맞고 밀려나는 속도
var wall_slam_cd := 0.0          # 벽 쾅 연속 방지
var drop_h := 70.0               # 등장할 때 떨어지는 높이 (그리기만 위로 띄움)
var flash := 0.0
var ai_timer := 0.0
var ai_state := "move"
var charge_dir := Vector2.ZERO
var boss_pattern := 0

# 원소 상태 (남은 시간, 초)
var burn := 0.0       # 화상: 0.5초마다 피해
var wet := 0.0        # 젖음: 이동 속도 절반
var charged := 0.0    # 대전: 번개를 맞은 상태
var stun := 0.0       # 기절: 못 움직임
var burn_tick := 0.0
var stagger := 0.0    # 맞으면 잠깐 경직 (행동 멈춤)
var squash := 0.0     # 맞으면 납작해졌다 돌아오는 연출
# v0.11 새 원소 상태
var chill := 0        # 냉기 쌓인 수 (3이면 빙결)
var chill_t := 0.0    # 냉기가 사라지기까지
var frozen := 0.0     # 빙결: 못 움직임, 받는 피해 +20%
var slowed := 0.0     # 큰 적은 빙결 대신 느려짐
var mark_t := 0.0     # 저승표: 0이 되면 터짐
var mark_acc := 0.0   # 저승표가 붙은 동안 받은 피해
var rooted := 0.0     # 속박: 제자리에 묶임 (공격은 함)
var bloom := 0.0      # 개화: 쓰러지면 꽃이 터짐
var airborne := 0.0   # 부유: 공중에 떠서 행동 못 함
var weak := 0.0       # 약화: 주는 피해가 줄어듦
var confused := 0.0   # 싸움꽃: 다른 적을 공격
var confuse_hit := 0.0
# 엘리트·보스
var shell := 0        # 엘리트 껍질 (반응 3번이면 깨짐)
var trait_id := ""
var split_done := false
var fly_h := 0.0      # 바람까마귀가 떠 있는 높이 (그림만)
# v0.12 2장
var kin_t := 0.0          # 천둥 계열: 대전이 풀리면 다시 걸리기까지
var barrier := 0.0        # 뇌고 동자가 씌워 준 번개 껍질 (피해를 먼저 막음, 반응은 3배로 깎음)
var guard_dir := Vector2.LEFT   # 창졸 방패가 향한 방향 (천천히 돌아감)
var charge_from := Vector2.ZERO # 돌진 시작 자리 (구름말 전기 줄)
var pattern_hit := false  # 이번 공격이 이미 맞혔는지
var enraged := false      # 보스: 짝이 쓰러지면 분노
var enrage_t := 0.0       # 분노 그림을 보여 줄 시간
var evap_cd := 0.0        # 해 계열 증발 간격
# v0.13 3장
var last_el := ""         # 마지막으로 맞은 원소 (불똥이: 물로 잡으면 불씨가 안 남음)
var trail_t := 0.0        # 불멧돼지 불길 간격
var buff_t := 0.0         # 화로 지기가 올려 준 공격력 (남은 시간)
var brazier_hp := 4       # 화로 지기의 화로 (평타 4번 또는 물 한 번이면 깨짐)
var fizzled := false      # 흑점 덩이가 물에 꺼졌는지
var dive_to := Vector2.ZERO   # 삼족오가 내리꽂을 곳
var spots := 0            # 두 번째 해: 열린 흑점 수
var spot_hits := 0
var sun_cycle := 0

# v0.10: 1스테이지 몬스터 그림 (48x48 칸 가로 한 줄, 발 줄 44, SW = 왼쪽 아래를 봄 / NW = 왼쪽 위)
# v0.11: 칸 크기(cell)와 발 줄(feet)이 몬스터마다 다름 (보스 96칸, 반쪽·엘리트 64칸)
const SPRITE_SET := {"slime": "s1_bakbeolle", "archer": "s1_seed_spitter", "brute": "s1_gulleobak",
	"vinehand": "s1_vinehand", "crow": "s1_wind_crow", "elite": "s1_gasibak_elite",
	"boss": "s1_daebak_boss", "boss_l": "s1_daebak_half_L", "boss_r": "s1_daebak_half_R",
	"s2_jol": "s2_noejol", "s2_drum": "s2_cheondungbuk", "s2_horse": "s2_gureummal", "s2_guard": "s2_changjol",
	"s2_boy": "s2_noego", "s2_elite": "s2_noehaetae_elite", "sun_gen": "s2_haemunjang_boss", "moon_gen": "s2_dalmunjang_boss",
	"s3_bul": "s3_buldongi", "s3_mirror": "s3_mirror", "s3_boar": "s3_fireboar", "s3_hwaro": "s3_hwaro", "s3_heuk": "s3_heukjeom",
	"s3_elite": "s3_samjogo_elite", "second_sun": "s3_second_sun_boss"}
const CELLS := {"boss": [96, 92.0], "boss_l": [64, 60.0], "boss_r": [64, 60.0], "elite": [64, 60.0], "crow": [48, 41.0],
	"s2_elite": [64, 60.0], "sun_gen": [96, 92.0], "moon_gen": [96, 92.0], "s3_elite": [64, 56.0], "second_sun": [128, 112.0]}
const X_OFFSET := {"s2_guard": -6.0}   # 창졸 그림은 몸이 칸 가운데보다 오른쪽에 있음 (창을 앞으로 뻗을 자리)
const ACTIONS := ["idle", "walk", "windup", "attack", "roll", "hit", "death",
	"seed_windup", "seed_attack", "roll_windup", "split",
	"shield", "charge", "cast", "run", "enraged", "throw", "fire",
	"stunned", "broken", "swell", "burst", "fizzle", "fly", "rise", "dive", "fan", "sunspots", "blast"]
static var msheets := {}       # "slime/SW/walk" -> 그림
var anim_t := 0.0              # 동작 그림 넘기기용 시간
var attack_t := 0.0            # 공격 그림을 보여 줄 남은 시간 (쏘기·박치기 직후)
var moved := false             # 이번 프레임에 움직였는지 (걷기/서 있기 고르기)
var face_back := false         # 화면 위쪽을 보는 중이면 NW 그림
var face_flip := false         # 오른쪽을 보면 좌우 반전


static func _load_msheets() -> void:
	if not msheets.is_empty():
		return
	for kind in SPRITE_SET.keys():
		for dir in ["SW", "NW"]:
			for act in ACTIONS:
				var path := "res://art/sprites/monsters/%s/%s_%s.png" % [SPRITE_SET[kind], dir, act]
				if ResourceLoader.exists(path):
					msheets["%s/%s/%s" % [kind, dir, act]] = load(path)
	msheets["spear"] = load("res://art/sprites/monsters/s2_dalmunjang_boss/spear_projectile.png")
	msheets["feather"] = load("res://art/sprites/monsters/s3_samjogo_elite/feather_projectile.png")


func setup(_main, _kind: String, room: int) -> void:
	main = _main
	kind = _kind
	var s: Dictionary = STATS[kind]
	# 방이 깊어질수록 체력이 15%씩 늘어남
	max_hp = s["hp"] * (1.0 + 0.15 * (room - 1))
	hp = max_hp
	speed = s["speed"]
	radius = s["radius"]
	contact_dmg = s["dmg"]
	ai_timer = randf_range(0.5, 1.5)
	if kind in BOSS_KINDS:
		pass
	elif STAGE_HP.has(main.stage):
		max_hp *= STAGE_HP[main.stage]   # 2장 1.5배, 3장 2.1배
		hp = max_hp
	if kind in THUNDER_KIN:
		charged = 4.0   # 천둥 계열: 처음부터 대전 (불 한 방이면 과부하)
	if kind == "s2_guard":
		guard_dir = (main.player.position - position).normalized() if main.player.position != position else Vector2.LEFT
	if kind in ELITE_KINDS:
		shell = 3
		trait_id = ELITE_TRAITS.keys()[randi() % ELITE_TRAITS.size()]
		match trait_id:
			"swift": speed *= 1.35
			"tough":
				max_hp *= 1.3
				hp = max_hp
	if kind == "crow":
		fly_h = 12.0
	if kind == "s3_elite":
		fly_h = 10.0
	if kind == "second_sun":
		fly_h = 26.0
	add_to_group("enemies")
	_load_msheets()


func is_big() -> bool:
	return kind in BOSS_KINDS or kind in ELITE_KINDS


# 해문장·달문장의 짝 (살아 있으면)
func partner():
	if not kind in ["sun_gen", "moon_gen"]:
		return null
	for e in get_tree().get_nodes_in_group("enemies"):
		if e != self and e.kind in ["sun_gen", "moon_gen"]:
			return e
	return null


# 적이 주는 피해 (약화되면 줄어듦: 기본 20% + 짙은 향기)
func out_dmg(base: float) -> float:
	if buff_t > 0.0:
		base *= 1.3   # 화로 지기의 불기운
	if weak > 0.0:
		return base * maxf(0.3, 1.0 - 0.2 - 0.06 * main.player.lv("heavy_scent"))
	return base


func _process(delta: float) -> void:
	var player = main.player
	# 등장: 위에서 떨어지듯 내려옴 (떨어지는 동안은 아무것도 안 함)
	if drop_h > 0.0:
		drop_h = max(drop_h - 280.0 * delta, 0.0)
		if drop_h == 0.0:
			main.spawn_effect("ring", position, {"radius": radius + 8.0, "color": Color("c06080")})
			main.shake(1.5)
		queue_redraw()
		return
	flash = max(flash - delta, 0.0)
	anim_t += delta
	attack_t = max(attack_t - delta, 0.0)
	ai_timer -= delta
	wet = max(wet - delta, 0.0)
	charged = max(charged - delta, 0.0)
	stun = max(stun - delta, 0.0)
	stagger = max(stagger - delta, 0.0)
	squash = max(squash - delta * 5.0, 0.0)
	frozen = max(frozen - delta, 0.0)
	slowed = max(slowed - delta, 0.0)
	rooted = max(rooted - delta, 0.0)
	bloom = max(bloom - delta, 0.0)
	weak = max(weak - delta, 0.0)
	confused = max(confused - delta, 0.0)
	enrage_t = max(enrage_t - delta, 0.0)
	buff_t = max(buff_t - delta, 0.0)
	evap_cd = max(evap_cd - delta, 0.0)
	# 천둥 계열: 대전이 풀리면 3초 뒤 다시 대전
	if kind in THUNDER_KIN and charged <= 0.0:
		kin_t += delta
		if kin_t >= 3.0:
			kin_t = 0.0
			charged = 4.0
	elif kind in THUNDER_KIN and charged < 1.0:
		charged = 4.0   # 시간이 지나 풀리지는 않음 (반응으로만 풀림)
	# 달문장: 항상 젖어 있음 (감전으로 마르면 3초 뒤 다시 젖음)
	if kind == "moon_gen" and wet <= 0.0:
		kin_t += delta
		if kin_t >= 3.0:
			kin_t = 0.0
			wet = 3.0
	elif kind == "moon_gen" and wet < 1.0:
		wet = 3.0
	if chill > 0:
		chill_t -= delta
		if chill_t <= 0.0:
			chill = 0
	if airborne > 0.0:
		airborne -= delta
		if airborne <= 0.0:
			take_hit(4.0, "", Vector2.ZERO, false)   # 떨어지며 쿵
			main.spawn_effect("dust", position, {"color": Color("c8b8a0")})
			if hp <= 0.0:
				return
	if mark_t > 0.0:
		mark_t -= delta
		if mark_t <= 0.0:
			detonate_mark()
			if hp <= 0.0:
				return

	# 화상 지속 피해
	if burn > 0.0:
		burn -= delta
		burn_tick += delta
		if burn_tick >= 0.5:
			burn_tick = 0.0
			take_hit(3.0, "", Vector2.ZERO, false)
			if hp <= 0.0:
				return

	var prev_pos := position
	# 불씨 바닥 위에 있으면 적도 불이 붙음
	if not is_big() and not kind in FLYERS and not kind in SUN_KIN and main.room_map.is_hazard(position) and burn <= 0.0:
		burn = 1.0
	# 넉백(밀려남)
	position += knock_vel * delta
	knock_vel = knock_vel.move_toward(Vector2.ZERO, 700.0 * delta)

	# 보스는 경직 안 됨 (돌진 중에도 안 멈춤)
	var staggered := stagger > 0.0 and not is_big() and ai_state != "charge"
	var held := frozen > 0.0 or airborne > 0.0
	var before_ai := position
	if ai_state == "split":
		_split_tick()
	elif confused > 0.0 and stun <= 0.0 and not held:
		_confused_ai(delta)
	elif stun <= 0.0 and not staggered and not held and not player.dead and player.unseen <= 0.0:
		var slow := 0.5 if (wet > 0.0 and kind != "moon_gen") or slowed > 0.0 else 1.0
		if enraged:
			slow *= 1.3   # 분노: 1.3배 빠름
		match kind:
			"slime":
				_chase(player.position, speed * slow, delta)
			"archer":
				_archer_ai(player, slow, delta)
			"brute":
				_brute_ai(player, slow, delta)
			"boss":
				_boss_ai(player, slow, delta)
			"vinehand":
				_vine_ai(player)
			"crow":
				_crow_ai(player, slow, delta)
			"elite":
				_brute_ai(player, slow, delta)

			"boss_l":
				_half_l_ai(player, slow, delta)
			"boss_r":
				_half_r_ai(player, slow, delta)
			"s2_jol":
				_half_l_ai(player, slow, delta)   # 뇌졸: 다가와서 박치기 돌진 (반쪽 박과 같은 몸통)
			"s2_drum":
				_drum_ai(player)
			"s2_horse", "s2_elite":
				_brute_ai(player, slow, delta)
			"s2_guard":
				_guard_ai(player, slow, delta)
			"s2_boy":
				_boy_ai(player, slow, delta)
			"sun_gen", "moon_gen":
				_general_ai(player, slow, delta)
			"s3_bul":
				_half_l_ai(player, slow, delta)
			"s3_mirror":
				_mirror_ai(player)
			"s3_boar":
				_brute_ai(player, slow, delta)
			"s3_hwaro":
				_hwaro_ai(player, slow, delta)
			"s3_heuk":
				_heuk_ai(player, slow, delta)
			"s3_elite":
				_samjogo_ai(player, slow, delta)
			"second_sun":
				_sun_ai(player)
	if rooted > 0.0 and ai_state != "split":
		position = before_ai   # 묶여 있으면 제자리 (공격은 함)

	# 적끼리 겹치지 않게 살짝 밀어내기
	for other in get_tree().get_nodes_in_group("enemies"):
		if other == self:
			continue
		var d: Vector2 = position - other.position
		var min_d: float = radius + other.radius
		if d.length() < min_d and d.length() > 0.01:
			position += d.normalized() * (min_d - d.length()) * 0.5

	var pre_clamp := position
	position = main.clamp_to_arena(position, radius)
	var before_wall := position
	if not kind in FLYERS and not kind in STATIONARY:   # 바람까마귀는 날아서 벽을 넘음, 넝쿨손·북 고수는 제자리
		position = main.room_map.resolve(prev_pos, position, radius * 0.7)
	elif kind in STATIONARY:
		position = prev_pos
	# 벽 쾅! 세게 밀려나다가 벽·소품에 부딪히면 추가 피해 + 큰 흔들림
	if knock_vel.length() > 150.0 and before_wall.distance_to(position) > 0.5 and wall_slam_cd <= 0.0:
		wall_slam_cd = 0.4
		var slam: float = 12.0 * main.player.power * minf(knock_vel.length() / 250.0, 1.6)
		knock_vel = -knock_vel * 0.25   # 살짝 튕겨 나옴
		stun = max(stun, 0.5)
		main.spawn_effect("burst", position, {"radius": 18.0, "color": Color("e8e0d0")})
		main.spawn_effect("text", position + Vector2(0, -6), {"text": "쾅!", "color": Color("ffe14d"), "big": true})
		main.shake(4.0)
		main.hitstop(0.07)
		main.zoom_punch(0.06)
		Sfx.play("heavy", 0.0)
		take_hit(slam, "", Vector2.ZERO, true)
		if hp <= 0.0:
			return
	wall_slam_cd = max(wall_slam_cd - delta, 0.0)
	# 불멧돼지: 돌진하다 벽에 부딪히면 2초 기절
	if kind == "s3_boar" and ai_state == "charge" and (before_wall.distance_to(position) > 0.5 or pre_clamp.distance_to(before_wall) > 0.5):
		ai_state = "move"
		ai_timer = 2.6
		stun = 2.0
		main.spawn_effect("text", position, {"lift": 16.0, "text": "쾅! 기절", "color": Color("ffe14d"), "big": true})
		main.spawn_effect("burst", position, {"radius": 20.0, "color": Color("e8e0d0")})
		main.shake(3.0)
		Sfx.play("heavy")
	z_index = int(position.x + position.y)
	moved = position.distance_to(prev_pos) > 0.05
	# 바라보는 방향: 돌진 중이면 돌진 방향, 아니면 주인공 쪽
	var look: Vector2 = charge_dir if ai_state in ["windup", "charge"] and charge_dir != Vector2.ZERO else player.position - position
	if kind == "s2_guard":
		look = guard_dir   # 창졸은 방패가 향한 쪽을 봄
	var sc: Vector2 = main.floor_dir_to_screen(look)
	face_flip = sc.x > 0
	face_back = sc.y < -0.15

	# 몸통 박치기 피해 (대시 중인 주인공은 몸을 통과 → 안 맞음)
	var to_me: Vector2 = position - player.position
	var harmless: bool = held or ai_state == "split" or confused > 0.0 or player.unseen > 0.0 or kind in STATIONARY or kind == "s3_heuk" or (kind == "s3_elite" and fly_h > 14.0)
	if to_me.length() < radius + Player.RADIUS and player.dash_time <= 0.0 and not harmless:
		player.take_damage(out_dmg(contact_dmg))
		attack_t = 0.3   # 박치기 그림
		# v0.9: 몸이 겹치지 않을 만큼만 자리를 옮김 (예전엔 매 프레임 밀어서 적이 칼 닿는 거리 밖으로 날아갔음)
		var away := to_me.normalized() if to_me.length() > 0.1 else Vector2.RIGHT.rotated(randf() * TAU)
		var want_pos: Vector2 = player.position + away * (radius + Player.RADIUS + 0.5)
		position = main.room_map.resolve(position, main.clamp_to_arena(want_pos, radius), radius * 0.7)

	queue_redraw()


func _chase(target: Vector2, spd: float, delta: float) -> void:
	position += (target - position).normalized() * spd * delta


func _archer_ai(player, slow: float, delta: float) -> void:
	var d: Vector2 = player.position - position
	if ai_state == "aim":
		# 쏘기 직전 0.4초 동안 멈춰서 번쩍임 (플레이어에게 신호)
		if ai_timer <= 0.0:
			_shoot(d.normalized(), 90.0)
			ai_state = "move"
			ai_timer = randf_range(1.8, 2.6)
		return
	# 너무 가까우면 멀어지고, 너무 멀면 다가감
	if d.length() < 70.0:
		position -= d.normalized() * speed * slow * delta
	elif d.length() > 120.0:
		position += d.normalized() * speed * slow * delta
	if ai_timer <= 0.0:
		ai_state = "aim"
		ai_timer = 0.4


func _brute_ai(player, slow: float, delta: float) -> void:
	var d: Vector2 = player.position - position
	match ai_state:
		"move":
			_chase(player.position, speed * slow, delta)
			if d.length() < 100.0 and ai_timer <= 0.0:
				ai_state = "windup"
				ai_timer = 0.6
				if trait_id == "rage" and hp < max_hp * 0.5:
					ai_timer = 0.35   # 성난 엘리트: 체력이 절반 아래면 더 빨리 돌진
				charge_dir = d.normalized()
		"windup":
			charge_dir = d.normalized()
			if ai_timer <= 0.0:
				ai_state = "charge"
				ai_timer = 0.45
				charge_from = position
		"charge":
			position += charge_dir * 210.0 * slow * delta   # v0.6: 더 빠르고 날카로운 돌진
			if kind == "s3_boar":
				trail_t -= delta
				if trail_t <= 0.0:
					trail_t = 0.08
					var z := EnemyZone.new()
					z.setup(main, "fire", position, {"r": 11.0, "life": 2.5, "dmg": out_dmg(6.0)})
					main.add_entity(z)
			if ai_timer <= 0.0:
				ai_state = "move"
				ai_timer = 1.3
				_charge_end()


# ===== 보스: 대박 괴물 (v0.11) =====
# 씨앗 뿌리기 / 굴러 돌진 / 박벌레 2마리 부르기를 번갈아 씀. 체력이 절반이 되면 둘로 쪼개짐
func _boss_ai(player, slow: float, delta: float) -> void:
	var d: Vector2 = player.position - position
	match ai_state:
		"move":
			_chase(player.position, speed * slow, delta)
			if ai_timer <= 0.0:
				boss_pattern = (boss_pattern + 1) % 3
				ai_state = "windup"
				ai_timer = 0.7
				anim_t = 0.0
		"windup":
			charge_dir = d.normalized()
			if ai_timer <= 0.0:
				match boss_pattern:
					0:  # 씨앗 뿌리기: 사방으로 씨앗 12발
						for i in 12:
							_shoot(Vector2.RIGHT.rotated(TAU * i / 12.0 + randf() * 0.2), 70.0)
						attack_t = 0.45
						ai_state = "move"
						ai_timer = 2.5
					1:  # 굴러 돌진
						ai_state = "charge"
						ai_timer = 0.7
					2:  # 박벌레 2마리 (적이 너무 많으면 안 부름)
						if get_tree().get_nodes_in_group("enemies").size() < 7:
							main.spawn_enemy("slime", position + Vector2(-24, 10))
							main.spawn_enemy("slime", position + Vector2(24, 10))
						attack_t = 0.45
						ai_state = "move"
						ai_timer = 2.5
		"charge":
			position += charge_dir * 140.0 * slow * delta
			if ai_timer <= 0.0:
				ai_state = "move"
				ai_timer = 2.0


# 돌진이 끝났을 때: 구름말은 지나간 자리에 전기 줄, 뇌해태는 앞으로 번개 3갈래
func _charge_end() -> void:
	if kind == "s2_horse" and position.distance_to(charge_from) > 10.0:
		var z := EnemyZone.new()
		z.setup(main, "spark", charge_from, {"b": position - charge_from, "life": 1.5, "dmg": out_dmg(8.0)})
		main.add_entity(z)
	elif kind == "s2_elite":
		for i in 3:
			var dir := charge_dir.rotated((i - 1) * 0.45)
			var pr := Projectile.new()
			pr.setup(main, position + dir * (radius + 2), dir * 120.0, out_dmg(12.0), "enemy", "")
			pr.ecolor = Color("f2e060")
			main.add_entity(pr)
			main.spawn_effect("bolt", Vector2.ZERO, {"points": [position, position + dir * 30.0], "color": Color("f2e060")})
		Sfx.play("zap")


# ===== v0.12 2장 몬스터 =====
# 천둥북 고수: 움직이지 않고 북을 쳐서 동그란 충격파를 보냄 (대시 무적으로 통과 가능)
func _drum_ai(player) -> void:
	match ai_state:
		"move":
			if ai_timer <= 0.0 and position.distance_to(player.position) < 170.0:
				ai_state = "windup"
				ai_timer = 0.8
				anim_t = 0.0
		"windup":
			if ai_timer <= 0.0:
				attack_t = 0.4
				var z := EnemyZone.new()
				z.setup(main, "wave", position, {"r": 82.0, "life": 0.75, "dmg": out_dmg(contact_dmg)})
				main.add_entity(z)
				main.shake(1.5)
				Sfx.play("heavy")
				ai_state = "move"
				ai_timer = randf_range(2.6, 3.4)


# 궁전 창졸: 방패를 든 쪽(guard_dir)이 천천히 주인공을 따라 돎. 가까우면 창으로 길게 찌름
func _guard_ai(player, slow: float, delta: float) -> void:
	var d: Vector2 = player.position - position
	if stun <= 0.0 and ai_state != "attack":
		var want := d.angle()
		var cur := guard_dir.angle()
		var turn := clampf(wrapf(want - cur, -PI, PI), -2.0 * delta, 2.0 * delta)   # 1초에 약 115도
		guard_dir = Vector2.RIGHT.rotated(cur + turn)
	match ai_state:
		"move":
			if d.length() > 40.0:
				position += d.normalized() * speed * slow * delta
			if d.length() < 70.0 and ai_timer <= 0.0:
				ai_state = "windup"
				ai_timer = 0.6
				pattern_hit = false
		"windup":
			charge_dir = guard_dir
			if ai_timer <= 0.0:
				ai_state = "attack"
				ai_timer = 0.3
				attack_t = 0.3
				Sfx.play("swing")
		"attack":
			# 창끝이 닿는 긴 네모 안이면 맞음
			var along := d.dot(guard_dir)
			var side := absf(d.dot(guard_dir.orthogonal()))
			if not pattern_hit and along > 0.0 and along < 66.0 and side < 11.0 and player.dash_time <= 0.0:
				pattern_hit = true
				player.take_damage(out_dmg(contact_dmg))
			if ai_timer <= 0.0:
				ai_state = "move"
				ai_timer = randf_range(1.4, 2.0)


# 창졸 방패: 정면(방패 쪽 ±60도)에서 온 공격은 거의 막음. 기절·빙결 중엔 방패를 내림
func _shield_blocks(from_dir: Vector2) -> bool:
	if kind != "s2_guard" or stun > 0.0 or frozen > 0.0 or airborne > 0.0:
		return false
	return from_dir != Vector2.ZERO and from_dir.normalized().dot(guard_dir) > 0.5


# 뇌고 동자: 주인공에게서 도망 다니다가 동료에게 번개 껍질을 씌움
func _boy_ai(player, slow: float, delta: float) -> void:
	var d: Vector2 = player.position - position
	match ai_state:
		"move":
			if d.length() < 130.0:
				position -= d.normalized() * speed * slow * delta
			else:
				position += d.normalized().orthogonal() * speed * 0.4 * slow * delta
			if ai_timer <= 0.0:
				ai_state = "windup"   # 그림은 cast
				ai_timer = 0.6
				anim_t = 0.0
		"windup":
			if ai_timer <= 0.0:
				var best = null
				for e in get_tree().get_nodes_in_group("enemies"):
					if e != self and e.barrier <= 0.0 and e.kind != "s2_boy" and position.distance_to(e.position) < 160.0:
						if best == null or position.distance_to(e.position) < position.distance_to(best.position):
							best = e
				if best != null:
					best.barrier = 14.0 * (1.0 + 0.15 * (main.room - 1))
					main.spawn_effect("bolt", Vector2.ZERO, {"points": [position, best.position], "color": Color("f2e060")})
					main.spawn_effect("ring", best.position, {"radius": best.radius + 6.0, "color": Color("f2e060")})
					Sfx.play("zap")
				attack_t = 0.4
				ai_state = "move"
				ai_timer = randf_range(3.5, 4.5)


# 해문장·달문장: 다가와서 큰 공격 (예고 → 공격 → 잠깐 쉼)
#   해문장: 내려베기(앞쪽 원) / 불칼(앞으로 긴 불길 바닥)
#   달문장: 긴 찌르기(앞쪽 긴 네모) / 얼음 창 던지기(떨어진 곳 얼음 바닥 = 느려짐)
func _general_ai(player, slow: float, delta: float) -> void:
	var d: Vector2 = player.position - position
	var wind := 0.55 if enraged else 0.75
	match ai_state:
		"move":
			if d.length() > 44.0:
				_chase(player.position, speed * slow, delta)
			if ai_timer <= 0.0:
				var near := d.length() < (80.0 if kind == "sun_gen" else 95.0)
				boss_pattern = 0 if near and randf() < 0.65 else 1
				ai_state = "windup"
				ai_timer = wind
				anim_t = 0.0
				charge_dir = d.normalized()
				pattern_hit = false
		"windup":
			if ai_timer > 0.25:
				charge_dir = d.normalized()   # 마지막 0.25초는 방향 고정 (피할 틈)
			if ai_timer <= 0.0:
				ai_state = "attack"
				ai_timer = 0.45
				attack_t = 0.45
				_general_strike(player)
		"attack":
			if ai_timer <= 0.0:
				ai_state = "move"
				ai_timer = randf_range(0.9, 1.4) * (0.7 if enraged else 1.0)


func _general_strike(player) -> void:
	var d: Vector2 = player.position - position
	if kind == "sun_gen":
		if boss_pattern == 0:
			# 내려베기: 앞쪽 원 안
			var c := position + charge_dir * 28.0
			main.spawn_effect("burst", c, {"radius": 40.0, "color": Color("ff8a3a")})
			main.shake(4.0)
			Sfx.play("heavy")
			if player.position.distance_to(c) < 40.0 + Player.RADIUS and player.dash_time <= 0.0:
				player.take_damage(out_dmg(contact_dmg))
		else:
			# 불칼: 앞으로 불길 바닥 5개
			for i in 5:
				var z := EnemyZone.new()
				z.setup(main, "fire", main.clamp_to_arena(position + charge_dir * (30.0 + i * 26.0), 8.0), {"r": 15.0, "life": 3.0, "delay": i * 0.06, "dmg": out_dmg(9.0)})
				main.add_entity(z)
			Sfx.play("boom")
	else:
		if boss_pattern == 0:
			# 긴 찌르기
			var along := d.dot(charge_dir)
			var side := absf(d.dot(charge_dir.orthogonal()))
			main.spawn_effect("bolt", Vector2.ZERO, {"points": [position, position + charge_dir * 86.0], "color": Color("a8d0e8")})
			Sfx.play("swing")
			if along > 0.0 and along < 86.0 and side < 12.0 and player.dash_time <= 0.0:
				player.take_damage(out_dmg(contact_dmg))
		else:
			# 얼음 창 던지기 (멈춘 곳에 얼음 바닥)
			var pr := Projectile.new()
			pr.setup(main, position + charge_dir * (radius + 4.0), charge_dir * 150.0, out_dmg(12.0), "enemy", "")
			pr.tex = msheets.get("spear")
			pr.land_zone = "ice"
			pr.life = 1.6
			main.add_entity(pr)
			Sfx.play("shoot")


# ===== v0.13 3장 몬스터 =====
# 볕살 거울: 땅에 박힌 구리 거울. 0.8초 조준선(빨간 줄)을 보여 준 뒤 긴 광선
func _mirror_ai(player) -> void:
	var d: Vector2 = player.position - position
	match ai_state:
		"move":
			if ai_timer <= 0.0 and d.length() < 230.0:
				ai_state = "windup"
				ai_timer = 0.8
				anim_t = 0.0
				charge_dir = d.normalized()
		"windup":
			if ai_timer > 0.25:
				charge_dir = d.normalized()   # 마지막 0.25초는 방향 고정 (피할 틈)
			if ai_timer <= 0.0:
				var z := EnemyZone.new()
				z.setup(main, "beam", position + charge_dir * 6.0, {"b": charge_dir * 230.0, "life": 0.25, "dmg": out_dmg(contact_dmg)})
				main.add_entity(z)
				attack_t = 0.4
				Sfx.play("zap")
				ai_state = "move"
				ai_timer = randf_range(2.8, 3.4)


# 화로 지기: 거리를 두고 다니며 4.5초마다 화로를 흔들어 주변 동료 공격력 +30% (5초). 화로가 깨지면 못 함
func _hwaro_ai(player, slow: float, delta: float) -> void:
	var d: Vector2 = player.position - position
	var spd := speed * slow * (0.6 if brazier_hp <= 0 else 1.0)
	if ai_state == "windup":
		if ai_timer <= 0.0:
			for e in get_tree().get_nodes_in_group("enemies"):
				if e.position.distance_to(position) < 100.0:
					e.buff_t = 5.0
			main.spawn_effect("ring", position, {"radius": 100.0, "color": Color("e8892e")})
			if d.length() < 100.0 and main.room_map.theme == "s3":
				player.heat = minf(player.heat + 15.0, 100.0)   # 화로 열기가 주인공도 데움
			Sfx.play("fire")
			ai_state = "move"
			ai_timer = randf_range(4.0, 5.0)
		return
	if d.length() < 70.0:
		position -= d.normalized() * spd * delta
	elif d.length() > 110.0:
		position += d.normalized() * spd * delta
	if ai_timer <= 0.0 and brazier_hp > 0:
		ai_state = "windup"
		ai_timer = 0.7
		anim_t = 0.0


# 흑점 덩이: 천천히 다가와 1초 부풀고 폭발. 부풀 때 물을 맞으면 피식 꺼짐
func _heuk_ai(player, slow: float, delta: float) -> void:
	var d: Vector2 = player.position - position
	match ai_state:
		"move":
			_chase(player.position, speed * slow, delta)
			if d.length() < 38.0:
				ai_state = "windup"
				ai_timer = 1.0
				anim_t = 0.0
		"windup":
			if ai_timer <= 0.0:
				hp = 0.0
				die()   # 펑 (die 에서 폭발)


func _heuk_explode() -> void:
	var r := 44.0
	main.spawn_effect("burst", position, {"radius": r, "color": Color("ff7a2a")})
	main.shake(4.0)
	Sfx.play("boom")
	var p = main.player
	if p.position.distance_to(position) < r + Player.RADIUS and p.dash_time <= 0.0:
		p.take_damage(out_dmg(contact_dmg))
	for e in get_tree().get_nodes_in_group("enemies"):
		if e != self and e.position.distance_to(position) < r + e.radius:
			e.call_deferred("take_hit", 15.0, "", (e.position - position).normalized() * 120.0)


# 삼족오 (엘리트): 주인공 주위를 날다가 깃털 불화살 부채꼴, 또는 하늘로 떴다 내리꽂기
func _samjogo_ai(player, slow: float, delta: float) -> void:
	var d: Vector2 = player.position - position
	match ai_state:
		"move":
			fly_h = move_toward(fly_h, 10.0, 40.0 * delta)
			var tangent := d.normalized().orthogonal()
			var radial := d.normalized() * (d.length() - 90.0) * 0.03
			position += (tangent + radial).normalized() * speed * slow * delta
			if ai_timer <= 0.0:
				anim_t = 0.0
				if randf() < 0.5:
					ai_state = "windup"   # 깃털 부채꼴
					ai_timer = 0.6
					charge_dir = d.normalized()
				else:
					ai_state = "rise"     # 떠오르기 → 내리꽂기
					ai_timer = 0.7
					dive_to = player.position
		"windup":
			charge_dir = d.normalized()
			if ai_timer <= 0.0:
				for i in 5:
					var dir := charge_dir.rotated((i - 2) * 0.25)
					var pr := Projectile.new()
					pr.setup(main, position + dir * (radius + 2), dir * 110.0, out_dmg(10.0), "enemy", "")
					pr.tex = msheets.get("feather")
					main.add_entity(pr)
				attack_t = 0.45
				Sfx.play("shoot")
				ai_state = "move"
				ai_timer = randf_range(2.2, 3.0)
		"rise":
			fly_h = move_toward(fly_h, 44.0, 80.0 * delta)
			if ai_timer > 0.3:
				dive_to = player.position   # 마지막 0.3초는 내리꽂을 곳 고정
			if ai_timer <= 0.0:
				ai_state = "charge"
				ai_timer = 0.3
				charge_dir = (dive_to - position).normalized()
		"charge":
			var left := maxf(ai_timer, 0.05)
			position = position.move_toward(dive_to, position.distance_to(dive_to) / left * delta)
			fly_h = move_toward(fly_h, 0.0, 150.0 * delta)
			if ai_timer <= 0.0:
				var z := EnemyZone.new()
				z.setup(main, "burst", position, {"r": 34.0, "life": 0.3, "dmg": out_dmg(contact_dmg)})
				main.add_entity(z)
				ai_state = "move"
				ai_timer = randf_range(2.2, 3.0)


# 두 번째 해 (보스): 움직이지 않음. 햇살 기둥 → 불똥이 부르기 → 햇살 기둥 → 흑점 열림 → 햇살 기둥 → 열기 폭발 … 반복
#   흑점이 열려 있을 때만 크게 아픔 (3배). 닫혀 있으면 0.3배
#   열기 폭발: 3초 예고 → 구름 그늘 밖에 있으면 큰 피해
const SUN_ORDER := [0, 1, 0, 2, 0, 3]


func _sun_ai(player) -> void:
	match ai_state:
		"move":
			if ai_timer <= 0.0:
				var pat: int = SUN_ORDER[sun_cycle % SUN_ORDER.size()]
				sun_cycle += 1
				boss_pattern = pat
				anim_t = 0.0
				match pat:
					0:   # 햇살 기둥: 주인공 자리 + 주변 3곳에 예고 원 → 펑
						var spots_at := [player.position]
						for i in 3:
							spots_at.append(main.room_map.random_free_spot(player.position, 20.0, 90.0))
						for sp in spots_at:
							var z := EnemyZone.new()
							z.setup(main, "burst", sp, {"r": 26.0, "delay": 1.0, "life": 0.3, "dmg": out_dmg(18.0)})
							main.add_entity(z)
						ai_state = "windup"
						ai_timer = 1.2
					1:   # 불똥이 부르기
						if get_tree().get_nodes_in_group("enemies").size() < 6:
							for o in [Vector2(-30, 20), Vector2(30, 20)]:
								var e: Enemy = main.spawn_enemy("s3_bul", position + o)
								e.drop_h = 30.0
						ai_state = "windup"
						ai_timer = 0.8
					2:   # 흑점 열림
						ai_state = "spots"
						ai_timer = 5.0
						spots = 3
						spot_hits = 0
						main.hud.show_message("흑점이 열렸다! 지금 공격하세요", Color("ffd070"), 2.0)
					3:   # 열기 폭발 예고
						ai_state = "blast"
						ai_timer = 3.0
						main.hud.show_message("열기 폭발! 구름 그늘로 숨으세요", Color("ff6a3a"), 2.5)
		"windup":
			if ai_timer <= 0.0:
				ai_state = "move"
				ai_timer = 1.6
		"spots":
			if ai_timer <= 0.0 or spots <= 0:
				spots = 0
				ai_state = "move"
				ai_timer = 1.4
		"blast":
			if ai_timer <= 0.0:
				attack_t = 0.45
				main.shake(8.0)
				main.zoom_punch(0.1)
				Sfx.play("boom")
				main.spawn_effect("burst", player.position, {"radius": 60.0, "color": Color("ff8a3a")})
				if not main.room_map.in_shade(player.position) and player.dash_time <= 0.0:
					player.take_damage(out_dmg(26.0))
					player.heat = minf(player.heat + 40.0, 100.0)
				else:
					main.spawn_effect("text", player.position, {"text": "그늘에서 버팀!", "color": Color("a8c8e8")})
				ai_state = "move"
				ai_timer = 1.6


# 짝이 쓰러지면 분노 (더 빨라지고 쉬는 시간이 짧아짐)
func enrage() -> void:
	if enraged:
		return
	enraged = true
	enrage_t = 1.0
	main.spawn_effect("ring", position, {"radius": radius + 16.0, "color": Color("ff6040")})
	main.shake(5.0)


# 쪼개지는 중 (무적). 그림이 끝나면 반쪽 박 둘이 튀어나옴
func _split_tick() -> void:
	if ai_timer > 0.0:
		return
	var halves := [["boss_l", Vector2(-16, 12)], ["boss_r", Vector2(16, -12)]]
	for h in halves:
		var e: Enemy = main.spawn_enemy(h[0], position + h[1])
		e.drop_h = 0.0
		e.ai_timer = 0.8
		e.knock_vel = h[1].normalized() * 160.0
	main.spawn_effect("burst", position, {"radius": 40.0, "color": Color("e8d8b0")})
	main.shake(6.0)
	main.hitstop(0.15)
	main.hud.show_message("대박 괴물이 둘로 쪼개졌다!", Color("ffb070"), 2.0)
	Sfx.play("boom")
	remove_from_group("enemies")
	queue_free()


# 왼쪽 반쪽: 빠르게 쫓아와 덥석 물기
func _half_l_ai(player, slow: float, delta: float) -> void:
	var d: Vector2 = player.position - position
	match ai_state:
		"move":
			_chase(player.position, speed * slow, delta)
			if d.length() < 40.0 and ai_timer <= 0.0:
				ai_state = "windup"
				ai_timer = 0.35
		"windup":
			charge_dir = d.normalized()
			if ai_timer <= 0.0:
				ai_state = "charge"
				ai_timer = 0.22
				attack_t = 0.4
		"charge":
			position += charge_dir * 190.0 * slow * delta
			if ai_timer <= 0.0:
				ai_state = "move"
				ai_timer = 1.0


# 오른쪽 반쪽: 거리를 두고 씨앗 3발씩
func _half_r_ai(player, slow: float, delta: float) -> void:
	var d: Vector2 = player.position - position
	if ai_state == "aim":
		if ai_timer <= 0.0:
			for i in 3:
				_shoot(d.normalized().rotated((i - 1) * 0.3), 85.0)
			ai_state = "move"
			ai_timer = randf_range(1.5, 2.1)
		return
	if d.length() < 80.0:
		position -= d.normalized() * speed * slow * delta
	elif d.length() > 130.0:
		position += d.normalized() * speed * slow * delta
	if ai_timer <= 0.0:
		ai_state = "aim"
		ai_timer = 0.45


# 넝쿨손: 움직이지 않는 덫. 가까이 오면 움켜쥠
func _vine_ai(player) -> void:
	var d: Vector2 = player.position - position
	match ai_state:
		"move":
			if d.length() < 46.0 and ai_timer <= 0.0:
				ai_state = "windup"
				ai_timer = 0.5
		"windup":
			if ai_timer <= 0.0:
				attack_t = 0.3
				if d.length() < 52.0 and player.dash_time <= 0.0:
					player.take_damage(out_dmg(contact_dmg))
				main.spawn_effect("ring", position, {"radius": 46.0, "color": Color("6a7a3a")})
				ai_state = "move"
				ai_timer = 1.6


# 바람까마귀: 주인공 주위를 빙빙 돌다가 내리꽂음
func _crow_ai(player, slow: float, delta: float) -> void:
	var d: Vector2 = player.position - position
	match ai_state:
		"move":
			var tangent := d.normalized().orthogonal()
			var radial := d.normalized() * (d.length() - 80.0) * 0.03
			position += (tangent + radial).normalized() * speed * slow * delta
			if ai_timer <= 0.0:
				ai_state = "windup"
				ai_timer = 0.5
		"windup":
			charge_dir = d.normalized()
			if ai_timer <= 0.0:
				ai_state = "charge"
				ai_timer = 0.45
				attack_t = 0.45
		"charge":
			position += charge_dir * 200.0 * slow * delta
			if ai_timer <= 0.0:
				ai_state = "move"
				ai_timer = randf_range(2.0, 3.0)


# 싸움꽃에 홀림: 가장 가까운 다른 적에게 달려들어 박치기
func _confused_ai(delta: float) -> void:
	confuse_hit = max(confuse_hit - delta, 0.0)
	var best = null
	for o in get_tree().get_nodes_in_group("enemies"):
		if o != self and (best == null or position.distance_to(o.position) < position.distance_to(best.position)):
			best = o
	if best == null or kind == "vinehand":
		return
	_chase(best.position, maxf(speed, 30.0), delta)
	if position.distance_to(best.position) < radius + best.radius + 2.0 and confuse_hit <= 0.0:
		confuse_hit = 0.5
		best.take_hit(contact_dmg, "", (best.position - position).normalized() * 120.0)


func _shoot(dir: Vector2, spd: float) -> void:
	Sfx.play("shoot")
	attack_t = 0.3   # 쏘는 그림
	var p := Projectile.new()
	p.setup(main, position + dir * (radius + 2), dir * spd, out_dmg(8.0 if not is_big() else 12.0), "enemy", "")
	main.add_entity(p)


# ===== 맞았을 때 =====
# element: 원소 id 또는 "" (원소 없음)
func take_hit(dmg: float, element: String, knock: Vector2, show_text: bool = true, crit: bool = false) -> void:
	if hp <= 0.0 or ai_state == "split":
		return
	# v0.12 창졸 방패: 정면에서 온 공격은 85% 막음 (원소 상태는 걸림 → 감전 기절로 방패를 내리게)
	var from_dir: Vector2 = -knock if knock.length() > 0.0 else main.player.position - position
	var blocked := _shield_blocks(from_dir)
	var reaction := ""
	if element != "":
		var result := _apply_element(element, dmg)
		dmg = result[0]
		reaction = result[1]
	if element == "lightning" and kind in THUNDER_KIN:
		dmg *= 0.5   # 천둥 계열은 번개가 덜 아픔
	var last_two: String = last_el   # 반응 입자 섞기용: 바로 전에 맞은 원소
	if element != "":
		last_el = element
	# 화로 지기: 물 한 번 또는 4번 맞으면 화로가 깨짐 → 느려지고 더는 동료를 못 도움
	if kind == "s3_hwaro" and brazier_hp > 0:
		brazier_hp = 0 if element == "water" else brazier_hp - 1
		if brazier_hp <= 0:
			main.spawn_effect("text", position, {"lift": 18.0, "text": "화로 깨짐", "color": Color("ffb070")})
			main.spawn_effect("burst", position, {"radius": 16.0, "color": Color("e8892e")})
	# 흑점 덩이: 부푸는 중에 물을 맞으면 피식 꺼짐 (폭발 없음)
	if kind == "s3_heuk" and ai_state == "windup" and element == "water":
		fizzled = true
		main.spawn_effect("text", position, {"lift": 14.0, "text": "피식…", "color": Color("a8d0e8")})
		hp = 0.0
		die()
		return
	# 두 번째 해: 흑점이 열렸을 때만 크게 아픔. 3대마다 흑점 하나가 닫힘
	if kind == "second_sun":
		if ai_state == "spots" and spots > 0:
			dmg *= 3.0
			spot_hits += 1
			if spot_hits % 3 == 0:
				spots -= 1
				main.spawn_effect("text", position, {"lift": 50.0, "text": "흑점!", "color": Color("ffd070"), "big": true})
		else:
			dmg *= 0.3
	if blocked:
		dmg *= 0.15
		knock = Vector2.ZERO
		main.spawn_effect("text", position, {"lift": 18.0, "text": "막음", "color": Color("c8c0b0")})
		main.spawn_effect("spark", position + guard_dir * 8.0, {"color": Color("e8e0d0")})
	# 해·달 짝이 가까이 붙어 있으면 일월 방패: 받는 피해 절반
	var pt = partner()
	if pt != null and pt.position.distance_to(position) < 85.0:
		dmg *= 0.5
	# 뇌고 동자의 번개 껍질: 피해를 먼저 막음 (원소 반응은 껍질을 3배로 깎음)
	if barrier > 0.0:
		var cut := dmg * (3.0 if reaction != "" else 1.0)
		barrier -= cut
		if barrier > 0.0:
			main.spawn_effect("spark", position, {"color": Color("f2e060")})
			flash = 0.06
			return
		dmg = -barrier / (3.0 if reaction != "" else 1.0)
		barrier = 0.0
		main.spawn_effect("text", position, {"lift": 18.0, "text": "껍질 깨짐", "color": Color("f2e060")})
	if frozen > 0.0:
		dmg *= 1.2   # 빙결 중엔 더 아픔
	# 엘리트 껍질: 깨지기 전엔 피해 30% 줄어듦. 원소 반응 3번이면 깨지고 2초 기절
	if shell > 0:
		dmg *= 0.7
		if reaction != "":
			shell -= 1
			if shell == 0:
				stun = max(stun, 2.0)
				main.spawn_effect("burst", position, {"radius": radius + 14.0, "color": Color("e8e0c0")})
				main.spawn_effect("text", position, {"lift": 24.0, "text": "껍질 깨짐!", "color": Color("ffe14d"), "big": true})
				main.shake(4.0)
				main.hitstop(0.1)
	if mark_t > 0.0:
		mark_acc += dmg
	hp -= dmg
	flash = 0.12
	if knock.length() > 0.0:
		stagger = 0.18
		squash = 1.0
	knock_vel += knock * (0.25 if is_big() else 1.0) * GameData.feel(element, "knock")
	if element == "lightning":
		flash = 0.2   # 번개: 하얗게 번쩍
	if show_text:
		var col: Color = Color.WHITE if element == "" else GameData.ELEMENTS[element]["color"]
		if crit:
			main.spawn_effect("text", position, {"text": str(int(dmg)) + "!", "color": Color("ffd23a"), "crit": true})
		else:
			main.spawn_effect("text", position, {"text": str(int(dmg)), "color": col, "big": dmg >= 15.0})
		main.spawn_effect("spark", position, {"color": col if not crit else Color("ffd23a"), "big": crit or dmg >= 15.0})
		if element != "":   # v0.14 원소 입자 (불씨·물방울·파편·꽃잎…)
			main.spawn_effect("elfx", position, {"el": element, "big": crit or dmg >= 15.0 or reaction != ""})
			if reaction != "" and last_two != "" and last_two != element:   # 반응: 두 원소 입자를 섞음
				main.spawn_effect("elfx", position, {"el": last_two, "big": true})
	else:
		main.spawn_effect("text", position, {"text": str(int(dmg)), "color": Color("ff9b3d"), "small": true})
	if reaction != "":
		main.spawn_effect("text", position, {"lift": 12.0, "text": reaction + "!", "color": Color("ffffff"), "big": true})
	# 대박 괴물: 체력이 절반이 되면 쓰러지지 않고 쪼개짐
	if kind == "boss" and not split_done and hp <= max_hp * 0.5:
		hp = max_hp * 0.5
		split_done = true
		ai_state = "split"
		ai_timer = 1.0
		anim_t = 0.0
		knock_vel = Vector2.ZERO
		main.shake(3.0)
		return
	if hp <= 0.0:
		die()


# 냉기 하나 쌓기 (3이면 빙결). 큰 적은 빙결 대신 느려짐
func add_chill(n: int = 1) -> String:
	chill += n
	chill_t = 3.0
	if chill >= 3:
		chill = 0
		freeze()
		return "빙결"
	return ""


func freeze() -> void:
	if is_big():
		slowed = 2.0
	else:
		frozen = 1.5 + 0.1 * main.player.lv("frost_slash")
	main.spawn_effect("ring", position, {"radius": radius + 6.0, "color": GameData.ELEMENTS["ice"]["color"]})


# 저승표 폭발: 붙어 있던 동안 받은 피해의 30% + 고정 피해
func detonate_mark() -> void:
	mark_t = 0.0
	var p = main.player
	var boom: float = (mark_acc * 0.3 + 10.0 + 10.0 * p.lv("mark_slash")) * p.power
	mark_acc = 0.0
	main.spawn_effect("burst", position, {"radius": radius + 10.0, "color": GameData.ELEMENTS["dark"]["color"]})
	var dm: int = p.lv("deep_mark")
	if dm > 0:
		var r := 30.0 * (1.0 + 0.15 * dm)
		main.spawn_effect("ring", position, {"radius": r, "color": GameData.ELEMENTS["dark"]["color"]})
		for e in get_tree().get_nodes_in_group("enemies"):
			if e != self and e.position.distance_to(position) < r + e.radius:
				e.call_deferred("take_hit", boom * 0.5, "", Vector2.ZERO)
	take_hit(boom, "", Vector2.ZERO)


# 원소 반응 계산. [바뀐 피해량, 반응 이름] 을 돌려줍니다.
func _apply_element(el: String, dmg: float) -> Array:
	var reaction := ""
	match el:
		"fire":
			if chill > 0 or frozen > 0.0:
				reaction = "융해"
				dmg *= 2.0
				chill = 0
				frozen = 0.0
			elif bloom > 0.0:
				reaction = "꽃불"
				bloom = 0.0
				_bloom_burst(true)
			elif wet > 0.0:
				reaction = "증발"
				dmg += 15.0
				wet = 0.0
			elif charged > 0.0:
				reaction = "과부하"
				charged = 0.0
				main.overload_explosion(position, self)
			elif not kind in SUN_KIN:   # 해 계열은 화상이 안 걸림
				burn = 3.0
		"lightning":
			if mark_t > 0.0:
				reaction = "심판"
				call_deferred("detonate_mark")
			elif rooted > 0.0:
				reaction = "뿌리 감전"
				for e in get_tree().get_nodes_in_group("enemies"):
					if e.rooted > 0.0 and e.position.distance_to(position) < 90.0:
						e.stun = max(e.stun, 1.0)
						if e != self:
							main.spawn_effect("bolt", Vector2.ZERO, {"points": [position, e.position], "color": GameData.ELEMENTS["lightning"]["color"]})
							e.call_deferred("take_hit", 10.0 * main.player.power, "", Vector2.ZERO)
			elif wet > 0.0:
				reaction = "감전"
				dmg *= 2.0
				stun = 1.0
				wet = 0.0
			elif burn > 0.0:
				reaction = "과부하"
				burn = 0.0
				main.overload_explosion(position, self)
			else:
				charged = 3.0
		"water":
			if kind in SUN_KIN and evap_cd <= 0.0:
				reaction = "증발"   # 해 계열: 물을 맞으면 언제나 증발 (1.5초마다)
				dmg += 15.0
				evap_cd = 1.5
			elif burn > 0.0:
				reaction = "증발"
				dmg += 15.0
				burn = 0.0
			else:
				wet = 3.0
		"ice":
			if wet > 0.0:
				reaction = "빙결"
				wet = 0.0
				chill = 0
				freeze()
			else:
				var r := add_chill(1)
				if r != "":
					reaction = r
		"wind":
			# 확산: 걸려 있던 상태를 근처 적 3명에게 옮김
			var st := {"burn": burn, "wet": wet, "charged": charged, "rooted": rooted, "bloom": bloom, "weak": weak}
			var any := false
			for k in st.keys():
				if st[k] > 0.0:
					any = true
			if mark_t > 0.0 or chill > 0:
				any = true
			if any:
				reaction = "확산"
				var near := []
				for e in get_tree().get_nodes_in_group("enemies"):
					if e != self and e.position.distance_to(position) < 70.0:
						near.append(e)
				near.sort_custom(func(a, b): return a.position.distance_to(position) < b.position.distance_to(position))
				for e in near.slice(0, 3):
					for k in st.keys():
						if st[k] > 0.0:
							e.set(k, maxf(e.get(k), st[k]))
					if mark_t > 0.0 and e.mark_t <= 0.0:
						e.mark_t = 3.0
					if chill > 0:
						e.add_chill(chill)
					main.spawn_effect("bolt", Vector2.ZERO, {"points": [position, e.position], "color": GameData.ELEMENTS["wind"]["color"]})
			if is_big():
				stagger = 0.3
			else:
				airborne = 0.6
		"dark":
			mark_t = 3.0
		"earth":
			rooted = 0.5 if is_big() else 1.5
		"flower":
			bloom = 4.0
	return [dmg, reaction]


# 개화 꽃이 터짐 (쓰러질 때, 또는 꽃불 반응)
func _bloom_burst(fiery: bool) -> void:
	var p = main.player
	var dmg: float = 6.0 * maxi(p.lv("petal_slash"), 1) * p.power
	var col: Color = GameData.ELEMENTS["fire"]["color"] if fiery else GameData.ELEMENTS["flower"]["color"]
	main.spawn_effect("burst", position, {"radius": 30.0, "color": col})
	for e in get_tree().get_nodes_in_group("enemies"):
		if e != self and e.position.distance_to(position) < 30.0 + e.radius:
			e.call_deferred("take_hit", dmg, "", (e.position - position).normalized() * 90.0)
			if fiery:
				e.burn = 3.0
	if p.lv("bloom_heal") > 0:
		p.heal(2.0 * p.lv("bloom_heal"))


func die() -> void:
	remove_from_group("enemies")
	main.spawn_effect("burst", position, {"radius": radius + 6, "color": Color("ffffff")})
	main.spawn_effect("spark", position, {"color": Color("ffffff"), "big": true})
	var p = main.player
	# 엽전 떨어뜨림 (보스·엘리트는 많이)
	if kind in BOSS_KINDS:
		main.drop_coins(position, 12)
	elif kind in ELITE_KINDS:
		main.drop_coins(position, 15)
	elif randf() < 0.45:
		main.drop_coins(position, randi_range(1, 2))
	# 불씨 터짐 강화: 쓰러진 자리에서 폭발
	var hk: int = p.lv("heat_kill")
	if hk > 0:
		main.spawn_effect("burst", position, {"radius": 26.0, "color": Color("ff7a2a")})
		for e in get_tree().get_nodes_in_group("enemies"):
			if e != self and e.position.distance_to(position) < 26.0 + e.radius:
				e.call_deferred("take_hit", 10.0 * hk * p.power, "", (e.position - position).normalized() * 140.0)
	# v0.11 쓰러질 때 터지는 강화들
	if bloom > 0.0:
		_bloom_burst(false)
	if p.lv("eddy_kill") > 0:   # 회오리 자국
		main.spawn_effect("spin", position, {"radius": 24.0, "color": GameData.ELEMENTS["wind"]["color"]})
		for e in get_tree().get_nodes_in_group("enemies"):
			if e != self and e.position.distance_to(position) < 24.0 + e.radius:
				e.call_deferred("take_hit", 8.0 * p.lv("eddy_kill") * p.power, "wind", Vector2.ZERO)
	if frozen > 0.0 and p.lv("shatter") > 0:   # 서리 깨기: 얼음 파편
		main.spawn_effect("burst", position, {"radius": 32.0, "color": GameData.ELEMENTS["ice"]["color"]})
		for e in get_tree().get_nodes_in_group("enemies"):
			if e != self and e.position.distance_to(position) < 32.0 + e.radius:
				e.call_deferred("take_hit", 15.0 * p.lv("shatter") * p.power, "ice", (e.position - position).normalized() * 80.0)
	if p.lv("soul_reap") > 0:   # 넋 거두기
		p.heal(2.0 * p.lv("soul_reap"))
	# v0.13 3장: 불똥이는 죽은 자리에 불씨 (물로 잡으면 안 남음), 흑점 덩이는 폭발 (물에 꺼졌으면 안 터짐)
	if kind == "s3_bul" and last_el != "water":
		var z := EnemyZone.new()
		z.setup(main, "fire", position, {"r": 14.0, "life": 3.0, "dmg": 6.0})
		main.add_entity(z)
	if kind == "s3_heuk" and not fizzled:
		_heuk_explode()
	# 쓰러지는 그림을 효과로 남김 (바람까마귀는 땅으로 떨어짐 → 발 줄 45)
	var death_act := "death"
	if kind == "s3_heuk":
		death_act = "fizzle" if fizzled else "burst"
	var dt = msheets.get("%s/%s/%s" % [kind, "NW" if face_back else "SW", death_act])
	if dt == null:
		dt = msheets.get("%s/SW/%s" % [kind, death_act])
	if dt != null:
		var cf: Array = CELLS.get(kind, [48, 44.0])
		var dfeet: float = cf[1]
		if kind == "crow":
			dfeet = 45.0
		elif kind == "s3_elite":
			dfeet = 60.0
		main.spawn_effect("mdeath", position, {"tex": dt, "flip": face_flip, "life": 0.45, "cell": cf[0], "feet": dfeet})
	main.on_enemy_killed(self)
	queue_free()


# 지금 상태에 맞는 동작 이름 (몬스터마다 그림 이름이 조금 다름)
func _action() -> String:
	if kind == "boss":
		if ai_state == "split":
			return "split"
		if flash > 0.0:
			return "hit"
		if ai_state == "windup":
			return "roll_windup" if boss_pattern == 1 else "seed_windup"
		if ai_state == "charge":
			return "roll"
		if attack_t > 0.0:
			return "seed_attack"
		return "walk" if moved else "idle"
	if kind in ["sun_gen", "moon_gen"]:
		if enrage_t > 0.0:
			return "enraged"
		if flash > 0.0:
			return "hit"
		if ai_state == "windup":
			return "windup"
		if ai_state == "attack":
			return "attack" if boss_pattern == 0 else ("fire" if kind == "sun_gen" else "throw")
		return "walk"
	if kind == "second_sun":
		if flash > 0.0 and ai_state != "spots":
			return "hit"
		if ai_state == "spots":
			return "sunspots"
		if ai_state == "blast" or attack_t > 0.0:
			return "blast"
		if ai_state == "windup":
			return "windup"
		return "idle"
	if kind == "s3_elite":
		if flash > 0.0 and ai_state == "move":
			return "hit"
		match ai_state:
			"rise": return "rise"
			"charge": return "dive"
			"windup": return "fan"
		return "fan" if attack_t > 0.0 else "fly"
	if kind == "s3_boar" and stun > 0.0:
		return "stunned"
	if kind == "s3_heuk" and ai_state == "windup":
		return "swell"
	if kind == "s3_hwaro":
		if ai_state == "windup":
			return "cast"
		if flash > 0.0:
			return "hit"
		return "broken" if brazier_hp <= 0 else "walk"
	if kind == "s2_guard" and (stun > 0.0 or frozen > 0.0):
		return "shield"   # 방패를 내린 모습 (지금 때리면 다 들어감)
	if flash > 0.0 or stagger > 0.0:
		return "hit"
	if kind in ["s2_horse", "s2_elite", "s3_boar"] and ai_state == "charge":
		return "charge"
	if kind == "s2_boy":
		return "cast" if ai_state == "windup" or attack_t > 0.0 else "run"
	if kind == "s2_guard" and ai_state == "attack":
		return "attack"
	if kind in ["s2_jol", "s3_bul"] and ai_state == "charge":
		return "attack"
	if kind == "brute" and ai_state == "charge":
		return "roll"
	if ai_state == "charge" and kind in ["elite", "crow", "boss_l"]:
		return "attack"
	if ai_state == "windup" or ai_state == "aim":
		return "windup"
	if attack_t > 0.0:
		return "attack"
	return "walk" if moved else "idle"


# 새 그림으로 몬스터 그리기 (발 = 칸 아래쪽 가운데)
func _draw_sheet(shake: Vector2, f: float, tint: Color, lift: float) -> void:
	var dir := "NW" if face_back else "SW"
	var act := _action()
	var tex = msheets.get("%s/%s/%s" % [kind, dir, act])
	if tex == null:
		tex = msheets.get("%s/SW/%s" % [kind, act])   # 넝쿨손처럼 SW 그림만 있는 몬스터
	if tex == null:
		tex = msheets.get("%s/%s/idle" % [kind, dir])
	if tex == null:
		tex = msheets.get("%s/SW/idle" % kind)
	if tex == null:
		return
	var cf: Array = CELLS.get(kind, [48, 44.0])
	var cell: int = cf[0]
	var feet: float = cf[1]
	var frames := maxi(int(tex.get_width() / cell), 1)
	var fps := 12.0 if act in ["roll"] else (6.0 if act.ends_with("windup") or act == "split" else 8.0)
	var fr := int(anim_t * fps) % frames
	if act == "split":
		fr = mini(int((1.0 - ai_timer) * frames), frames - 1)
	elif act == "attack" or act == "seed_attack":
		fr = mini(int((0.45 - attack_t) / 0.45 * frames), frames - 1) if act == "seed_attack" else mini(int((0.3 - attack_t) / 0.1), frames - 1)
	if frozen > 0.0:
		fr = 0   # 얼어서 멈춤
	if face_flip:
		draw_set_transform_matrix(main.counter * Transform2D(0.0, Vector2(1.0 + squash * 0.3, 1.0 - squash * 0.3), 0.0, Vector2(0, radius * 0.9 * squash * 0.3)) * Transform2D(0, Vector2(-1, 1), 0, Vector2.ZERO))
	if kind in ["sun_gen", "moon_gen"] and act in ["attack", "fire", "throw"]:
		fr = mini(int((0.45 - attack_t) / 0.45 * frames), frames - 1)
	elif act == "cast":
		fr = int(anim_t * 6.0) % frames
	elif act in ["sunspots", "swell", "rise", "blast", "windup"] and kind in ["second_sun", "s3_heuk", "s3_elite"]:
		fr = mini(int(anim_t * 6.0), frames - 1)   # 마지막 칸에서 멈춤
	var c := Color(tint.r * (1.0 + f), tint.g * (1.0 + f), tint.b * (1.0 + f), tint.a)
	var ox: float = X_OFFSET.get(kind, 0.0)
	var org := Vector2(-cell / 2.0 + ox, -feet - drop_h - lift) + shake
	draw_texture_rect_region(tex, Rect2(org, Vector2(cell, cell)), Rect2(fr * cell, 0, cell, cell), c)
	# 두 번째 해 흑점 3개: 그림에는 2개만 그려져 있어서 세 번째(이마 쪽)는 코드로 그림
	#   열린 흑점 수(spots)만큼 보여 주고, 닫힌 것은 해 껍질 색으로 덮음 (세 번째 → 아래 → 위 순서로 닫힘)
	if kind == "second_sun" and act == "sunspots" and fr == frames - 1:
		var blink := 0.6 + 0.4 * sin(anim_t * 10.0)
		if spots >= 3:
			draw_circle(org + Vector2(46, 40), 6.5, Color("6e1f1a"))
			draw_circle(org + Vector2(46, 40), 5.5, Color("0d0a10"))
			draw_arc(org + Vector2(46, 40), 8.0, 0, TAU, 16, Color(1.0, 0.8, 0.4, 0.5 * blink), 1.0)
		if spots < 2:
			draw_circle(org + Vector2(82, 83), 6.0, Color("a8321c"))
		if spots < 1:
			draw_circle(org + Vector2(82, 48), 7.0, Color("a8321c"))
		for sp in [[1, Vector2(82, 48), 6.0], [2, Vector2(82, 83), 5.0]]:
			if spots >= sp[0] + 0:
				draw_arc(org + sp[1], sp[2] + 2.0, 0, TAU, 16, Color(1.0, 0.8, 0.4, 0.5 * blink), 1.0)


func _draw() -> void:
	# 그림자 (바닥)
	draw_circle(Vector2.ZERO, radius * 0.9, Color(0, 0, 0, 0.35))
	var sq := squash * 0.3
	var up: Transform2D = main.counter
	# 돌진 예고: 바닥에 빨간 돌진 경로를 그림 (점점 진해짐)
	if ai_state == "windup" and (kind in ["brute", "elite", "crow"] or (kind == "boss" and boss_pattern == 1)):
		var a := clampf(1.0 - ai_timer / 0.7, 0.2, 1.0)
		var length := 130.0 if kind == "boss" else (90.0 if kind == "crow" else 120.0)
		var side := charge_dir.orthogonal() * radius * 0.8
		draw_colored_polygon(PackedVector2Array([side, charge_dir * length + side, charge_dir * length - side, -side]), Color(1, 0.2, 0.2, 0.25 * a))
	if kind == "vinehand" and ai_state == "windup":
		draw_arc(Vector2.ZERO, 46.0, 0, TAU, 32, Color(1, 0.3, 0.2, 0.5), 1.5)
	if ai_state == "windup" and kind in ["s2_horse", "s2_elite", "s3_boar"]:
		var a2 := clampf(1.0 - ai_timer / 0.6, 0.2, 1.0)
		var side2 := charge_dir.orthogonal() * radius * 0.8
		draw_colored_polygon(PackedVector2Array([side2, charge_dir * 120.0 + side2, charge_dir * 120.0 - side2, -side2]), Color(1, 0.2, 0.2, 0.25 * a2))
	if kind == "s2_drum" and ai_state == "windup":
		draw_arc(Vector2.ZERO, 82.0 * (1.0 - ai_timer / 0.8 * 0.6), 0, TAU, 40, Color(1, 0.3, 0.2, 0.45), 1.5)
	if kind == "s2_guard" and ai_state == "windup":
		var sd := guard_dir.orthogonal() * 10.0
		draw_colored_polygon(PackedVector2Array([sd, guard_dir * 66.0 + sd, guard_dir * 66.0 - sd, -sd]), Color(1, 0.2, 0.2, 0.28))
	if kind == "s2_guard" and stun <= 0.0 and frozen <= 0.0:
		draw_arc(Vector2.ZERO, radius + 5.0, guard_dir.angle() - 1.0, guard_dir.angle() + 1.0, 10, Color(0.85, 0.8, 0.7, 0.45), 2.0)   # 방패가 막는 쪽
	if kind in ["sun_gen", "moon_gen"] and ai_state == "windup":
		var a3 := clampf(1.0 - ai_timer / 0.75, 0.25, 1.0)
		if kind == "sun_gen" and boss_pattern == 0:
			draw_circle(charge_dir * 28.0, 40.0, Color(1, 0.2, 0.2, 0.22 * a3))
		elif kind == "sun_gen":
			var s3 := charge_dir.orthogonal() * 15.0
			draw_colored_polygon(PackedVector2Array([s3 + charge_dir * 16.0, charge_dir * 160.0 + s3, charge_dir * 160.0 - s3, -s3 + charge_dir * 16.0]), Color(1, 0.35, 0.1, 0.22 * a3))
		elif boss_pattern == 0:
			var s4 := charge_dir.orthogonal() * 12.0
			draw_colored_polygon(PackedVector2Array([s4, charge_dir * 86.0 + s4, charge_dir * 86.0 - s4, -s4]), Color(1, 0.2, 0.2, 0.25 * a3))
		else:
			draw_line(Vector2.ZERO, charge_dir * 200.0, Color(1, 0.3, 0.3, 0.45 * a3), 1.5)
	if kind == "s3_mirror" and ai_state == "windup":
		draw_line(charge_dir * 6.0, charge_dir * 230.0, Color(1, 0.3, 0.2, 0.25 + 0.4 * (1.0 - ai_timer / 0.8)), 1.5)
	if kind == "s3_heuk" and ai_state == "windup":
		draw_arc(Vector2.ZERO, 44.0, 0, TAU, 32, Color(1, 0.3, 0.2, 0.3 + 0.4 * (1.0 - ai_timer)), 1.5)
	if kind == "s3_elite" and ai_state in ["rise", "charge"]:
		draw_circle(dive_to - position, 34.0, Color(1, 0.2, 0.2, 0.22))
	if kind == "s3_elite" and ai_state == "windup":
		for i in 5:
			draw_line(Vector2.ZERO, charge_dir.rotated((i - 2) * 0.25) * 70.0, Color(1, 0.3, 0.2, 0.3), 1.0)
	if buff_t > 0.0:
		draw_arc(Vector2.ZERO, radius + 3.0, 0, TAU, 16, Color(1.0, 0.55, 0.2, 0.55), 1.0)
	# 해·달 짝이 가까이 있으면 금빛 줄 (일월 방패: 서로 피해 절반)
	var pt = partner()
	if pt != null and kind == "sun_gen" and pt.position.distance_to(position) < 85.0:
		draw_line(Vector2.ZERO, pt.position - position, Color(1.0, 0.85, 0.4, 0.5 + 0.2 * sin(anim_t * 8.0)), 2.0)
	if barrier > 0.0:
		draw_arc(Vector2.ZERO, radius + 4.0, 0, TAU, 24, Color(0.95, 0.88, 0.38, 0.7 + 0.3 * sin(anim_t * 10.0)), 1.5)
	var squash_t := Transform2D(0.0, Vector2(1.0 + sq, 1.0 - sq), 0.0, Vector2(0, radius * 0.9 * sq))
	draw_set_transform_matrix(up * squash_t)
	var shake := Vector2.ZERO
	if ai_state == "windup" or ai_state == "aim" or ai_state == "split":
		shake = Vector2(randf_range(-1, 1), 0)   # 공격 직전 부들부들
	var tint := Color(1, 1, 1)
	if wet > 0.0:
		tint = Color(0.6, 0.8, 1.3)
	if frozen > 0.0:
		tint = Color(0.7, 0.9, 1.4)
	elif mark_t > 0.0 and int(mark_t * 6) % 2 == 0:
		tint = Color(1.1, 0.85, 1.3)
	if confused > 0.0:
		tint = Color(1.3, 0.8, 1.0)
	var f := flash * 8.0
	if (ai_state == "windup" or ai_state == "aim") and int(ai_timer * 15) % 2 == 0:
		f = 0.6
	var lift := fly_h + (sin(anim_t * 6.0) * 2.0 if kind in ["crow", "s3_elite", "second_sun"] else 0.0)
	if airborne > 0.0:
		lift += 14.0 * sin(clampf(airborne / 0.6, 0.0, 1.0) * PI)
	_draw_sheet(shake, f, tint, lift)
	draw_set_transform_matrix(up)
	var cf: Array = CELLS.get(kind, [48, 44.0])
	var top: float = -float(cf[1]) * 0.85 - 4.0 - lift   # 머리 위 높이
	# 원소 상태 아이콘 (머리 위 작은 점)
	var icons := []
	if burn > 0.0: icons.append(GameData.ELEMENTS["fire"]["color"])
	if charged > 0.0: icons.append(GameData.ELEMENTS["lightning"]["color"])
	if wet > 0.0: icons.append(GameData.ELEMENTS["water"]["color"])
	if chill > 0 or frozen > 0.0 or slowed > 0.0: icons.append(GameData.ELEMENTS["ice"]["color"])
	if mark_t > 0.0: icons.append(GameData.ELEMENTS["dark"]["color"])
	if rooted > 0.0: icons.append(GameData.ELEMENTS["earth"]["color"])
	if bloom > 0.0 or weak > 0.0: icons.append(GameData.ELEMENTS["flower"]["color"])
	if airborne > 0.0: icons.append(GameData.ELEMENTS["wind"]["color"])
	for i in icons.size():
		draw_rect(Rect2(Vector2(-icons.size() * 2 + i * 4, top - 4), Vector2(3, 3)), icons[i])
	# v0.14 원소별 상태 표시 (움직이는 작은 그림)
	var blink := int(anim_t * 10.0) % 2 == 0
	if burn > 0.0 and blink:   # 화상: 머리 위 작은 불꽃
		draw_colored_polygon(PackedVector2Array([Vector2(-2, top - 8), Vector2(0, top - 13 - randf() * 2), Vector2(2, top - 8)]), Color("ff6a2a"))
	if charged > 0.0 and randf() < 0.35:   # 대전: 몸에 잔 스파크
		var sp := Vector2(randf_range(-radius, radius), randf_range(top * 0.6, -4))
		draw_polyline(PackedVector2Array([sp, sp + Vector2(2, -3), sp + Vector2(-1, -5), sp + Vector2(2, -8)]), Color("ffe14d"), 1.0)
	if wet > 0.0:   # 젖음: 물방울이 떨어짐
		var dy := fmod(anim_t * 30.0, 14.0)
		draw_rect(Rect2(radius * 0.5, top * 0.5 + dy, 1, 2), Color(Color("a8d0e8"), 1.0 - dy / 14.0))
	if rooted > 0.0:   # 뿌리: 발밑 덩굴
		for k in 4:
			var bx := -radius + k * radius * 0.66
			draw_line(Vector2(bx, 2), Vector2(bx + 2, -6 - (k % 2) * 3), Color("6f8a3a"), 1.0)
	if bloom > 0.0:   # 꽃: 몸 주위 꽃잎이 맴돎
		for k in 3:
			var pa := anim_t * 2.0 + k * TAU / 3.0
			draw_circle(Vector2(cos(pa) * (radius + 3), top * 0.5 + sin(pa) * 3), 1.5, Color("f0c0d0"))
	if airborne > 0.0:   # 바람: 소용돌이 선
		draw_arc(Vector2(0, -2), radius + 2, anim_t * 8.0, anim_t * 8.0 + 2.5, 8, Color("b8e0cc"), 1.0)
	if stun > 0.0:
		draw_string(GameData.small_font, Vector2(-5, top - 6), "★", HORIZONTAL_ALIGNMENT_LEFT, -1, 10, Color("ffe14d"))
	# 엘리트: 이름 + 껍질 칸 + 체력바
	if kind in ELITE_KINDS:
		var nm: String = "%s %s" % [ELITE_TRAITS[trait_id], ELITE_NAMES[kind]]
		var w := GameData.small_font.get_string_size(nm, HORIZONTAL_ALIGNMENT_LEFT, -1, 9).x
		draw_string(GameData.small_font, Vector2(-w / 2, top - 14), nm, HORIZONTAL_ALIGNMENT_LEFT, -1, 9, Color("ffb070"))
		draw_rect(Rect2(-20, top - 10, 40, 3), Color("301018"))
		draw_rect(Rect2(-20, top - 10, 40 * hp / max_hp, 3), Color("e04050"))
		for i in 3:
			draw_rect(Rect2(-9 + i * 7, top - 6, 5, 2), Color("e8e0c0") if i < shell else Color("40384a"))
		return
	# 작은 체력바 (보스는 화면 아래 큰 바)
	if not kind in BOSS_KINDS and hp < max_hp:
		draw_rect(Rect2(-radius, 4, radius * 2, 2), Color("301018"))
		draw_rect(Rect2(-radius, 4, radius * 2 * hp / max_hp, 2), Color("e04050"))
