# player.gd
# ---------------------------------------------------------------
# 주인공 대별왕입니다.
#   - 이동: WASD / 방향키           - 대시: Space / Shift (대시 중 무적)
#   - 평타: J 또는 마우스 왼쪽 (3타 콤보) → 원소 강화 대부분이 평타를 바꿈
#   - Q: 평타 스킬 (무기 기술. 검 = 회전 베기)
#   - E: 발사 스킬 (기본 = 월광 표창. 원소 강화로 화염구·번개 창·물살 화살로 바뀜)
#   - R: 궁극기 (두 원소를 각각 3번 이상 모은 뒤 보상에서 골라야 열림)
# 물리엔진 대신 "거리 계산"으로 충돌을 판단합니다. (초보자가 이해하기 쉬움)
# ---------------------------------------------------------------
class_name Player
extends Node2D

const RADIUS := 7.0          # 몸 크기(충돌 반지름)
const DASH_SPEED := 260.0
const DASH_TIME := 0.18
const DASH_COOLDOWN := 0.55
const Q_COOLDOWN := 3.0
const BASE_CRIT := 0.05      # 기본 치명타 확률 5%

var main                      # main.gd (게임 관리자)를 가리킴
var max_hp := 100.0
var hp := 100.0
var speed := 85.0
var power := 1.0              # 공격력 배율
var facing := Vector2.RIGHT   # 마지막으로 움직인 방향
var aim := Vector2.RIGHT      # 공격/스킬을 쏘는 방향

var dash_time := 0.0
var dash_cd := 0.0
var dash_extra := 0.0         # 낭떠러지 위에서 더 날아간 시간
var last_ground := Vector2.ZERO  # 마지막으로 밟은 땅 위치
var dash_charges := 2          # 남은 대시 횟수
var max_dash := 2              # 대시 최대 횟수 (마고할미 보상으로 +1 가능)
var dash_recharge := 0.0       # 다음 대시가 충전되기까지 남은 시간
var dash_dir := Vector2.ZERO
var invuln := 0.0             # 무적 남은 시간
var attack_cd := 0.0
var attack_buffer := 0.0       # 선입력: 공격 버튼을 누른 걸 잠깐 기억
var swing_left := 0.0          # 칼이 닿을 때까지 남은 시간 (0보다 크면 휘두르는 중)
var swing_total := 0.0
var swing_step := 0
var swing_aim := Vector2.RIGHT
var attack_step := 0          # 콤보 몇 번째 타격인지 (0,1,2)
var hold_t := 0.0             # v0.14 천근 활: 공격 버튼을 누르고 있는 시간 (0.35초 넘으면 모으기)
var charging := false
var combo_window := 0.0       # 이 시간 안에 다시 누르면 다음 타격으로 이어짐
var hurt_flash := 0.0
var walk_time := 0.0
var dead := false
var dash_attack_window := 0.0   # 대시 직후 이 시간 안에 공격하면 "대시 공격"
var hazard_tick := 0.0          # 불씨 바닥 피해 간격
var heat := 0.0                 # v0.13 3장 햇볕 열기 (0~100, 가득 차면 피해, 구름 그늘에서 식음)
var ice_vel := Vector2.ZERO   # v0.15 4장 얼음 위 미끄러지는 속도
var zone_slow := 0.0            # v0.12 얼음 바닥 위에 있는 동안 (적 장판이 매 프레임 채움)
# v0.11 새 원소 강화용
var recent_dash := 0.0          # 바람 가르기: 대시 직후 평타 강화 시간
var unseen := 0.0               # 그림자 걸음: 적이 못 보는 시간
var shadow_ready := false       # 그림자 걸음: 다음 평타 강화
var hurt_recent := 0.0          # 땅 찍기: 막거나 맞은 직후
var dodge_t := 0.0              # 모래 폭풍: 공격을 50% 피함
var trail_t := 0.0              # 꽃길 걸음 간격

# 원소 강화(축복)와 스킬
var boons := {}               # 가진 강화와 레벨 예: {"fire_slash": 2}
var ult := ""                 # 고른 궁극기 키 예: "fire+lightning" ("" = 아직 없음)
var ult_level := 0
var q_cd := 0.0
var e_cd := 0.0
# v0.16 E = 쏘고 주워 오기: 들고 있는 달 조각 수 (0 이면 주워야 다시 쏨)
const E_MAX := 2
var e_ammo := 2
var no_ammo_msg := 0.0
var ult_cd := 0.0
var lives := 0                # 남은 목숨 (보스를 깨고 고르는 보상에서만 얻음)
var shield := 0               # 물 장막 남은 횟수 (방마다 다시 채움)
var dash_cooldown := DASH_COOLDOWN
var weapon: Dictionary = GameData.WEAPONS["sword"]

# ===== 스프라이트 애니메이션 =====
# 한 동작 = 가로로 48x48 칸이 이어진 그림 한 장 (스프라이트 시트)
# 그림은 "왼쪽 아래(SW)"를 보고 있음 → 오른쪽을 볼 때는 좌우 반전해서 그림
const FRAME := 48
const FEET := Vector2(24, 44)   # 칸 안에서 발이 닿는 점 (이 점이 캐릭터 위치)
const ANIMS := {
	"idle":    {"file": "01_idle_SW_192x48.png",  "fps": 6.0,  "loop": true},
	"run":     {"file": "02_run_SW.png",   "fps": 12.0, "loop": true},
	# 공격은 칸마다 보여 주는 시간(durs)이 다름: 준비 칸은 길게, 휘두르는 칸은 짧게, 마지막 칸은 잠깐 멈춤
	# hit = 칼이 닿는 칸 번호 → 이 칸이 보일 때 피해가 들어감
	"attack1": {"file": "03_attack1_SW.png", "fps": 12.0, "loop": false, "durs": [0.07, 0.07, 0.11, 0.10], "hit": 2},
	"attack2": {"file": "04_attack2_SW.png", "fps": 12.0, "loop": false, "durs": [0.06, 0.09, 0.05, 0.13], "hit": 3},
	"attack3": {"file": "05_attack3_SW.png", "fps": 12.0, "loop": false, "durs": [0.07, 0.11, 0.11, 0.05, 0.18], "hit": 3},
	"dash":    {"file": "06_dash_SW.png",  "fps": 18.0, "loop": false},
	"hit":     {"file": "07_hit_SW.png",    "fps": 10.0, "loop": false},
	"down":    {"file": "08_down_getup_SW.png", "fps": 8.0, "loop": false},
}
static var sheets := {}         # 이름 -> {"tex": 그림, "sil": 단색 실루엣, "frames": 칸 수, "ox": [칸별 좌우 보정]}
                                # 뒤쪽(NW) 그림은 "이름@NW" 로 들어 있음
var anim := "idle"
var anim_time := 0.0
var anim_lock := 0.0           # 공격·피격처럼 끝까지 보여 줘야 하는 동작의 남은 시간
var anim_flip := false
var climbing := false          # 박씨 덩굴을 타고 오르는 중 (조작 안 됨)
var climb_h := 0.0             # 덩굴을 타고 오른 높이 (그림만 위로)
var anim_back := false         # true 면 화면 위쪽을 보는 중 → 등 쪽(NW) 그림을 씀
var last_after_pos := Vector2.ZERO
var fx_tick := 0               # 잔상을 2프레임마다 남기기 위한 카운터
var last_run_frame := -1       # 달리기 발 닿는 칸이 바뀔 때 흙먼지를 한 번만 내려고 기억


func _ready() -> void:
	_load_sheets()


# 그림 파일을 한 번만 읽어 둠. 달리기 칸마다 몸이 2~3픽셀씩 좌우로 흔들리는 것을
# 몸통(가운데 줄들)의 중심을 계산해서 자동으로 맞춰 줌.
static func _load_sheets() -> void:
	if not sheets.is_empty():
		return
	# 앞쪽(SW)과 뒤쪽(NW) 그림을 둘 다 읽음. NW 파일 이름은 SW 이름에서 _SW 를 _NW 로 바꾼 것
	for dir in ["SW", "NW"]:
		var ref_x := 21.0   # 몸통 가운데 기준 (SW 대기 그림 = 21, NW 는 NW 대기 그림에서 계산)
		for name in ANIMS.keys():
			var file: String = ANIMS[name]["file"]
			if dir == "NW":
				file = file.replace("_SW_192x48", "_NW").replace("_SW", "_NW")
			var tex: Texture2D = load("res://art/sprites/daebyeol_%s/%s" % [dir, file])
			var frames := int(tex.get_width() / FRAME)
			var ox := []
			var img := tex.get_image()
			for f in frames:
				var off := 0.0
				if name in ["idle", "run", "hit", "dash"]:
					var sum := 0.0
					var cnt := 0
					for y in range(18, 34):         # 몸통이 있는 높이
						for x in FRAME:
							if img.get_pixel(f * FRAME + x, y).a > 0.5:
								sum += x
								cnt += 1
					if cnt > 0:
						if dir == "NW" and name == "idle" and f == 0:
							ref_x = sum / cnt
						off = round(ref_x - sum / cnt)
				ox.append(off)
			# 실루엣: 그림 모양 그대로 하얗게 칠한 그림 (잔상을 달 보라 한 색으로 그릴 때 씀)
			var sil_img := img.duplicate()
			sil_img.convert(Image.FORMAT_RGBA8)
			for y in sil_img.get_height():
				for x in sil_img.get_width():
					var a: float = sil_img.get_pixel(x, y).a
					if a > 0.0:
						sil_img.set_pixel(x, y, Color(1, 1, 1, a))
			var key: String = name if dir == "SW" else name + "@NW"
			sheets[key] = {"tex": tex, "sil": ImageTexture.create_from_image(sil_img), "frames": frames, "ox": ox}


# 바닥 방향 → 어느 그림(앞/뒤)을 쓰고, 좌우를 뒤집을지 정함
# SW 그림 = 왼쪽 아래, NW 그림 = 왼쪽 위. 오른쪽(SE·NE)을 볼 때는 좌우 반전
func _face(dir: Vector2) -> void:
	var sc: Vector2 = main.floor_dir_to_screen(dir)
	anim_flip = sc.x > 0
	anim_back = sc.y < -0.15


# 지금 그릴 그림 묶음의 이름 ("attack1" 또는 "attack1@NW")
func sheet_key() -> String:
	return anim + "@NW" if anim_back else anim


func play_anim(name: String, lock := false) -> void:
	anim = name
	anim_time = 0.0
	anim_lock = anim_length(name) if lock else 0.0


# 동작 하나가 끝까지 재생되는 데 걸리는 시간
static func anim_length(name: String) -> float:
	if ANIMS[name].has("durs"):
		var total := 0.0
		for d in ANIMS[name]["durs"]:
			total += d
		return total
	return sheets[name]["frames"] / ANIMS[name]["fps"]


# 동작이 시작되고 t초 뒤에 보여 줄 칸 번호
static func anim_frame(name: String, t: float) -> int:
	if ANIMS[name].has("durs"):
		var durs: Array = ANIMS[name]["durs"]
		for i in durs.size():
			if t < durs[i]:
				return i
			t -= durs[i]
		return durs.size() - 1
	return int(t * ANIMS[name]["fps"])


# 칼이 닿는 칸이 나오기까지 걸리는 시간
static func hit_time(name: String) -> float:
	var durs: Array = ANIMS[name]["durs"]
	var total := 0.0
	for i in ANIMS[name]["hit"]:
		total += durs[i]
	return total


func reset_stats() -> void:
	# 영구 성장(박씨 나무, 장식, 무기)을 반영해서 시작 능력치를 만듦
	max_hp = 100.0 + 10.0 * GameData.tree_level("hp")
	power = 1.0 + 0.05 * GameData.tree_level("power")
	speed = 85.0   # v0.7: 화면이 1.5배 커져서 이동이 빨라 보였음 → 낮춤
	dash_cooldown = DASH_COOLDOWN * (1.0 - 0.08 * GameData.tree_level("dash"))
	lives = 0
	max_dash = 2
	dash_charges = 2
	if "crescent" in GameData.owned_decor:
		max_hp += 15.0
	if "ribbon" in GameData.owned_decor:
		speed *= 1.08
	if "robe" in GameData.owned_decor:
		power += 0.08
	weapon = GameData.WEAPONS[GameData.weapon]
	hp = max_hp
	boons.clear()
	ult = ""
	ult_level = 0
	q_cd = 0.0
	e_cd = 0.0
	e_ammo = E_MAX
	ult_cd = 0.0
	shield = 0
	invuln = 0.0
	dead = false
	recent_dash = 0.0
	unseen = 0.0
	shadow_ready = false
	dodge_t = 0.0
	play_anim("idle")


func lv(id: String) -> int:
	return boons.get(id, 0)


# 원소를 몇 번 골랐나 (그 원소 강화 레벨의 합) → 궁극기 조건에 씀
func element_count(el: String) -> int:
	var n := 0
	for id in boons.keys():
		if GameData.BOONS[id]["el"] == el:
			n += boons[id]
	return n


# 평타에 묻는 원소 (나중에 고른 것이 우선)
# 궁극기를 열 수 있는 원소 짝 (서로 다른 원소의 스킬이 각각 Lv5). 없으면 ""
func ult_ready_key() -> String:
	var maxed := []
	for id in boons.keys():
		if boons[id] >= GameData.ULT_NEED:
			var el: String = GameData.BOONS[id]["el"]
			if not el in maxed:
				maxed.append(el)
	if maxed.size() >= 2:
		return GameData.combo_key(maxed[0], maxed[1])
	return ""


# v0.11: 평타에 원소를 묻히는 축복들. 여러 개면 나중에 고른 것이 우선
const ATTACK_EL := {"fire_slash": "fire", "wave_slash": "water", "frost_slash": "ice", "mark_slash": "dark", "petal_slash": "flower"}
const E_KINDS := ["fire_ball", "bolt_spear", "water_arrow", "wind_blade", "frost_spear", "soul_chain", "thorn_vine", "seed_shot"]


# 가진 강화를 "나중에 고른 순서"로 (딕셔너리는 넣은 순서를 기억함)
func _recent_ids() -> Array:
	var keys := boons.keys()
	keys.reverse()
	return keys


func attack_element() -> String:
	for id in _recent_ids():
		if ATTACK_EL.has(id):
			return ATTACK_EL[id]
	return ""


# Q 회전 베기의 원소: Q를 바꾸는 축복 중 가장 나중 것, 없으면 평타 원소
func q_element() -> String:
	for id in _recent_ids():
		if GameData.BOONS[id]["slot"] == "q":
			return GameData.BOONS[id]["el"]
	return attack_element()


# E 발사 스킬이 지금 무엇인지 (가장 나중에 고른 E 강화)
func e_kind() -> String:
	for id in _recent_ids():
		if id in E_KINDS:
			return id
	return "moon_blade"


# 보조 능력치 합계 (crit / range / dash_dist)
func bonus(key: String) -> float:
	return GameData.bonus_sum(boons, key)


func crit_chance() -> float:
	return BASE_CRIT + bonus("crit") / 100.0


# 피해 하나를 계산 (치명타 판정 포함). [피해, 치명타인가]
func roll(dmg: float) -> Array:
	var crit := randf() < crit_chance()
	return [dmg * (1.8 if crit else 1.0), crit]


func _process(delta: float) -> void:
	anim_time += delta
	anim_lock = max(anim_lock - delta, 0.0)
	if climbing:
		queue_redraw()
		return
	if dead:
		queue_redraw()
		return
	# --- 타이머 줄이기 ---
	dash_cd = max(dash_cd - delta, 0.0)
	invuln = max(invuln - delta, 0.0)
	attack_cd = max(attack_cd - delta, 0.0)
	combo_window = max(combo_window - delta, 0.0)
	hurt_flash = max(hurt_flash - delta, 0.0)
	dash_attack_window = max(dash_attack_window - delta, 0.0)
	q_cd = max(q_cd - delta, 0.0)
	e_cd = max(e_cd - delta, 0.0)
	no_ammo_msg = max(no_ammo_msg - delta, 0.0)
	ult_cd = max(ult_cd - delta, 0.0)
	recent_dash = max(recent_dash - delta, 0.0)
	unseen = max(unseen - delta, 0.0)
	hurt_recent = max(hurt_recent - delta, 0.0)
	dodge_t = max(dodge_t - delta, 0.0)

	# --- 이동 입력 ---
	var move_screen := Input.get_vector("move_left", "move_right", "move_up", "move_down")
	# 화면 기준 방향을 바닥 좌표 방향으로 바꿈 (위 키 = 화면 위쪽으로 걸어감)
	var move := Vector2.ZERO
	if move_screen.length() > 0.1:
		move = main.screen_dir_to_floor(move_screen).normalized() * min(move_screen.length(), 1.0)
	if move.length() > 0.1:
		facing = move.normalized()
		walk_time += delta
	# 조준: 마우스를 쓰면 마우스 쪽, 아니면 보고 있는 방향
	if GameData.mouse_aim:
		var to_mouse: Vector2 = main.world.get_local_mouse_position() - position
		if to_mouse.length() > 2.0:
			aim = to_mouse.normalized()
	else:
		aim = facing

	var old := position
	if dash_time > 0.0:
		dash_time -= delta
		# 대시: 벽·조형물은 못 뚫지만 낭떠러지 위는 날아서 건너감
		position = main.room_map.sweep(position, main.clamp_to_arena(position + dash_dir * DASH_SPEED * (1.0 + bonus("dash_dist") / 100.0) * delta, RADIUS + 2), RADIUS, true)
		_dash_trail(old)
		# 대시가 끝나는데 아직 낭떠러지 위라면 땅에 닿을 때까지 조금 더 날아감
		if dash_time <= 0.0 and main.room_map.is_gap(position):
			if position.distance_to(old) > 0.5 and dash_extra < 0.2:
				dash_time = delta
				dash_extra += delta
			else:
				position = last_ground   # 더 못 가면 마지막으로 밟은 땅으로
		if dash_time <= 0.0:
			dash_extra = 0.0
			dash_attack_window = 0.15
			_dash_end()
	else:
		var slow := 0.25 if anim.begins_with("attack") and anim_lock > 0.0 else 1.0   # 휘두르는 동안은 거의 멈춤
		if zone_slow > 0.0:
			slow *= 0.6   # v0.12 달문장 얼음 바닥 위: 느려짐
		if charging:
			slow *= 0.5   # 활 모으는 동안 느리게
		var want: Vector2 = move * speed * (1.0 + 0.06 * lv("back_wind")) * slow
		if main.room_map.is_ice(position):
			# 4장 얼음 위: 바로 서지 못하고 미끄러짐 (속도가 천천히 따라감)
			ice_vel = ice_vel.lerp(want, minf(4.0 * delta, 1.0))
			position += ice_vel * delta
		else:
			ice_vel = want
			position += want * delta

	# 벽·소품·낭떠러지에 막힘 + 방 밖으로 못 나감 (대시 중에는 위에서 따로 처리)
	if dash_time <= 0.0:
		position = main.clamp_to_arena(position, RADIUS + 2)
		position = main.room_map.resolve(old, position, RADIUS)
		if not main.room_map.is_gap(position):
			last_ground = position

	# 불씨 바닥: 밟고 있으면 0.5초마다 피해 (대시 중엔 안 받음)
	hazard_tick = max(hazard_tick - delta, 0.0)
	zone_slow = max(zone_slow - delta, 0.0)
	# v0.13 3장 햇볕 열기: 해 아래에서는 조금씩 차오르고 구름 그늘에서 빨리 식음. 가득 차면 피해
	if main.room_map.theme == "s3" and main.state == "fight" and not dead:
		if main.room_map.in_shade(position):
			heat = maxf(heat - 35.0 * delta, 0.0)
		else:
			heat = minf(heat + 4.0 * delta, 100.0)
		if heat >= 100.0:
			heat = 55.0
			take_damage(10.0, true)
			main.spawn_effect("text", position, {"text": "열기!", "color": Color("ff8a3a"), "big": true})
	else:
		heat = maxf(heat - 20.0 * delta, 0.0)
	if dash_time <= 0.0 and main.room_map.is_hazard(position) and hazard_tick <= 0.0:
		hazard_tick = 0.5
		if main.room_map.theme == "s2":
			hazard_tick = 0.6
			take_damage(12.0, true)   # 2장 번개 칸: 한 번 세게
			main.spawn_effect("text", position, {"text": "낙뢰!", "color": Color("f2e060")})
		elif main.room_map.theme == "s3":
			hazard_tick = 0.6
			take_damage(10.0, true)   # 3장 햇빛 기둥: 피해 + 열기
			heat = minf(heat + 25.0, 100.0)
			main.spawn_effect("text", position, {"text": "햇빛!", "color": Color("f2c46a")})
		elif main.room_map.theme == "s4":
			hazard_tick = 0.6
			take_damage(10.0, true)   # 4장 얼음 가시
			main.spawn_effect("text", position, {"text": "얼음 가시!", "color": Color("bfe4ff")})
		else:
			take_damage(7.0, true)

	# --- 행동 입력 ---
	# 대시는 2번까지 연속으로 쓸 수 있고, 한 번씩 다시 충전됨
	dash_charges = mini(dash_charges, dash_max())
	if dash_charges < dash_max():
		dash_recharge -= delta
		if dash_recharge <= 0.0:
			dash_charges += 1
			dash_recharge = dash_cooldown * (1.0 - 0.1 * lv("tail_step")) * 1.6
	if Input.is_action_just_pressed("dash") and dash_cd <= 0.0 and dash_charges > 0:
		dash_charges -= 1
		if dash_charges == dash_max() - 1:
			dash_recharge = dash_cooldown * (1.0 - 0.1 * lv("tail_step")) * 1.6
		dash_dir = move.normalized() if move.length() > 0.1 else facing
		dash_time = DASH_TIME
		dash_cd = 0.18   # 연속 대시 사이 최소 간격
		play_anim("dash", true)
		_face(dash_dir)
		invuln = max(invuln, DASH_TIME + 0.25)   # 대시 끝나고 조금 더 무적 → 적을 지나쳐도 안 맞음
		attack_cd = 0.0   # 대시로 공격 후딜레이를 끊을 수 있음 (캔슬)
		Sfx.play("dash")
		# v0.14: 대시 출발 자리에 원소 입자 (바람 = 선, 번개 = 스파크, 땅 = 먼지)
		var del: String = attack_element()
		if del != "":
			main.spawn_effect("elfx", position, {"el": del, "n": 4})
	# 공격 입력은 0.25초 동안 기억해 둠 (선입력) → 휘두르는 중에 눌러도 다음 타가 자연스럽게 이어짐
	attack_buffer = max(attack_buffer - delta, 0.0)
	# 마을에서는 공격 버튼 = 가까운 사람에게 말 걸기
	if main.state == "hub" and Input.is_action_just_pressed("attack") and main.hub_interact():
		Input.action_release("attack")
	elif Input.is_action_just_pressed("attack"):
		attack_buffer = 0.25
	if Input.is_action_just_pressed("attack") and (dash_time > 0.0 or dash_attack_window > 0.0):
		attack_buffer = 0.0
		_dash_attack()
	elif weapon["perk"] == "charge_shot" and main.state != "hub":
		_bow_input(delta)
	elif (attack_buffer > 0.0 or Input.is_action_pressed("attack")) and attack_cd <= 0.0 and swing_left <= 0.0:
		attack_buffer = 0.0
		_basic_attack()
	# 휘두르는 중: 칼이 닿는 순간에 피해를 넣고, 그 전까지는 앞으로 내딛음
	if swing_left > 0.0:
		swing_left -= delta
		var step_px: float = (0.0 if combo_of(swing_step)["shape"] == "arrow" else (16.0 if combo_of(swing_step).get("big", false) else 10.0)) * delta / swing_total
		position = main.room_map.sweep(position, main.clamp_to_arena(position + swing_aim * step_px, RADIUS + 2), RADIUS)
		if swing_left <= 0.0:
			_basic_hit(swing_step, swing_aim)
	if Input.is_action_just_pressed("skill_1"):
		cast_q()
	if Input.is_action_just_pressed("skill_2"):
		cast_e()
	if Input.is_action_just_pressed("combo"):
		cast_ult()

	# --- 어떤 동작 그림을 보여 줄지 ---
	if anim_lock <= 0.0:
		var want := "run" if move.length() > 0.1 else "idle"
		if anim != want:
			play_anim(want)
	if anim == "run" or anim == "idle":
		_face(facing)
	z_index = int(position.x + position.y)   # 화면 아래쪽(바닥 x+y 가 큰 쪽)일수록 앞에 그림
	_motion_fx()
	queue_redraw()


# 한 번의 타격을 적 하나에 넣음 (치명타, 연출 포함)
func strike(e, dmg: float, element: String, knock: Vector2, can_crit := true) -> void:
	var r := roll(dmg) if can_crit else [dmg, false]
	e.take_hit(r[0], element, knock, true, r[1])
	# 보름달: 치명타는 냉기 1 추가
	if r[1] and lv("full_moon") > 0 and is_instance_valid(e) and e.hp > 0.0:
		e.add_chill(1)


# 부서지는 것(항아리·상자)도 맞히기
func _hit_breakables(center: Vector2, reach: float, dir: Vector2, arc_deg: float) -> void:
	for b in get_tree().get_nodes_in_group("breakables"):
		var d: Vector2 = b.position - center
		if d.length() < reach + b.radius and (arc_deg >= 180.0 or absf(dir.angle_to(d)) < deg_to_rad(arc_deg)):
			b.hit()


# v0.14 무기 틀: 지금 무기의 n번째 타 (GameData.WEAPONS 의 combo 목록)
func combo_of(step: int) -> Dictionary:
	var c: Array = weapon["combo"]
	return c[step % c.size()]


# ===== 천근 활: 짧게 누르면 화살, 0.35초 넘게 누르면 모아 쏘기 =====
func _bow_input(delta: float) -> void:
	if Input.is_action_pressed("attack"):
		hold_t += delta
		if hold_t > 0.35 and not charging and swing_left <= 0.0:
			charging = true
		attack_buffer = 0.0
	else:
		if charging:
			_charge_shot(clampf((hold_t - 0.35) / 0.65, 0.0, 1.0))
		elif hold_t > 0.0 or attack_buffer > 0.0:
			attack_buffer = 0.25   # 짧게 눌렀다 뗌 = 보통 화살 (선입력처럼 기억)
		hold_t = 0.0
		charging = false
	if not charging and attack_buffer > 0.0 and not Input.is_action_pressed("attack") and attack_cd <= 0.0 and swing_left <= 0.0:
		attack_buffer = 0.0
		_basic_attack()


func _charge_shot(ratio: float) -> void:
	_aim_assist(220.0)
	var dmg := lerpf(8.0, 30.0, ratio) * power
	var n := GameData.arrow_count(bonus("range"))
	for i in n:
		var off := _spread_offset(i)
		var p := _shoot_arrow(aim.rotated(deg_to_rad(off)), 320.0, 230.0, 5.0, dmg * (1.0 if i == 0 else 0.6), 160.0)
		p.pierce = 99 if i == 0 else 1
	if ratio >= 1.0:
		main.spawn_effect("burst", position, {"radius": 14.0, "color": Color.WHITE})
		Sfx.play("hit_ice")
	play_anim("attack3", true)
	_face(aim)
	attack_cd = 0.35
	anim_lock = 0.25
	main.shake(1.5 + 2.0 * ratio)
	Sfx.play("shoot", 0.0)


# 여러 발 쏠 때 가운데부터 양옆으로 10도씩: 0, +10, -10, +20, -20 …
func _spread_offset(i: int) -> float:
	if i == 0:
		return 0.0
	return 10.0 * ceil(i / 2.0) * (1.0 if i % 2 == 1 else -1.0)


func _shoot_arrow(dir: Vector2, spd: float, rng: float, rad: float, dmg: float, knock: float) -> Projectile:
	var p := Projectile.new()
	p.setup(main, position + dir * 8.0, dir * spd, dmg, "player", attack_element())
	p.radius = rad
	p.life = rng / spd
	p.from_basic = true
	p.arrow = true
	p.knock_power = knock
	main.add_entity(p)
	return p


# 조준 보정: 앞쪽 55도 안, dist 픽셀 안의 가장 가까운 적 쪽으로
func _aim_assist(dist: float) -> void:
	var best = null
	for e in get_tree().get_nodes_in_group("enemies"):
		var d: Vector2 = e.position - position
		if d.length() < dist and absf(aim.angle_to(d)) < deg_to_rad(55.0):
			if best == null or d.length() < (best.position - position).length():
				best = e
	if best != null:
		aim = (best.position - position).normalized()
		facing = aim


# ===== 평타: 무기의 콤보 목록대로 (강화 축복은 _on_basic_hit 에 붙음) =====
func _basic_attack() -> void:
	if combo_window <= 0.0:
		attack_step = 0
	var name: String = combo_of(attack_step)["anim"]
	# 조준 보정: 앞쪽 70도 안, 70픽셀 안에 적이 있으면 그쪽으로 살짝 몸을 돌림
	var best = null
	for e in get_tree().get_nodes_in_group("enemies"):
		var d: Vector2 = e.position - position
		if d.length() < (220.0 if combo_of(attack_step)["shape"] == "arrow" else 80.0) and absf(aim.angle_to(d)) < deg_to_rad(55.0):
			if best == null or d.length() < (best.position - position).length():
				best = e
	# v0.9: 몸에 붙은 적이 있으면 방향과 상관없이 그 적부터 봄
	# (등 뒤에 붙은 적을 두고 앞으로 내딛으면 거리가 벌어져서 헛스윙하던 문제)
	var hug_best = null
	for e in get_tree().get_nodes_in_group("enemies"):
		var d: Vector2 = e.position - position
		if d.length() < RADIUS + e.radius + 10.0 or body_overlap(e):
			if hug_best == null or d.length() < (hug_best.position - position).length():
				hug_best = e
	if hug_best != null:
		best = hug_best
	if best != null:
		aim = (best.position - position).normalized()
		facing = aim
	play_anim(name, true)
	_face(aim)
	swing_step = attack_step
	swing_aim = aim
	swing_total = hit_time(name)
	swing_left = swing_total
	Sfx.play("swing")
	var spd: float = weapon["speed"] * (1.0 + 0.15 * lv("gale_speed"))
	# 다음 타는 이번 동작이 거의 끝나야 나감 (마지막 칸 일부는 다음 타로 끊을 수 있음)
	var last: bool = attack_step == weapon["combo"].size() - 1
	attack_cd = (anim_length(name) - (0.04 if not last else 0.0)) / spd
	anim_lock = anim_length(name) / spd
	combo_window = attack_cd + 0.45
	attack_step = (attack_step + 1) % weapon["combo"].size()


# v0.9.1: 화면에서 적 그림이 주인공 몸통 위에 겹쳐 보이는가?
# 공격 범위는 발밑 한 점에서 재는데, 주인공 그림은 위로 길어서
# 바로 뒤(화면 위쪽)에 선 적은 몸통에 겹쳐 보여도 바닥 거리로는 멀었음 → 이런 적도 맞게 함
func body_overlap(e) -> bool:
	var sc: Vector2 = main.to_screen(e.position - position)   # 화면에서 본 적의 발 위치 (주인공 발 기준)
	return absf(sc.x) < 12.0 + e.radius * 0.5 and sc.y > -30.0 and sc.y < 10.0


# 맞은 적 하나 처리 (근접이든 화살이든 여기로) → 평타 축복은 무기를 몰라도 됨
func _on_basic_hit(e, dmg: float, el: String, knock: Vector2) -> void:
	var extra := 1.0
	if e.wet > 0.0 and lv("spring_slash") > 0:
		extra += 0.25 * lv("spring_slash")
	if e.airborne > 0.0:
		extra += 0.2 * lv("gust_slash")      # 돌풍 베기: 띄운 적
	if e.frozen > 0.0:
		extra += 0.2 * lv("moon_edge")       # 달빛 베기: 빙결된 적
	if e.hp < e.max_hp * 0.3:
		extra += 0.15 * lv("reaper_edge")    # 저승 낫: 체력 30% 이하
	if recent_dash > 0.0:
		extra += 0.12 * lv("swift_cut")      # 바람 가르기: 대시 직후
	if shadow_ready:
		extra += 0.15 * lv("shadow_step")    # 그림자 걸음: 다음 평타
	if weapon["perk"] == "charge_shot" and e.kind in Enemy.CELESTIAL_KINDS:
		extra += 0.2                         # 천근 활: 해·달 계열 +20%
	# 무기 proc: 활(0.7)은 원소가 70% 확률로만 묻음 (화살이 많아서)
	var use_el := el
	if el != "" and weapon["proc"] < 1.0 and randf() > weapon["proc"]:
		use_el = ""
	strike(e, dmg * extra, use_el, knock)
	if weapon["perk"] == "charge_shot":
		shadow_ready = false
		if el != "":
			Sfx.play("hit_" + el)
		Sfx.play("hit")
		main.hitstop(0.03 * GameData.feel(el, "stop"))


# 선(start → dir 방향 len 길이, 폭 width) 안의 적들. 창 찌르기·대시 공격이 같이 씀
func _enemies_in_line(start: Vector2, dir: Vector2, length: float, width: float) -> Array:
	var out := []
	for e in get_tree().get_nodes_in_group("enemies"):
		var to_e: Vector2 = e.position - start
		var along := to_e.dot(dir)
		if along > -4.0 and along < length and absf(to_e.cross(dir)) < width + e.radius:
			out.append(e)
	return out


# 무기가 닿는 순간 (휘두르기 시작하고 조금 뒤). 모양(shape)에 따라 맞는 적이 다름
func _basic_hit(step: int, aim: Vector2) -> void:
	var cb := combo_of(step)
	var range_mult: float = 1.0 + bonus("range") / 100.0
	var dmg: float = cb["dmg"] * power
	var knock: float = cb["knock"]
	var el := attack_element()
	if el == "fire":
		dmg += 4.0 * lv("fire_slash") * 0.5
	var big: bool = cb.get("big", false)
	var shape: String = cb["shape"]
	if shape == "arrow":
		# 화살: 범위 보너스 → 화살 수. 추가 화살은 양옆 10도씩, 피해 60%
		var n := GameData.arrow_count(bonus("range"))
		for i in n:
			var p := _shoot_arrow(aim.rotated(deg_to_rad(_spread_offset(i))), cb["speed"], cb["range"], cb["radius"], dmg * (1.0 if i == 0 else 0.6), knock)
			p.pierce = cb.get("pierce", 0)
		Sfx.play("shoot", 0.0)
		if big:
			main.shake(1.5)
		return
	var reach: float = cb.get("reach", cb.get("len", 36.0)) * range_mult
	var arc: float = cb.get("arc", 180.0)
	var hit_list := []
	if shape == "line":
		# 창 찌르기: 긴 네모 + 몸에 붙은 적. 창끝(끝 30%)에 맞으면 ×1.3 "칭"
		var w: float = cb["width"]
		for e in get_tree().get_nodes_in_group("enemies"):
			var d: Vector2 = e.position - position
			var hugging: bool = d.length() < RADIUS + e.radius + 10.0 or body_overlap(e)
			var along := d.dot(aim)
			if hugging or (along > -4.0 and along < reach + e.radius and absf(d.cross(aim)) < w + e.radius):
				var mult := 1.0
				if weapon["perk"] == "tip_bonus" and along > reach * 0.7:
					mult = 1.3
					main.spawn_effect("spark", e.position, {"color": Color.WHITE, "big": true})
					Sfx.play("hit_ice")
				_on_basic_hit(e, dmg * mult, el, aim * knock)
				hit_list.append(e)
		main.spawn_effect("thrust", position, {"dir": aim, "len": reach})
		arc = 30.0
	else:
		if shape == "circle":
			reach = cb.get("radius", 40.0) * range_mult
			arc = 180.0
		# 부채꼴 안의 적에게 피해
		for e in get_tree().get_nodes_in_group("enemies"):
			var d: Vector2 = e.position - position
			# 몸에 딱 붙은 적은 방향과 상관없이 맞음 (붙어 있으면 방향 계산이 엉뚱해지던 문제)
			var hugging: bool = d.length() < RADIUS + e.radius + 10.0 or body_overlap(e)
			if hugging or (d.length() < reach + e.radius and (arc >= 180.0 or absf(aim.angle_to(d)) < deg_to_rad(arc))):
				_on_basic_hit(e, dmg, el, d.normalized() * knock)
				hit_list.append(e)
	# 월광검 특성: 3타가 맞으면 Q 쿨타임 0.5초 줄어듦
	if big and hit_list.size() > 0 and weapon["perk"] == "q_refund":
		q_cd = maxf(q_cd - 0.5, 0.0)
	_hit_breakables(position, reach, aim, arc)
	if hit_list.size() > 0:
		shadow_ready = false
	# 번개 튀는 베기: 맞은 적 근처의 다른 적에게 번개
	if lv("chain_slash") > 0 and hit_list.size() > 0:
		var from = hit_list[0]
		var jumps := lv("chain_slash")
		for e in get_tree().get_nodes_in_group("enemies"):
			if jumps <= 0:
				break
			if e in hit_list or not is_instance_valid(from):
				continue
			if e.position.distance_to(from.position) < 70.0:
				main.spawn_effect("bolt", Vector2.ZERO, {"points": [from.position, e.position], "color": GameData.ELEMENTS["lightning"]["color"]})
				e.call_deferred("take_hit", 6.0 * power, "lightning", Vector2.ZERO)
				jumps -= 1
	# 3타째 특수 효과들
	if big and hit_list.size() > 0:
		if lv("thunder_hit") > 0:
			for e in hit_list:
				if is_instance_valid(e):
					main.spawn_effect("bolt", Vector2.ZERO, {"points": [e.position, e.position], "sky": true, "color": GameData.ELEMENTS["lightning"]["color"]})
					e.call_deferred("take_hit", 10.0 * lv("thunder_hit") * power, "lightning", Vector2.ZERO)
		if lv("gust_slash") > 0:   # 돌풍 베기: 3타째 적을 띄움 (부유)
			for e in hit_list:
				if is_instance_valid(e):
					e.call_deferred("take_hit", 3.0 * power, "wind", Vector2.ZERO, false)
			main.spawn_effect("spin", position, {"radius": reach, "color": GameData.ELEMENTS["wind"]["color"]})
		if lv("vine_slash") > 0:   # 덩굴 베기: 근처 적 Lv명을 묶음
			var near := get_tree().get_nodes_in_group("enemies").filter(func(e): return e.position.distance_to(position) < reach + 30.0)
			near.sort_custom(func(a, b): return a.position.distance_to(position) < b.position.distance_to(position))
			for e in near.slice(0, lv("vine_slash")):
				e.call_deferred("take_hit", 3.0 * power, "earth", Vector2.ZERO, false)
				main.spawn_effect("ring", e.position, {"radius": e.radius + 4.0, "color": GameData.ELEMENTS["earth"]["color"]})
		if lv("seed_plant") > 0:   # 씨앗 심기
			plant_seed(position + aim * reach * 0.7, 10.0 * lv("seed_plant") * power)
		if lv("heat_blow") > 0:
			var c: Vector2 = position + aim * reach * 0.7
			main.spawn_effect("burst", c, {"radius": 24.0, "color": Color("ff8a3a")})
			for e in get_tree().get_nodes_in_group("enemies"):
				if e.position.distance_to(c) < 24.0 + e.radius:
					e.call_deferred("take_hit", 12.0 * lv("heat_blow") * power, "", (e.position - c).normalized() * 120.0)
	if hit_list.size() > 0:
		# 맞혔을 때만 히트스톱 + 흔들림. 3타째는 더 세게
		# v0.14: 원소마다 멈춤·흔들림이 다름 (GameData.EL_FEEL 표)
		main.hitstop((0.06 if not big else 0.12) * GameData.feel(el, "stop"))   # 역동감 1단계: 1·2타 0.06초, 3타 0.12초
		main.shake((2.0 if not big else 3.5) * GameData.feel(el, "shake"))
		if big:
			main.zoom_punch(0.06)
		Sfx.play("hit" if not big else "heavy")
		if el != "":
			Sfx.play("hit_" + el)

	var col: Color = Color.WHITE if el == "" else GameData.ELEMENTS[el]["color"]
	if shape != "line":
		main.spawn_effect("slash", position, {"dir": aim, "radius": reach, "big": big, "color": col, "flip": step == 1})


# ===== 대시 공격: 대시 중(또는 직후)에 공격 → 앞으로 쭉 찌르며 돌진 =====
func _dash_attack() -> void:
	dash_time = 0.0
	dash_attack_window = 0.0
	var dir := dash_dir
	var start := position
	# v0.14 무기마다 대시 공격이 다름: lunge(검) / long_lunge(창, 더 길게) / back_shot(활, 뒤로 물러나며 한 발)
	if weapon["dash_atk"] == "back_shot":
		_aim_assist(220.0)
		var shot_dir := aim if aim.dot(dir) < 0.3 else -dir   # 보통은 대시 반대쪽으로 쏨
		_shoot_arrow(shot_dir, 300.0, 220.0, 4.0, 14.0 * power, 140.0)
		position = main.room_map.sweep(position, main.clamp_to_arena(position - shot_dir * 16.0, RADIUS + 2), RADIUS)
		play_anim("attack3", true)
		anim_time = hit_time("attack3")
		_face(shot_dir)
		attack_cd = 0.3
		Sfx.play("shoot", 0.0)
		return
	var long: bool = weapon["dash_atk"] == "long_lunge"
	var move_px := 34.0 if long else 22.0
	var reach_px := 64.0 if long else 44.0
	position = main.room_map.sweep(position, main.clamp_to_arena(position + dir * move_px, RADIUS + 2), RADIUS)
	var hit_any := false
	for e in _enemies_in_line(start, dir, reach_px, 10.0):
		strike(e, (18.0 if long else 16.0) * power, attack_element(), dir * 300.0)
		hit_any = true
	_hit_breakables(start + dir * 20.0, 24.0, dir, 180.0)
	main.spawn_effect("thrust", start, {"dir": dir, "len": reach_px})
	play_anim("attack3", true)   # 대시 공격 = 3타 큰 베기 동작
	anim_time = hit_time("attack3")   # 바로 내려치는 칸부터
	_face(dir)
	attack_cd = 0.3
	Sfx.play("swing", 0.0)
	if hit_any:
		main.zoom_punch(0.07)
		main.hitstop(0.09)
		main.shake(3.0)
		Sfx.play("heavy")


# ===== Q: 평타 스킬 (무기 기술) =====
func cast_q() -> void:
	if q_cd > 0.0:
		return
	q_cd = Q_COOLDOWN
	var el := q_element()
	var col: Color = Color("dfe8ff") if el == "" else GameData.ELEMENTS[el]["color"]
	match weapon["q"]:
		"dash_thrust":
			_q_dash_thrust(el)
		"volley":
			_q_volley(el)
		_:
			_q_spin(el, col)
	# 해돋이 회전: 4방향 햇살 (관통)
	if lv("sunrise") > 0:
		for i in 4:
			var dir := aim.rotated(TAU * i / 4.0 + PI / 4.0)
			_beam(dir, 90.0, 14.0 * lv("sunrise") * power)
	main.shake(3.0)
	main.hitstop(0.06)
	Sfx.play("heavy")


# Q에 맞은 적 하나에 붙는 Q 강화 축복 (어느 무기의 Q든 같이)
func _on_q_hit(e) -> void:
	if not is_instance_valid(e) or e.hp <= 0.0:
		return
	if lv("thunder_spin") > 0:
		e.stun = max(e.stun, 0.06 * lv("thunder_spin") * 10.0)
	if lv("chain_spin") > 0:
		e.rooted = max(e.rooted, 0.8)    # 사슬 휘두르기: 잠깐 묶음
	if lv("petal_spin") > 0:
		e.bloom = 4.0                     # 꽃잎 회오리: 개화


# 저승창 Q: 앞으로 크게 돌진하며 찌르기
func _q_dash_thrust(el: String) -> void:
	dash_dir = aim
	var start := position
	position = main.room_map.sweep(position, main.clamp_to_arena(position + aim * 60.0, RADIUS + 2), RADIUS)
	var qdmg := 26.0 * power * (1.0 + 0.2 * lv("chain_spin"))
	for e in _enemies_in_line(start, aim, 70.0 * (1.0 + bonus("range") / 100.0), 12.0):
		strike(e, qdmg, el, aim * 320.0)
		_on_q_hit(e)
	if lv("rock_slam") > 0:   # 땅 찍기: 끝난 자리에서 충격파
		_q_shockwave(position, 30.0, qdmg)
	main.spawn_effect("thrust", start, {"dir": aim, "len": 70.0})
	play_anim("attack2", true)


# 천근 활 Q: 앞쪽 60도로 화살 5발 (+ 범위 보너스 40%마다 1발, 최대 7발)
func _q_volley(el: String) -> void:
	_aim_assist(200.0)
	var n := mini(5 + int(floor(bonus("range") / 40.0)), 7)
	var qdmg := 10.0 * power * (1.0 + 0.2 * lv("chain_spin"))
	for i in n:
		var ang := deg_to_rad(-30.0 + 60.0 * i / float(n - 1))
		var p := Projectile.new()
		p.setup(main, position + aim * 8.0, aim.rotated(ang) * 280.0, qdmg, "player", el)
		p.life = 160.0 / 280.0
		p.arrow = true
		p.knock_power = 120.0
		p.from_basic = false
		p.q_hit = true
		main.add_entity(p)
	play_anim("attack3", true)
	_face(aim)


func _q_shockwave(center: Vector2, r: float, qdmg: float) -> void:
	var r2 := r * 1.5
	for e in get_tree().get_nodes_in_group("enemies"):
		var d2: Vector2 = e.position - center
		if d2.length() < r2 + e.radius:
			strike(e, qdmg * 0.6, "earth", d2.normalized() * 120.0)
	main.spawn_effect("ring", center, {"radius": r2, "color": GameData.ELEMENTS["earth"]["color"]})


# 월광검 Q: 360도 회전 베기
func _q_spin(el: String, col: Color) -> void:
	# 월광검: 360도 회전 베기
	var r := 40.0 * (1.0 + bonus("range") / 100.0 + 0.2 * lv("whirl_spin") + 0.2 * lv("whirl_gather") + 0.2 * lv("petal_spin"))
	var qdmg := 20.0 * power * (1.0 + 0.2 * lv("chain_spin"))
	if hurt_recent > 0.0:
		qdmg *= 1.0 + 0.2 * lv("rock_slam")   # 땅 찍기: 막거나 맞은 직후면 더 셈
	var gather := position + aim * 24.0     # 회오리 회전: 적을 모을 자리
	for e in get_tree().get_nodes_in_group("enemies"):
		var d: Vector2 = e.position - position
		if d.length() < r + e.radius:
			# 소용돌이 회전이면 밖으로 밀지 않고 안으로 끌어당김
			var kb := d.normalized() * (-160.0 if lv("whirl_spin") > 0 else 260.0)
			if lv("whirl_gather") > 0:
				kb = (gather - e.position) * 4.0
			strike(e, qdmg, el, kb)
			_on_q_hit(e)
	if lv("rock_slam") > 0:   # 땅 찍기: 바깥쪽으로 퍼지는 충격파
		var r2 := r * 1.5
		for e in get_tree().get_nodes_in_group("enemies"):
			var d2: Vector2 = e.position - position
			if d2.length() >= r + e.radius and d2.length() < r2 + e.radius:
				strike(e, qdmg * 0.6, "earth", d2.normalized() * 120.0)
		main.spawn_effect("ring", position, {"radius": r2, "color": GameData.ELEMENTS["earth"]["color"]})
	if lv("ice_wall") > 0:   # 빙벽 세우기
		var w := SkillArea.new()
		w.setup_wall(main, position + aim * 30.0, aim, 3 + int(lv("ice_wall") * 20 / 20))
		main.add_effect_node(w)
	_hit_breakables(position, r, aim, 180.0)
	main.spawn_effect("spin", position, {"radius": r, "color": col})
	if lv("thunder_spin") > 0:
		main.spawn_effect("ring", position, {"radius": r + 14.0, "color": GameData.ELEMENTS["lightning"]["color"]})
	play_anim("attack3", true)


func _beam(dir: Vector2, length: float, dmg: float) -> void:
	for e in get_tree().get_nodes_in_group("enemies"):
		var to_e: Vector2 = e.position - position
		if to_e.dot(dir) > 0.0 and to_e.dot(dir) < length and absf(to_e.cross(dir)) < 6.0 + e.radius:
			e.take_hit(dmg, "fire", dir * 60.0)
	main.spawn_effect("beam", position, {"dir": dir, "len": length, "color": Color("ffd26a")})


# ===== E: 발사 스킬 =====
# 달 조각 자동 복귀 시간: 보조 능력치 합이 1이면 10초, 1마다 1초씩 빨라짐, 가장 빨라도 3초 (0 = 없음)
static func return_time(sum: float) -> float:
	if sum <= 0.0:
		return 0.0
	return maxf(11.0 - sum, 3.0)


static func return_text(sum: float) -> String:
	return "없음" if sum <= 0.0 else "%d초" % roundi(return_time(sum))


# 쏜 E 가 멈춘 자리에 달 조각을 떨어뜨림
func drop_shard(pos: Vector2) -> void:
	var s := MoonShard.new()
	s.setup(main, pos, return_time(bonus("e_return")))
	main.add_entity(s)


# 방을 깨면 남은 조각이 모두 돌아옴
func recall_shards() -> void:
	for s in get_tree().get_nodes_in_group("moon_shards"):
		s.flying = true


func cast_e() -> void:
	if e_cd > 0.0:
		return
	if e_ammo <= 0:
		if no_ammo_msg <= 0.0:
			main.hud.show_message("달 조각을 주워야 E를 다시 쏠 수 있어요", Color("e8e4c0"), 1.2)
			no_ammo_msg = 1.5
		return
	e_ammo -= 1
	var kind := e_kind()
	match kind:
		"fire_ball":
			e_cd = 0.3
			var p := Projectile.new()
			p.setup(main, position + aim * 8.0, aim * 220.0, 14.0 * power * (1.0 + 0.3 * (lv("fire_ball") - 1)), "player", "fire")
			p.explode_radius = 24.0 + 3.0 * lv("fire_ball")
			p.shard = true
			main.add_entity(p)
			Sfx.play("fire")
		"bolt_spear":
			e_cd = 0.3
			drop_shard(_chain_lightning(12.0 * power, 2 + lv("bolt_spear")))
			Sfx.play("zap")
		"water_arrow":
			e_cd = 0.3
			var p := Projectile.new()
			p.setup(main, position + aim * 8.0, aim * 260.0, 12.0 * power * (1.0 + 0.25 * (lv("water_arrow") - 1)), "player", "water")
			p.pierce = 3
			p.shard = true
			main.add_entity(p)
			Sfx.play("water")
		"wind_blade":   # 바람 칼날: 갔다가 되돌아옴, 모두 꿰뚫음
			e_cd = 0.3
			var p := Projectile.new()
			p.setup(main, position + aim * 8.0, aim * 230.0, 11.0 * power * (1.0 + 0.25 * (lv("wind_blade") - 1)), "player", "wind")
			p.boomerang = true
			p.pierce = 99
			p.life = 1.1
			p.shard = true
			main.add_entity(p)
			Sfx.play("swing", 0.0)
		"frost_spear":   # 서리 창: 꽂힌 자리에 얼음 장판
			e_cd = 0.3
			var p := Projectile.new()
			p.setup(main, position + aim * 8.0, aim * 250.0, 14.0 * power * (1.0 + 0.25 * (lv("frost_spear") - 1)), "player", "ice")
			p.patch = "ice"
			p.shard = true
			main.add_entity(p)
			Sfx.play("water")
		"soul_chain":   # 저승 사슬: 맞은 적을 끌어옴
			e_cd = 0.3
			var p := Projectile.new()
			p.setup(main, position + aim * 8.0, aim * 260.0, 12.0 * power * (1.0 + 0.25 * (lv("soul_chain") - 1)), "player", "dark")
			p.pull = true
			p.shard = true
			main.add_entity(p)
			Sfx.play("swing", 0.0)
		"thorn_vine":   # 가시 덩굴: 땅을 따라 뻗으며 묶음
			e_cd = 0.3
			var dmg := 10.0 * power * (1.0 + 0.25 * (lv("thorn_vine") - 1))
			for i in 7:
				var a := SkillArea.new()
				a.setup_u(main, main.clamp_to_arena(position + aim * (16.0 + i * 16.0), 4), {"r": 12.0, "delay": 0.05 + i * 0.05, "dmg": dmg, "els": ["earth"], "color": GameData.ELEMENTS["earth"]["color"], "quiet": true})
				main.add_effect_node(a)
			drop_shard(main.clamp_to_arena(position + aim * 112.0, 4))
			Sfx.play("heavy", 0.0)
		"seed_shot":   # 꽃씨 탄: 맞은 적 약화 + 개화
			e_cd = 0.3
			var p := Projectile.new()
			p.setup(main, position + aim * 8.0, aim * 240.0, 10.0 * power * (1.0 + 0.25 * (lv("seed_shot") - 1)), "player", "flower")
			p.weaken = true
			p.shard = true
			main.add_entity(p)
			Sfx.play("shoot", 0.0)
		_:
			# 월광 표창 (원소 없음): 빠르게 날아가 적 하나를 꿰뚫음
			e_cd = 0.3
			var p := Projectile.new()
			p.setup(main, position + aim * 8.0, aim * 280.0, 10.0 * power, "player", "")
			p.pierce = 1
			p.shard = true
			main.add_entity(p)
			Sfx.play("swing", 0.0)


func _chain_lightning(dmg: float, jumps: int) -> Vector2:
	var points := [position]
	var hit := []
	var from := position
	var search := 150.0
	for i in jumps:
		var best = null
		var best_d := search
		for e in get_tree().get_nodes_in_group("enemies"):
			if e in hit:
				continue
			var dist: float = from.distance_to(e.position)
			if dist < best_d:
				best_d = dist
				best = e
		if best == null:
			break
		hit.append(best)
		points.append(best.position)
		from = best.position
		search = 90.0   # 두 번째부터는 가까운 적에게만 튕김
	if hit.is_empty():
		points.append(position + aim * 60.0)   # 적이 없으면 허공에 번쩍
	for e in hit:
		strike(e, dmg, "lightning", Vector2.ZERO)
	main.spawn_effect("bolt", Vector2.ZERO, {"points": points, "color": GameData.ELEMENTS["lightning"]["color"]})
	return points[points.size() - 1]   # 번개가 마지막으로 닿은 자리 (달 조각이 떨어질 곳)


# ===== R: 궁극기 =====
func cast_ult() -> void:
	if ult == "":
		main.hud.show_message("[R] 궁극기: 스테이지 %d부터, 서로 다른 원소 스킬 두 개가 Lv5면 열려요" % GameData.ULT_MIN_STAGE)
		return
	if ult_cd > 0.0:
		return
	ult_cd = GameData.ULT_COOLDOWN * (1.0 - 0.1 * (ult_level - 1))
	var m := (1.0 + 0.3 * (ult_level - 1)) * power
	var info: Dictionary = GameData.ULTIMATES[ult]
	main.hud.show_message(info["name"] + "!", info["color"], 1.5)
	main.shake(5.0)
	main.hitstop(0.1)
	main.spawn_effect("ring", position, {"radius": 60.0, "color": info["color"]})
	Sfx.play("boom")
	var E := GameData.ELEMENTS
	var front: Vector2 = main.clamp_to_arena(position + aim * 50.0, 0)
	match ult:
		"fire+lightning":
			# 천벌의 화살: 적 위치(없으면 주변)에 불벼락 화살 8발
			var enemies := get_tree().get_nodes_in_group("enemies")
			for i in 8:
				var target: Vector2
				if enemies.size() > 0:
					target = enemies[i % enemies.size()].position + Vector2(randf_range(-6, 6), randf_range(-6, 6))
				else:
					target = position + aim * 50.0 + Vector2(randf_range(-40, 40), randf_range(-30, 30))
				var a := SkillArea.new()
				a.setup_strike(main, target, 34.0, 30.0 * m, 0.25 + i * 0.1)
				main.add_effect_node(a)
		"fire+water":
			var a := SkillArea.new()
			a.setup_cloud(main, front, 62.0, 6.0 * m, 4.0, 25.0 * m)
			main.add_effect_node(a)
		"lightning+water":
			var a := SkillArea.new()
			a.setup_tide(main, position, 160.0, 28.0 * m)
			main.add_effect_node(a)
		# ----- v0.11 새 조합 궁극기 25개 (모양 4가지를 섞어 만듦: 내리꽂기 / 줄 / 장판 / 퍼지는 원) -----
		"fire+ice":   # 해달 가르기: 십자로 불·얼음이 번갈아 터짐
			for k in 2:
				_ult_line(aim.rotated(PI / 2.0 * k), 140.0, 8, 18.0, 22.0 * m, [["fire"], ["ice"]], info["color"])
				_ult_line(-aim.rotated(PI / 2.0 * k), 140.0, 8, 18.0, 22.0 * m, [["ice"], ["fire"]], info["color"])
		"fire+wind":   # 불바람 회오리: 적을 쫓아다니는 불 회오리
			_ult_zone(front, {"r": 30.0, "dur": 5.0, "tick": 0.3, "tdmg": 7.0 * m, "els": ["fire"], "follow": 70.0, "pull": 60.0, "color": info["color"], "swirl": true})
		"dark+fire":   # 저승불: 적마다 저승표를 찍고 도깨비불이 터짐
			_ult_strikes(10, 26.0, 26.0 * m, ["dark", "fire"], info["color"], 0.35)
		"earth+fire":   # 한라 분화: 앞쪽 일직선으로 용암
			_ult_line(aim, 190.0, 9, 22.0, 34.0 * m, [["earth", "fire"]], info["color"])
		"fire+flower":   # 멸망꽃: 꽃을 피운 뒤 불꽃으로 터뜨림 (꽃불)
			_ult_wave(140.0, 6.0 * m, ["flower"], info["color"], 0.0)
			_ult_strikes(10, 30.0, 30.0 * m, ["fire"], info["color"], 0.9)
		"lightning+wind":   # 뇌전 돌풍: 번개가 되어 적 사이를 연달아 돌진
			var path := [position]
			var hit := []
			for i in 6:
				var best = null
				for e in get_tree().get_nodes_in_group("enemies"):
					if e in hit:
						continue
					if best == null or e.position.distance_to(path[-1]) < best.position.distance_to(path[-1]):
						best = e
				if best == null:
					break
				hit.append(best)
				path.append(best.position)
				var a := SkillArea.new()
				a.setup_u(main, best.position, {"r": 24.0, "delay": 0.06 * (i + 1), "dmg": 30.0 * m, "els": ["wind", "lightning"], "color": info["color"]})
				main.add_effect_node(a)
			if path.size() > 1:
				main.spawn_effect("bolt", Vector2.ZERO, {"points": path, "color": info["color"], "life": 0.5})
				position = main.room_map.resolve(position, main.clamp_to_arena(path[-1] - aim * 10.0, RADIUS + 2), RADIUS)
			invuln = max(invuln, 0.6)
		"ice+lightning":   # 우박 벼락
			_ult_rain(14, 120.0, 22.0, 20.0 * m, ["ice", "lightning"], info["color"])
		"dark+lightning":   # 강림의 쇠사슬: 끌어모은 뒤 내리침
			_ult_zone(front, {"r": 80.0, "dur": 1.2, "tick": 0.2, "tdmg": 2.0 * m, "els": ["dark"], "pull": 220.0, "color": info["color"]})
			var a := SkillArea.new()
			a.setup_u(main, front, {"r": 50.0, "delay": 1.25, "dmg": 50.0 * m, "els": ["lightning"], "color": info["color"], "sky": true})
			main.add_effect_node(a)
		"earth+lightning":   # 벼락 장승: 끌어당기며 계속 감전
			_ult_zone(front, {"r": 60.0, "dur": 5.0, "tick": 0.5, "tdmg": 9.0 * m, "els": ["earth", "lightning"], "pull": 70.0, "color": info["color"], "totem": true})
		"flower+lightning":   # 번개꽃: 적마다 꽃이 피고 옆으로 번개
			_ult_strikes(8, 22.0, 18.0 * m, ["flower", "lightning"], info["color"], 0.2)
			var _end := _chain_lightning(16.0 * m, 8)
		"water+wind":   # 용오름: 물기둥이 띄웠다 떨어뜨림
			_ult_zone(front, {"r": 50.0, "dur": 3.0, "tick": 0.6, "tdmg": 10.0 * m, "els": ["water", "wind"], "pull": 120.0, "color": info["color"], "swirl": true})
		"ice+water":   # 얼음 바다: 적시고 바로 얼림
			_ult_wave(160.0, 26.0 * m, ["water", "ice"], info["color"], 80.0)
		"dark+water":   # 저승 강물: 검은 물살이 휩쓸며 저승표
			_ult_line(aim, 180.0, 8, 30.0, 18.0 * m, [["water", "dark"]], info["color"], 160.0)
		"earth+water":   # 진흙 늪: 묶고 느리게
			_ult_zone(front, {"r": 64.0, "dur": 5.0, "tick": 0.5, "tdmg": 6.0 * m, "els": ["water", "earth"], "color": info["color"]})
		"flower+water":   # 환생꽃 비: 나는 회복, 적은 젖고 약해짐
			_ult_zone(position, {"r": 90.0, "dur": 4.0, "tick": 0.5, "tdmg": 5.0 * m, "els": ["water", "flower"], "weak": true, "heal": 3.0, "follow_player": true, "color": info["color"]})
		"ice+wind":   # 눈보라: 넓게 따라다니며 점점 얼림
			_ult_zone(position, {"r": 100.0, "dur": 5.0, "tick": 0.5, "tdmg": 6.0 * m, "els": ["ice", "wind"], "follow_player": true, "color": info["color"], "swirl": true})
		"dark+wind":   # 귀신 바람: 끌어당기고 겁먹게 (기절)
			_ult_wave(150.0, 18.0 * m, ["dark"], info["color"], -200.0, 1.5)
		"earth+wind":   # 모래 폭풍: 나는 잘 피하고 적은 앞을 못 봄
			dodge_t = 5.0
			_ult_zone(position, {"r": 90.0, "dur": 5.0, "tick": 0.5, "tdmg": 5.0 * m, "els": ["earth"], "stun": 0.4, "follow_player": true, "color": info["color"], "swirl": true})
		"flower+wind":   # 꽃보라: 밀어내고 나를 감쌈
			shield += 1
			_ult_wave(140.0, 22.0 * m, ["flower", "wind"], info["color"], 260.0)
		"dark+ice":   # 월식: 어둠 속에서 얼고, 깨질 때 큰 피해
			_ult_wave(150.0, 14.0 * m, ["dark", "ice", "ice", "ice"], info["color"], 0.0)
			main.spawn_effect("burst", position, {"radius": 150.0, "color": Color(0.1, 0.05, 0.2), "life": 0.8})
		"earth+ice":   # 서리 가시: 세 줄로 얼음 가시
			for k in [-0.35, 0.0, 0.35]:
				_ult_line(aim.rotated(k), 150.0, 7, 16.0, 26.0 * m, [["ice", "earth"]], info["color"])
		"flower+ice":   # 서리꽃: 얼음꽃에 가둠
			_ult_strikes(8, 28.0, 24.0 * m, ["flower", "ice", "ice", "ice"], info["color"], 0.3)
		"dark+earth":   # 저승 문: 빨아들임
			_ult_zone(front, {"r": 70.0, "dur": 4.0, "tick": 0.3, "tdmg": 7.0 * m, "els": ["dark"], "pull": 160.0, "color": info["color"], "swirl": true})
		"dark+flower":   # 싸움꽃: 적들이 서로 싸움
			_ult_wave(160.0, 10.0 * m, ["flower", "dark"], info["color"], 0.0, 0.0, 5.0)
		"earth+flower":   # 자청비 꽃밭: 묶고 꽃이 지킴
			_ult_zone(position, {"r": 80.0, "dur": 6.0, "tick": 0.6, "tdmg": 7.0 * m, "els": ["earth", "flower"], "color": info["color"]})
		"eclipse":   # 일월합벽 (최종 진화): 화면 전체 일식, 걸린 상태 반응이 한 번에 터짐
			main.spawn_effect("burst", position, {"radius": 400.0, "color": Color(0.05, 0.02, 0.08), "life": 1.2})
			for e in get_tree().get_nodes_in_group("enemies"):
				var a := SkillArea.new()
				a.setup_u(main, e.position, {"r": 30.0, "delay": 0.6, "dmg": 60.0 * m, "els": ["fire", "ice", "lightning", "water", "dark", "lightning"], "color": info["color"], "sky": true})
				main.add_effect_node(a)
			invuln = max(invuln, 1.0)


# ----- 궁극기 모양 도우미 -----
# 적 위치(없으면 앞쪽 주변)에 n번 내리꽂기
func _ult_strikes(n: int, r: float, dmg: float, els: Array, col: Color, delay: float) -> void:
	var enemies := get_tree().get_nodes_in_group("enemies")
	for i in n:
		var target: Vector2 = position + aim * 50.0 + Vector2(randf_range(-40, 40), randf_range(-30, 30))
		if enemies.size() > 0:
			target = enemies[i % enemies.size()].position
		var a := SkillArea.new()
		a.setup_u(main, main.clamp_to_arena(target, 0), {"r": r, "delay": delay + i * 0.08, "dmg": dmg, "els": els, "color": col, "sky": true})
		main.add_effect_node(a)


# 주변 아무 데나 n번 쏟아짐 (우박 등)
func _ult_rain(n: int, spread: float, r: float, dmg: float, els: Array, col: Color) -> void:
	for i in n:
		var target: Vector2 = position + Vector2(randf_range(-spread, spread), randf_range(-spread, spread))
		var a := SkillArea.new()
		a.setup_u(main, main.clamp_to_arena(target, 0), {"r": r, "delay": 0.2 + i * 0.07, "dmg": dmg, "els": els, "color": col, "sky": true})
		main.add_effect_node(a)


# 한 줄로 차례차례 터짐. els_cycle = 칸마다 번갈아 쓸 원소 묶음
func _ult_line(dir: Vector2, length: float, n: int, r: float, dmg: float, els_cycle: Array, col: Color, knock: float = 0.0) -> void:
	for i in n:
		var pos: Vector2 = position + dir * (20.0 + (length - 20.0) * i / maxf(n - 1, 1))
		var a := SkillArea.new()
		a.setup_u(main, main.clamp_to_arena(pos, 0), {"r": r, "delay": 0.05 + i * 0.06, "dmg": dmg, "els": els_cycle[i % els_cycle.size()], "color": col, "knock": knock, "kdir": dir})
		main.add_effect_node(a)


# 머무는 장판
func _ult_zone(pos: Vector2, opts: Dictionary) -> void:
	var a := SkillArea.new()
	a.setup_u(main, pos, opts)
	main.add_effect_node(a)


# 주인공에서 퍼지는 원 (knock < 0 이면 끌어당김)
func _ult_wave(r: float, dmg: float, els: Array, col: Color, knock: float, stun: float = 0.0, confuse: float = 0.0) -> void:
	var a := SkillArea.new()
	a.setup_u(main, position, {"r": r, "wave": true, "dmg": dmg, "els": els, "color": col, "knock": knock, "stun": stun, "confuse": confuse})
	main.add_effect_node(a)


# ===== 대시에 붙는 강화 =====
func _dash_trail(old: Vector2) -> void:
	if lv("flower_path") > 0:   # 꽃길 걸음: 지나간 자리에 꽃
		trail_t -= get_process_delta_time()
		if trail_t <= 0.0:
			trail_t = 0.06
			var fa := SkillArea.new()
			fa.setup_u(main, position, {"r": 10.0, "dur": 2.0, "tick": 0.5, "tdmg": 2.0 * lv("flower_path") * power, "els": ["flower"], "weak": true, "color": GameData.ELEMENTS["flower"]["color"]})
			main.add_effect_node(fa)
	if lv("flame_dash") > 0 and randf() < 0.5:
		var a := SkillArea.new()
		a.setup_embers(main, position, 10.0, 6.0 * lv("flame_dash") * power, 1.5)
		main.add_effect_node(a)
	if lv("bolt_dash") > 0:
		for e in get_tree().get_nodes_in_group("enemies"):
			if e.position.distance_to(position) < 14.0 + e.radius and e.stun <= 0.0:
				strike(e, 8.0 * lv("bolt_dash") * power, "lightning", Vector2.ZERO)
				e.stun = 0.3


func _dash_end() -> void:
	recent_dash = 0.6
	if lv("shadow_step") > 0:   # 그림자 걸음: 1초 동안 적이 못 봄 + 다음 평타 강화
		unseen = 1.0
		shadow_ready = true
		main.spawn_effect("ring", position, {"radius": 18.0, "color": GameData.ELEMENTS["dark"]["color"]})
	if lv("seed_dash") > 0:     # 씨앗 뿌리기: 대시 자리에 씨앗 3개
		for i in 3:
			plant_seed(position + Vector2.RIGHT.rotated(TAU * i / 3.0 + randf()) * 12.0, 6.0 * lv("seed_dash") * power)
	var n := lv("mist_step")
	if n <= 0:
		return
	var r := 30.0
	for e in get_tree().get_nodes_in_group("enemies"):
		var d: Vector2 = e.position - position
		if d.length() < r + e.radius:
			strike(e, 7.0 * n * power, "water", d.normalized() * 120.0)
	main.spawn_effect("ring", position, {"radius": r, "color": GameData.ELEMENTS["water"]["color"]})


# 씨앗 하나 심기: 2초 뒤 터짐 (대지 피해 + 새싹 회복)
func plant_seed(pos: Vector2, dmg: float) -> void:
	var a := SkillArea.new()
	a.setup_u(main, main.clamp_to_arena(pos, 4), {"r": 26.0, "delay": 2.0, "dmg": dmg, "els": ["earth"], "color": GameData.ELEMENTS["earth"]["color"], "seed": true,
		"heal_burst": 3.0 * lv("sprout")})
	main.add_effect_node(a)


# ===== 피해 받기 =====
func take_damage(amount: float, from_floor := false) -> void:
	if invuln > 0.0 or dead:
		return
	hurt_recent = 1.5
	# 모래 폭풍 속에서는 절반 확률로 피함
	if dodge_t > 0.0 and not from_floor and randf() < 0.5:
		invuln = 0.3
		main.spawn_effect("text", position, {"text": "회피", "color": Color("e0c890")})
		return
	# 물 장막이 있으면 피해 대신 장막이 터짐
	if shield > 0 and not from_floor:
		shield -= 1
		# 물 장막: 막는 순간 물이 튀어 주변 적을 적시고 밀어냄
		for e in get_tree().get_nodes_in_group("enemies"):
			var d: Vector2 = e.position - position
			if d.length() < 44.0 + e.radius:
				e.wet = max(e.wet, 3.0)
				e.knock_vel += d.normalized() * 160.0
		main.spawn_effect("ring", position, {"radius": 44.0, "color": GameData.ELEMENTS["water"]["color"]})
		invuln = 0.6
		main.spawn_effect("ring", position, {"radius": 16.0, "color": Color("7cc4ff")})
		main.spawn_effect("text", position, {"text": "막음!", "color": Color("7cc4ff")})
		Sfx.play("water", 0.0)
		return
	if main.curse_on("dmg_up"):
		amount *= 1.25   # 마고할미 저주: 받는 피해 +25%
	amount *= maxf(0.4, 1.0 - 0.06 * lv("stone_skin"))   # 돌 피부
	hp -= amount
	hurt_flash = 0.25
	if from_floor:
		invuln = 0.15
		main.spawn_effect("text", position, {"text": str(int(amount)), "color": Color("ff9040")})
		main.shake(1.5)
	elif amount >= 18.0 and hp > 0.0:
		# 아주 센 공격(보스 내려찍기 등)은 쓰러졌다가 일어남
		invuln = 1.8
		play_anim("down", true)
		anim_lock = anim_length("down")
		swing_left = 0.0
		main.shake(6.0)
		main.hitstop(0.12)
		main.spawn_effect("text", position, {"text": str(int(amount)), "color": Color("ff5050"), "big": true})
		main.spawn_effect("spark", position, {"color": Color("ff5050")})
	else:
		invuln = 1.5   # v0.8: 맞은 뒤 1.5초 무적 (깜빡임)
		# v0.9: 휘두르는 중에 맞으면 공격을 끊지 않음 (붙은 적에게 맞으면서 공격이 취소돼 영영 못 때리던 문제)
		if swing_left <= 0.0:
			play_anim("hit", true)
		main.shake(4.0)
		main.hitstop(0.08)
		main.spawn_effect("text", position, {"text": str(int(amount)), "color": Color("ff5050"), "big": true})
		main.spawn_effect("spark", position, {"color": Color("ff5050")})
	Sfx.play("hurt", 0.0)
	if hp <= 0.0:
		hp = 0.0
		dead = true
		play_anim("down")
		main.on_player_dead()


# 목숨을 하나 써서 일어남 (쓰러짐 → 일어나기 그림)
func use_life() -> void:
	dead = false
	hp = max_hp * 0.6
	invuln = 2.0
	play_anim("down", true)
	anim_time = 3.0 / ANIMS["down"]["fps"]   # 누운 칸부터 일어나는 칸까지 재생
	anim_lock = 3.0 / ANIMS["down"]["fps"]


func heal(amount: float) -> void:
	if main.curse_on("no_heal"):
		return   # 마고할미 저주: 회복 안 됨
	hp = min(hp + amount, max_hp)


# 대시 최대 횟수 (마고할미 저주 "대시 1번만"이면 1)
func dash_max() -> int:
	return 1 if main.curse_on("dash_one") else max_dash + GameData.dash_count_bonus(boons)


# 지금 칸의 찌그러짐 값: x = 가로 배율, y = 세로 배율, z = 앞으로 내미는 픽셀
# (그림은 왼쪽을 보고 있으므로 앞 = -x 쪽. 좌우 반전은 위에서 따로 처리)
func squash(frame: int) -> Vector3:
	if anim.begins_with("attack"):
		var h: int = ANIMS[anim]["hit"]
		if frame == h - 1:
			return Vector3(1.12, 0.88, 0.0)    # 준비: 낮게 웅크림
		if frame == h:
			return Vector3(0.9, 1.1, -3.0)     # 휘두름: 길게 늘어나며 앞으로
	elif anim == "dash":
		return Vector3(1.15, 0.85, 0.0)
	elif anim == "run" and frame % 6 in [0, 3]:
		return Vector3(1.06, 0.94, 0.0)        # 발이 땅에 닿는 칸
	return Vector3(1, 1, 0)


# 매 프레임 효과: 대시·3타 잔상, 달리기 흙먼지
func _motion_fx() -> void:
	fx_tick += 1
	var sheet: Dictionary = sheets[sheet_key()]
	var frame := anim_frame(anim, anim_time)
	frame = frame % sheet["frames"] if ANIMS[anim]["loop"] else mini(frame, sheet["frames"] - 1)
	# 잔상은 몸이 움직였을 때만 (제자리에서 남기면 몸 위에 보라 덩어리가 겹쳐 보임)
	if (anim == "dash" or (anim == "attack3" and anim_lock > 0.0)) and fx_tick % 2 == 0 and position.distance_to(last_after_pos) > 1.5:
		last_after_pos = position
		var sq := squash(frame)
		main.spawn_effect("after", position, {"sil": sheet["sil"], "frame": frame, "flip": anim_flip,
			"ox": sheet["ox"][frame], "sq": sq, "color": Color("6e5a86"), "z": z_index - 1})
	if anim == "run":
		if frame in [0, 3] and frame != last_run_frame:
			main.spawn_effect("dust", position, {"color": Color("615a63")})
		last_run_frame = frame
	else:
		last_run_frame = -1


func _draw() -> void:
	# 은은한 달빛 (어두운 바닥에서도 주인공이 잘 보이게) + 그림자
	draw_circle(Vector2.ZERO, 26.0, Color(0.55, 0.6, 1.0, 0.07))
	draw_circle(Vector2.ZERO, 16.0, Color(0.55, 0.6, 1.0, 0.08))
	draw_circle(Vector2.ZERO, 8.0, Color(0, 0, 0, 0.35))
	# 천근 활 모으는 중: 발밑에 조준 점선 (다 모이면 하얗게)
	if charging:
		var ratio := clampf((hold_t - 0.35) / 0.65, 0.0, 1.0)
		var lc := Color(1, 1, 1, 0.9) if ratio >= 1.0 else Color(1, 0.85, 0.5, 0.35 + 0.4 * ratio)
		for k in 11:
			var a0: Vector2 = aim * (12.0 + k * 20.0)
			draw_line(a0, a0 + aim * 10.0, lc, 1.0)
	# 평타에 원소가 묻어 있으면 발밑에 그 색 고리
	var ael := attack_element()
	if ael != "":
		draw_arc(Vector2.ZERO, 10.0, 0, TAU, 16, Color(GameData.ELEMENTS[ael]["color"], 0.5), 1.0)
	# 여기부터는 똑바로 선 그림 (아이소메트릭 비틀림을 되돌림)
	# 무적일 때 깜빡임 (쓰러진 동안은 깜빡이지 않음)
	if not dead and invuln > 0.0 and dash_time <= 0.0 and anim_lock <= 0.0 and int(invuln * 20) % 2 == 0:
		return
	var sheet: Dictionary = sheets[sheet_key()]
	var info: Dictionary = ANIMS[anim]
	var frame := anim_frame(anim, anim_time)
	if info["loop"]:
		frame = frame % sheet["frames"]
	else:
		frame = mini(frame, sheet["frames"] - 1)
	if dead:
		frame = mini(frame, 2)    # 쓰러진 칸에서 멈춤
	var ox: float = sheet["ox"][frame]
	var t: Transform2D = main.counter
	if anim_flip:
		t = t * Transform2D(0, Vector2(-1, 1), 0, Vector2.ZERO)   # 좌우 반전
	# 역동감: 찌그러짐·늘어남 (발밑을 기준으로 크기를 바꿈) + 타격 칸에서 3px 내밀기
	var sq := squash(frame)
	t = t * Transform2D(0, Vector2(sq.x, sq.y), 0, Vector2(sq.z, -climb_h))
	draw_set_transform_matrix(t)
	# 장식(뒤쪽): 붉은 댕기가 머리 뒤에서 펄럭임
	if "ribbon" in GameData.owned_decor:
		var wave := sin(anim_time * 10.0) * 2.0
		var rc: Color = GameData.DECOR["ribbon"]["color"]
		draw_line(Vector2(4 + ox, -40), Vector2(12 + ox, -36 + wave), rc, 2.0)
		draw_line(Vector2(4 + ox, -39), Vector2(10 + ox, -31 - wave), rc, 2.0)
	# 달빛 두루마기: 몸 둘레에 은은한 푸른 빛
	if "robe" in GameData.owned_decor:
		draw_texture_rect_region(sheet["tex"], Rect2(-FEET.x + ox - 1, -FEET.y, FRAME, FRAME), Rect2(frame * FRAME, 0, FRAME, FRAME), Color(0.5, 0.7, 1.0, 0.35))
		draw_texture_rect_region(sheet["tex"], Rect2(-FEET.x + ox + 1, -FEET.y, FRAME, FRAME), Rect2(frame * FRAME, 0, FRAME, FRAME), Color(0.5, 0.7, 1.0, 0.35))
	# 몸 (피격 순간에는 하얗게 번쩍)
	var flash := 1.0 + hurt_flash * 6.0
	draw_texture_rect_region(sheet["tex"], Rect2(-FEET.x + ox, -FEET.y, FRAME, FRAME), Rect2(frame * FRAME, 0, FRAME, FRAME), Color(flash, flash, flash))
	# 장식(앞쪽): 초승달이 머리 위에 떠 있음
	if "crescent" in GameData.owned_decor and not dead:
		var cy := -50.0 + sin(anim_time * 3.0)
		var cc: Color = GameData.DECOR["crescent"]["color"]
		draw_arc(Vector2(ox - 2, cy), 4.0, deg_to_rad(110), deg_to_rad(290), 8, cc, 1.5)
	# 달빛 보호막이 남아 있으면 몸 앞에 얇은 원
	if shield > 0:
		draw_arc(Vector2(ox - 3, -20), 16.0, 0, TAU, 20, Color(0.8, 0.85, 1.0, 0.4), 1.0)
