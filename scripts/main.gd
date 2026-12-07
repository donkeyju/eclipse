# main.gd
# ---------------------------------------------------------------
# 게임 전체의 진행을 맡는 "관리자" 입니다. (main.tscn 의 맨 위 노드)
# 한 판(런)의 흐름 (v0.5):
#   0. 준비 화면 (박씨 나무 / 장식 / 무기)
#   1. 시작 원소 강화 하나 고르기
#   2. 방 1~6: 적 웨이브를 모두 쓰러뜨리면 → 그 방에 걸린 보상을 받음
#      → 뒤쪽 벽에 문(게이트) 2~3개가 열림. 문 위 아이콘을 보고 다음 방(=다음 보상)을 고름
#   3. 방 7: 보스 → 이기면 보스 보상(목숨/박씨/신물 조각) 하나 고르고 승리
#   4. 죽으면 게임오버 (광고 부활 BM 스텁 / 준비 화면으로)
# ---------------------------------------------------------------
extends Node2D

# 지금 방의 크기 (바닥 좌표). 방마다 바뀜 → const 가 아니라 var
var ARENA := Rect2(0, 0, 312, 312)

# ===== 아이소메트릭(대각선 시점) =====
# 게임 계산은 위에서 내려다본 "바닥 좌표"로 하고, 화면에 그릴 때만 마름모 모양으로 비틉니다.
#   바닥에서 오른쪽(x+1) → 화면에서 오른쪽 아래 (1, 0.5)
#   바닥에서 아래쪽(y+1) → 화면에서 왼쪽 아래  (-1, 0.5)
# world 노드에 이 변환을 걸어 두면 바닥·그림자·장판은 자동으로 대각선이 됩니다.
# 캐릭터 그림은 똑바로 서 있어야 하므로 counter(되돌리는 변환)를 써서 다시 세웁니다.
const ISO_X := Vector2(1, 0.5)
const ISO_Y := Vector2(-1, 0.5)
var iso := Transform2D(ISO_X, ISO_Y, Vector2.ZERO)
var counter := Transform2D(ISO_X, ISO_Y, Vector2.ZERO).affine_inverse()
var world: Node2D
const CAMERA_ZOOM := 1.5   # v0.6: 휴대폰 가로 화면(780x360)에서 캐릭터가 1.5배 크게 보이게
const MAX_ROOMS := 7          # 방 6개 + 보스 방

# 방마다 나오는 웨이브 목록. 웨이브 하나 = 등장하는 적 종류 목록
const ROOM_WAVES := [
	[["slime", "slime", "slime"], ["slime", "slime", "archer"]],
	[["slime", "slime", "archer", "crow"], ["brute", "slime", "slime"]],
	[["brute", "archer", "slime", "vinehand"], ["archer", "crow", "crow", "slime"]],
	[["brute", "archer", "crow", "slime", "vinehand"], ["brute", "brute", "slime", "slime", "archer"]],
	[["archer", "archer", "crow", "brute", "vinehand"], ["brute", "brute", "crow", "slime", "slime"]],
	[["brute", "crow", "archer", "archer", "vinehand"], ["brute", "archer", "crow", "slime", "slime", "vinehand"]],
	[["boss"]],
]
# v0.12 2장 천지왕의 궁전 (천둥 계열: 처음부터 대전 상태, 번개 피해 절반)
#   s2_jol 뇌졸(졸개) · s2_drum 천둥북 고수(제자리 충격파) · s2_horse 구름말(돌진 + 전기 줄)
#   s2_guard 궁전 창졸(정면 방패 + 긴 창) · s2_boy 뇌고 동자(도망 다니며 동료에게 번개 껍질)
const ROOM_WAVES_2 := [
	[["s2_jol", "s2_jol", "s2_jol"], ["s2_jol", "s2_jol", "s2_drum"]],
	[["s2_jol", "s2_jol", "s2_drum", "s2_horse"], ["s2_guard", "s2_jol", "s2_jol"]],
	[["s2_guard", "s2_drum", "s2_jol", "s2_boy"], ["s2_horse", "s2_horse", "s2_jol", "s2_jol"]],
	[["s2_guard", "s2_guard", "s2_boy", "s2_jol", "s2_jol"], ["s2_horse", "s2_drum", "s2_jol", "s2_jol", "s2_guard"]],
	[["s2_drum", "s2_drum", "s2_horse", "s2_guard", "s2_boy"], ["s2_guard", "s2_horse", "s2_jol", "s2_jol", "s2_jol"]],
	[["s2_guard", "s2_horse", "s2_drum", "s2_boy", "s2_jol"], ["s2_guard", "s2_guard", "s2_horse", "s2_jol", "s2_jol", "s2_boy"]],
	[["sun_gen", "moon_gen"]],
]
const ELITE_WAVES_2 := [["s2_elite", "s2_jol", "s2_jol"], ["s2_drum", "s2_horse"]]
# v0.13 3장 해 사냥 (해 계열: 화상 안 걸림, 물을 맞으면 증발)
#   s3_bul 불똥이(졸개, 죽은 자리에 불씨) · s3_mirror 볕살 거울(제자리 광선) · s3_boar 불멧돼지(돌진 + 불길, 벽에 쾅 하면 기절)
#   s3_hwaro 화로 지기(동료 공격력 올림, 화로를 깨면 약해짐) · s3_heuk 흑점 덩이(부풀었다 폭발, 물 맞으면 피식)
const ROOM_WAVES_3 := [
	[["s3_bul", "s3_bul", "s3_bul"], ["s3_bul", "s3_bul", "s3_mirror"]],
	[["s3_bul", "s3_bul", "s3_mirror", "s3_boar"], ["s3_heuk", "s3_bul", "s3_bul"]],
	[["s3_boar", "s3_mirror", "s3_bul", "s3_hwaro"], ["s3_heuk", "s3_heuk", "s3_bul", "s3_bul"]],
	[["s3_boar", "s3_boar", "s3_hwaro", "s3_bul", "s3_bul"], ["s3_mirror", "s3_mirror", "s3_heuk", "s3_bul", "s3_boar"]],
	[["s3_mirror", "s3_boar", "s3_hwaro", "s3_heuk", "s3_bul"], ["s3_boar", "s3_boar", "s3_bul", "s3_bul", "s3_heuk"]],
	[["s3_boar", "s3_mirror", "s3_hwaro", "s3_heuk", "s3_bul"], ["s3_boar", "s3_mirror", "s3_mirror", "s3_bul", "s3_bul", "s3_heuk"]],
	[["second_sun"]],
]
const ELITE_WAVES_3 := [["s3_elite", "s3_bul", "s3_bul"], ["s3_mirror", "s3_boar"]]
# v0.15 4장 달 사냥 (얼어붙은 호수): 맵만 먼저. 4장 몬스터 그림이 오기 전까지는 앞 장 몬스터를 섞어 씀 (임시)
#   보스도 임시로 해문장·달문장 (4장 체력 배율 적용 안 됨 → 보스는 그대로)
const ROOM_WAVES_4 := [
	[["s3_bul", "s2_jol", "s3_bul"], ["s2_jol", "s3_bul", "s3_mirror"]],
	[["s3_bul", "s2_drum", "s3_boar", "s2_jol"], ["s2_guard", "s3_bul", "s3_heuk"]],
	[["s2_horse", "s3_mirror", "s3_bul", "s2_boy"], ["s3_heuk", "s3_heuk", "s2_jol", "s3_bul"]],
	[["s3_boar", "s2_guard", "s3_hwaro", "s2_jol", "s3_bul"], ["s3_mirror", "s2_drum", "s3_heuk", "s2_jol", "s3_boar"]],
	[["s2_drum", "s3_boar", "s2_guard", "s3_heuk", "s3_bul"], ["s3_boar", "s2_horse", "s2_jol", "s3_bul", "s3_heuk"]],
	[["s3_boar", "s3_mirror", "s2_guard", "s2_boy", "s3_bul"], ["s2_guard", "s3_mirror", "s2_horse", "s3_bul", "s2_jol", "s3_heuk"]],
	[["sun_gen", "moon_gen"]],
]
const ELITE_WAVES_4 := [["s3_elite", "s2_jol", "s3_bul"], ["s2_elite", "s3_bul"]]
const MAX_STAGE := 4   # 지금 만들어진 마지막 장
const STAGE_NAMES := {1: "박 넝쿨 길", 2: "천지왕의 궁전", 3: "해 사냥", 4: "달 사냥"}

var player: Player
var hud: Hud
var room_map: RoomMap
var entities: Node2D     # 주인공, 적, 탄, 소품을 담는 상자
var effects: Node2D      # 효과를 담는 상자
var room := 0
var dev: DevMode
var cam_lead := Vector2.ZERO
var zoom_extra := 0.0
var slowmo_end_ms := 0
var slowmo_scale := 1.0
var stage := 1   # 지금 몇 번째 스테이지인지 (v0.12: 1장 → 2장)
var wave := 0
var state := "start"     # hub / start / fight / room_reward / gates / shop / boss_reward / dead / victory
var pending_spawns := 0  # 곧 나타날 예정인 적 수
var current_rewards: Array = []
var room_reward: Dictionary = {}   # 지금 방을 깨면 받을 보상 (문을 고를 때 정해짐)
var shop_seen := false
var coins := 0                     # 엽전 (한 판 동안만)
var revive_used := false
var shake_amount := 0.0
var camera: Camera2D
var hitstop_end_ms := 0   # 히트스톱이 끝나는 시각 (밀리초)
# v0.9 마고할미
const MAGO_CHANCE := 0.10        # 방을 깰 때마다 문양이 생길 확률
const MAGO_MIN_ROOM := 3         # 1스테이지 3번 방부터
var curses := {}                 # 걸린 저주: 이름 -> 남은 방 수 (-1 = 이번 판 끝까지)
var mago_queue: Array = []       # 마고할미 보상으로 연달아 고를 것들 (원소·축복)
var in_mago := false             # 지금 마고할미 방에 있는지
var extra_gate_stage := 0        # 이 스테이지 동안 보상 문 +1
# v0.11 엘리트(중간 보스) 문
const ELITE_CHANCE := 0.30       # 2~4번 방을 깬 뒤 이 확률로 엘리트 문이 하나 섞임
const ELITE_WAVES := [["elite", "slime", "slime"], ["archer", "crow"]]
var elite_stage := 0             # 이 스테이지에 엘리트 문이 이미 나왔으면 그 스테이지 번호
var elite_room := false          # 지금 방이 엘리트 방인지


func _ready() -> void:
	randomize()
	world = Node2D.new()
	world.transform = iso
	add_child(world)

	room_map = RoomMap.new()
	room_map.z_index = -1000
	world.add_child(room_map)

	entities = Node2D.new()   # 앞뒤 순서는 각자 z_index 로 정함 (화면 아래쪽일수록 앞)
	world.add_child(entities)
	effects = Node2D.new()
	effects.z_index = 2000    # 효과는 항상 캐릭터보다 앞에
	world.add_child(effects)

	player = Player.new()
	player.main = self
	entities.add_child(player)

	# 카메라: 주인공을 부드럽게 따라감
	camera = Camera2D.new()
	camera.zoom = Vector2(CAMERA_ZOOM, CAMERA_ZOOM)
	camera.position_smoothing_enabled = true
	camera.position_smoothing_speed = 8.0
	add_child(camera)
	camera.make_current()

	hud = Hud.new()
	hud.main = self
	add_child(hud)
	add_child(TouchControls.new())
	GameData.dev_mode = GameData.dev_mode or DevMode.wanted()
	dev = DevMode.new()   # 개발자 모드 도구 (켜져 있을 때만 열림)
	dev.main = self
	add_child(dev)

	_build_room("plaza")
	open_hub()


# 방 하나를 새로 만듦 (지도 + 카메라 범위)
func _build_room(layout: String) -> void:
	_clear_room()
	room_map.build(self, layout, randi())
	ARENA = room_map.rect
	camera.limit_left = int(to_screen(Vector2(ARENA.position.x, ARENA.end.y)).x - 60)
	camera.limit_right = int(to_screen(Vector2(ARENA.end.x, ARENA.position.y)).x + 60)
	camera.limit_top = int(to_screen(ARENA.position).y - 90)
	camera.limit_bottom = int(to_screen(ARENA.end).y + 50)
	player.position = room_map.start_pos
	player.last_ground = room_map.start_pos
	camera.position = to_screen(player.position)
	camera.reset_smoothing()


# ===== 준비 화면 (박씨 나무 / 장식 상점 / 무기) =====
func open_hub() -> void:
	get_tree().paused = false
	hud.hide_end()
	hud.hide_rewards()
	state = "hub"
	player.reset_stats()
	player.hp = player.max_hp
	_build_room("village")
	# 마을의 박씨 덩굴(입구)은 처음부터 열려 있음 → 타고 오르면 언제나 스테이지 1부터 출발
	room_map.gates_open = true
	for gb in room_map.gate_blocks:
		gb.queue_free()
	var g := Gate.new()
	g.setup(self, room_map.cell_center(room_map.gate_cells[0]), {"type": "start"})
	entities.add_child(g)
	hud.show_hub()
	# 처음 온 사람에게는 촌장이 먼저 말을 걺
	if not "ch_first" in GameData.seen_lines:
		get_tree().create_timer(0.6).timeout.connect(func(): if state == "hub": talk_to("3"))


# v0.11: 박씨 덩굴을 타고 올라가는 짧은 장면 → 1장 첫 방 (마을 → 1장에서만)
func _climb_vine() -> void:
	state = "climb"
	var vine_pos := room_map.cell_center(room_map.gate_cells[0])
	player.position = vine_pos + Vector2(0, 10)
	player.climbing = true
	player.anim_back = true
	player.anim_flip = false
	player.play_anim("run")
	hud.show_message("박씨 덩굴을 타고 하늘로…", Color("c8e070"), 1.5)
	var tw := create_tween()
	tw.tween_property(player, "climb_h", 120.0, 1.4).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN)
	tw.tween_callback(_finish_climb)


func _finish_climb() -> void:
	player.climbing = false
	player.climb_h = 0.0
	start_run()


# 마을: 가장 가까운 사람에게 말 걸기 (가까이 아무도 없으면 false)
func hub_interact() -> bool:
	for n in entities.get_children():
		if n is Npc and n.near_player():
			talk_to(n.npc_id)
			return true
	return false


func talk_to(npc_id: String) -> void:
	Sfx.play("pick", 0.0)
	hud.show_npc(npc_id, VillageData.next_line(npc_id))


# ===== 한 판 시작 =====
func start_run() -> void:
	get_tree().paused = false
	hud.hide_end()
	hud.hide_hub()
	player.reset_stats()
	GameData.runs += 1
	room = 0
	stage = 1
	if OS.get_environment("START_STAGE") != "":
		stage = int(OS.get_environment("START_STAGE"))   # 테스트용: 2장부터 시작
	coins = 15 * GameData.tree_level("coin")
	revive_used = false
	shop_seen = false
	curses = {}
	mago_queue = []
	in_mago = false
	extra_gate_stage = 0
	elite_stage = 0
	elite_room = false
	_build_room("plaza")
	state = "start"
	# 첫 보상 = 시작 강화 고르기. v0.11: 원소 8개 중 무작위 3개, 원소마다 평타 강화 하나씩
	current_rewards = []
	var starts := {"fire": "fire_slash", "lightning": "chain_slash", "water": "wave_slash", "wind": "gust_slash",
		"ice": "frost_slash", "dark": "mark_slash", "earth": "vine_slash", "flower": "petal_slash"}
	var pick: Array = starts.keys()
	pick.shuffle()
	if OS.get_environment("START_EL") != "":
		pick = OS.get_environment("START_EL").split(",")   # 테스트용: 시작 원소 고정
	for el in pick.slice(0, 3):
		current_rewards.append(_boon_card(starts[el], 1))
	_open_reward("일식 : ECLIPSE — 첫 힘을 빌려줄 신을 고르세요")


func _process(delta: float) -> void:
	# 히트스톱 끝났으면 원래 속도로
	if hitstop_end_ms > 0 and Time.get_ticks_msec() >= hitstop_end_ms:
		hitstop_end_ms = 0
		Engine.time_scale = GameData.base_time_scale * (slowmo_scale if slowmo_end_ms > 0 else 1.0)
	# 카메라가 주인공을 따라감 + 달리는 방향을 조금 앞서 보여 줌
	var lead := Vector2.ZERO
	if player.facing.length() > 0.0 and state != "hub":
		var moving := Input.get_vector("move_left", "move_right", "move_up", "move_down").length() > 0.1
		lead = floor_dir_to_screen(player.facing).normalized() * (28.0 if moving else 0.0)
	cam_lead = cam_lead.lerp(lead, minf(1.0, 3.0 * delta / maxf(Engine.time_scale, 0.05)))
	camera.position = to_screen(player.position) + cam_lead - Vector2(0, player.climb_h)
	# 확대 펀치: 강한 타격 순간 살짝 확대됐다가 돌아옴
	zoom_extra = move_toward(zoom_extra, 0.0, 0.6 * delta / maxf(Engine.time_scale, 0.05))
	camera.zoom = Vector2.ONE * (CAMERA_ZOOM + zoom_extra)
	# 슬로모션 (방의 마지막 적을 쓰러뜨렸을 때)
	if slowmo_end_ms > 0 and Time.get_ticks_msec() >= slowmo_end_ms:
		slowmo_end_ms = 0
		Engine.time_scale = GameData.base_time_scale
	# 화면 흔들림 (카메라를 살짝살짝 움직임)
	if shake_amount > 0.0:
		shake_amount = max(shake_amount - 20.0 * delta / Engine.time_scale, 0.0)
		camera.offset = Vector2(randf_range(-1, 1), randf_range(-1, 1)) * shake_amount
	else:
		camera.offset = Vector2.ZERO

	if state == "fight" and pending_spawns == 0 and get_tree().get_nodes_in_group("enemies").is_empty():
		if wave < room_waves().size():
			_spawn_wave(room_waves()[wave])
			wave += 1
		else:
			_room_cleared()


# ===== 방 진행 =====
# 개발자 모드: 지금 방을 건너뛰고 바로 보스 방으로
func dev_jump_to_boss() -> void:
	hud.hide_rewards()
	get_tree().paused = false
	pending_spawns = 0
	room = MAX_ROOMS - 1
	_next_room({})


# 지금 방의 웨이브 목록 (엘리트 방이면 엘리트 웨이브)
func room_waves() -> Array:
	if stage >= 4:
		return ELITE_WAVES_4 if elite_room else ROOM_WAVES_4[room - 1]
	if stage >= 3:
		return ELITE_WAVES_3 if elite_room else ROOM_WAVES_3[room - 1]
	if stage >= 2:
		return ELITE_WAVES_2 if elite_room else ROOM_WAVES_2[room - 1]
	return ELITE_WAVES if elite_room else ROOM_WAVES[room - 1]


func _next_room(reward: Dictionary) -> void:
	in_mago = false
	player.e_ammo = player.E_MAX   # 새 방은 달 조각을 모두 들고 시작
	elite_room = reward.get("type", "") == "elite"
	room += 1
	wave = 0
	room_reward = reward
	if room >= MAX_ROOMS:
		_build_room("boss")
		state = "fight"
		if stage >= 4:
			hud.show_message("보스 방! (임시) 얼어붙은 호수에 해문장·달문장이 다시 나타났다 — 4장 보스는 그림이 오면 바뀌어요", Color("bfe4ff"), 3.0)
		elif stage >= 3:
			hud.show_message("보스 방! 하늘에 뜬 두 번째 해 — 흑점이 열릴 때 치세요", Color("ff8a3a"), 3.0)
		elif stage >= 2:
			hud.show_message("보스 방! 궁전 수문장 해문장·달문장 — 둘을 떼어 놓으세요", Color("ffd070"), 3.0)
		else:
			hud.show_message("보스 방! 하늘 덩굴 끝의 대박 괴물이 나타났다", Color("ff8090"), 3.0)
		return
	if reward.get("type", "") == "shop":
		_build_room("market")
		state = "shop"
		hud.show_message("도깨비 장터 — 엽전으로 물건을 살 수 있어요", Color("ff9060"), 2.0)
		get_tree().create_timer(0.8, false).timeout.connect(_open_shop)
		return
	var layouts: Array = RoomMap.FIGHT_LAYOUTS
	_build_room(layouts[randi() % layouts.size()])
	state = "fight"
	player.shield = 0
	if player.lv("water_veil") > 0:
		player.shield = 1 + int((player.lv("water_veil") - 1) / 2)   # Lv1·3·5 → 1·2·3번
	if elite_room:
		hud.show_message("엘리트 방! %s이(가) 길을 막는다 — 보상 2번" % ["가시박 왕", "뇌해태", "삼족오", "삼족오"][mini(stage, 4) - 1], Color("ffb070"), 2.5)
	else:
		hud.show_message("방 %d / %d — 보상: %s" % [room, MAX_ROOMS - 1, Icons.reward_name(reward)], Color.WHITE, 2.0)


func _spawn_wave(list: Array) -> void:
	list = list.duplicate()
	if wave == 0 and curse_on("more_enemies") and not room >= MAX_ROOMS:
		list.append_array([["slime", "slime"], ["s2_jol", "s2_jol"], ["s3_bul", "s3_bul"]][mini(stage, 3) - 1])   # 저주: 방마다 적 +2
	for kind in list:
		var pos := room_map.random_free_spot(player.position, 90.0, 230.0)
		if kind == "boss":
			pos = room_map.cell_center(Vector2i(4, 4))
		elif kind == "sun_gen":
			pos = room_map.cell_center(Vector2i(5, 3))
		elif kind == "moon_gen":
			pos = room_map.cell_center(Vector2i(3, 6))
		elif kind == "second_sun":
			pos = room_map.cell_center(Vector2i(5, 5))
		spawn_effect("spawn", pos, {})
		pending_spawns += 1
		# 0.6초 뒤에 진짜 등장 (그 동안 빨간 표시가 보임)
		get_tree().create_timer(0.6, false).timeout.connect(_finish_spawn.bind(kind, pos, room))


func _finish_spawn(kind: String, pos: Vector2, for_room: int) -> void:
	if for_room != room:   # 그 사이 방이 바뀌었으면 무시
		return
	pending_spawns -= 1
	if state != "fight":
		return
	spawn_enemy(kind, pos)


func spawn_enemy(kind: String, pos: Vector2) -> Enemy:
	var e := Enemy.new()
	e.setup(self, kind, room)
	e.position = clamp_to_arena(pos, 8)
	if curse_on("enemy_fast"):
		e.speed *= 1.2   # 저주: 적 속도 +20%
	entities.add_child(e)
	return e


func _room_cleared() -> void:
	_tick_curses()
	if room >= MAX_ROOMS:
		_open_boss_reward()
		return
	state = "room_reward"
	player.recall_shards()   # 남은 달 조각은 모두 돌아옴
	hud.show_message("방 클리어!", Color("ffe14d"), 1.5)
	# 영구 성장(꽃피는 가지) + 생명의 샘 강화: 방을 깨면 회복
	var regen := 4.0 * GameData.tree_level("bloom") + 8.0 * player.lv("spring_heal")
	if regen > 0.0:
		player.heal(regen)
		spawn_effect("text", player.position, {"text": "+%d" % int(regen), "color": Color("60e080")})
	get_tree().create_timer(0.6, false).timeout.connect(_drop_reward_orb)


# v0.6: 보상 구슬을 주인공 근처에 떨어뜨림 → 직접 가서 집어야 받음
func _drop_reward_orb() -> void:
	if state != "room_reward":
		return
	if room_reward.is_empty():
		_open_gates()
		return
	var orb := RewardOrb.new()
	orb.setup(self, room_map.random_free_spot(player.position, 40.0, 90.0), room_reward)
	add_entity(orb)
	hud.show_message("보상이 떨어졌다! 가서 집으세요", Color("ffe14d"), 1.5)


# 구슬에 닿으면 이 방에 걸려 있던 보상을 줌
func take_room_reward() -> void:
	if state != "room_reward":
		return
	var r := room_reward
	match r.get("type", ""):
		"elite":
			# 엘리트 보상: 원소 보상 2번 연달아 (가진 원소가 2개면 그 원소에서)
			for i in 2:
				mago_queue.append({"kind": "element", "el": pick_element()})
			state = "elite_reward"
			_mago_next()
			return
		"element":
			current_rewards = _with_drop_menu(_boon_cards(r["el"]))
			_open_reward("%s의 힘 — 하나를 고르세요" % GameData.ELEMENTS[r["el"]]["god"])
			return
		"heal":
			player.heal(40)
			hud.show_message("생명의 샘: 체력 40 회복", Color("60e080"))
		"coins":
			drop_coins(player.position + Vector2(10, -10), 25)
			hud.show_message("엽전 꾸러미!", Color("e8b83a"))
		"baksi":
			GameData.baksi += 1
			GameData.save_game()
			hud.show_message("박씨 한 알을 얻었다 (영구 성장)", Color("c8e070"))
	_open_gates()


# 뒤쪽 벽에 문(게이트)을 엶. 문마다 다음 방의 보상이 정해짐
func _open_gates() -> void:
	state = "gates"
	room_map.gates_open = true
	for gb in room_map.gate_blocks:
		if is_instance_valid(gb):
			gb.queue_free()
	var cells: Array = room_map.gate_cells.duplicate()
	var rewards := []
	if room == MAX_ROOMS - 1:
		rewards = [{"type": "boss"}]
		cells = [cells[0]]
	else:
		var els: Array = GameData.ELEMENTS.keys()
		els.shuffle()
		# 원소 문 편향: 원소 문의 절반은 이미 가진 원소에서 뽑음
		# (원소가 8개라 그냥 두면 원하는 원소가 잘 안 나와서 궁극기 조건을 채우기 어려움)
		# v0.16: 원소 개수 제한은 없어졌지만, 궁극기를 노리면 원소를 골라 집중하는 게 유리함
		var held := held_elements()
		var pick_el := func(i: int) -> String:
			if held.size() >= 1 and randf() < 0.5:
				return held[randi() % held.size()]
			return els[i % els.size()]
		rewards.append({"type": "element", "el": pick_el.call(0)})   # 하나는 꼭 원소
		# 엘리트 문: 2~4번 방을 깬 뒤 30%, 스테이지마다 한 번만
		var want_elite := OS.get_environment("ELITE") == "1"
		var elite_ok: bool = room >= 2 and room <= 4 and elite_stage != stage and not in_mago and (want_elite or randf() < ELITE_CHANCE)
		for i in range(1, cells.size()):
			var roll := randf()
			if elite_ok:
				rewards.append({"type": "elite"})
				elite_stage = stage
				elite_ok = false
			elif not shop_seen and room >= 2 and roll < 0.3:
				rewards.append({"type": "shop"})
				shop_seen = true
			elif roll < 0.6:
				rewards.append({"type": "element", "el": pick_el.call(i)})
			elif roll < 0.75:
				rewards.append({"type": "heal"})
			elif roll < 0.9:
				rewards.append({"type": "coins"})
			else:
				rewards.append({"type": "baksi"})
		rewards.shuffle()
	var spots := []
	for c in cells:
		spots.append(room_map.cell_center(c))
	# 마고할미 보상 "갈림길 하나 더": 방 안쪽에 문 하나를 더 세움
	if extra_gate_stage == stage and room < MAX_ROOMS - 1:
		rewards.append({"type": "element", "el": pick_element()})
		spots.append(room_map.random_free_spot(player.position, 50.0, 110.0))
	room_map.open_cells = cells.duplicate()
	for i in spots.size():
		var g := Gate.new()
		g.setup(self, spots[i], rewards[i])
		g.palace = room_map.theme != "s1" and i < cells.size()
		g.masked = curse_on("hide_gates")   # 저주: 문 위 보상 그림 숨김
		entities.add_child(g)
	hud.show_message("문이 열렸다! 원하는 보상의 문으로 들어가세요", Color("ffe14d"), 2.5)
	# 마고할미의 문양: 3번 방부터, 10% 확률로 문들 말고 하나 더 생김 (마고할미 방 안에서는 안 생김)
	var force := OS.get_environment("MAGO") == "1"
	var has_elite := rewards.any(func(r): return r.get("type", "") == "elite")
	if not in_mago and not has_elite and room >= MAGO_MIN_ROOM and room < MAX_ROOMS - 1 and (force or randf() < MAGO_CHANCE):
		var tile := MagoTile.new()
		tile.setup(self, room_map.random_free_spot(player.position, 40.0, 100.0), "tile")
		entities.add_child(tile)
		hud.show_message("바닥에 보랏빛 문양이 떠올랐다… (마고할미)", Color("d8b8ff"), 2.5)


func enter_gate(reward: Dictionary) -> void:
	if state == "hub" and reward.get("type", "") == "start":
		_climb_vine()
		return
	if state != "gates":
		return
	Sfx.play("pick", 0.0)
	_next_room(reward)


# ===== 보상 카드 =====
func _boon_card(id: String, add: int) -> Dictionary:
	var b: Dictionary = GameData.BOONS[id]
	var el: Dictionary = GameData.ELEMENTS[b["el"]]
	var cur := player.lv(id)
	var nxt := mini(cur + add, b["max"])
	var desc: String = b["desc"]
	if "%d" in desc:
		desc = desc % (b["per"] * nxt)
	# v0.16 능력치 미리보기: 이 카드를 고르면 치명타·범위·대시가 지금 → 고른 뒤 어떻게 되는지
	var pv := _stat_preview(id, nxt)
	if pv != "":
		desc += "\n" + pv
	var short_slot := {"attack": "평타", "q": "Q", "e": "E", "dash": "대시", "passive": "항상"}
	var title := "〔%s〕 %s Lv%d→%d" % [short_slot[b["slot"]], b["name"], cur, nxt]   # v0.16 카드 맨 앞에 칸 이름표
	return {"type": "boon", "id": id, "add": nxt - cur, "color": el["color"], "title": title,
		"desc": "[%s · %s]\n%s" % [el["name"], b["branch"], desc]}   # 칸 이름은 제목 앞 〔〕 에 있음


# v0.16 칸(평타·Q·E·대시)의 "핵심 스킬" = 그 칸의 원소를 정하는 스킬
#   평타: 평타에 원소를 묻히는 스킬 (Player.ATTACK_EL), Q·E·대시: 그 칸 스킬 전부
func is_core_boon(id: String) -> bool:
	var slot: String = GameData.BOONS[id]["slot"]
	if slot == "attack":
		return Player.ATTACK_EL.has(id)
	return slot in ["q", "e", "dash"]


# 이 칸을 이미 다른 원소의 핵심 스킬이 차지했는가?
func slot_taken_by_other(slot: String, el: String) -> bool:
	for id in player.boons.keys():
		var b: Dictionary = GameData.BOONS[id]
		if b["slot"] == slot and b["el"] != el and is_core_boon(id):
			return true
	return false


func _stat_preview(id: String, nxt: int) -> String:
	var after: Dictionary = player.boons.duplicate()
	after[id] = nxt
	var parts := []
	var c0: float = (Player.BASE_CRIT * 100.0) + GameData.bonus_sum(player.boons, "crit")
	var c1: float = (Player.BASE_CRIT * 100.0) + GameData.bonus_sum(after, "crit")
	if c1 != c0:
		parts.append("치명타 %d%%→%d%%" % [roundi(c0), roundi(c1)])
	var r0 := GameData.bonus_sum(player.boons, "range")
	var r1 := GameData.bonus_sum(after, "range")
	if r1 != r0:
		if GameData.WEAPONS[GameData.weapon]["combo"][0]["shape"] == "arrow":
			parts.append("화살 %d발→%d발" % [GameData.arrow_count(r0), GameData.arrow_count(r1)])
		else:
			parts.append("평타 범위 +%d%%→+%d%%" % [roundi(r0), roundi(r1)])
	var d0 := GameData.bonus_sum(player.boons, "dash_dist")
	var d1 := GameData.bonus_sum(after, "dash_dist")
	if d1 != d0:
		parts.append("대시 거리 +%d%%→+%d%%" % [roundi(d0), roundi(d1)])
	var n0: int = player.dash_max()
	var n1: int = n0 + GameData.dash_count_bonus(after) - GameData.dash_count_bonus(player.boons)
	if n1 != n0:
		parts.append("대시 %d번→%d번" % [n0, n1])
	var ar0 := GameData.bonus_sum(player.boons, "e_return")
	var ar1 := GameData.bonus_sum(after, "e_return")
	if ar1 != ar0:
		parts.append("달 조각 자동 복귀 %s→%s" % [Player.return_text(ar0), Player.return_text(ar1)])
	return " · ".join(parts)


func _boon_cards(el: String) -> Array:
	# v0.16 같은 칸 겹침 줄이기 (사용자 결정): 칸을 이미 다른 원소가 차지했으면
	#   그 칸의 핵심 스킬 카드는 안 나오고, 보조 강화 카드는 30% 무게로만 나옴. "항상" 칸은 상관없음
	var weights := {}
	for id in GameData.BOONS.keys():
		var b: Dictionary = GameData.BOONS[id]
		if b["el"] != el or player.lv(id) >= b["max"]:
			continue
		var w := 1.0
		if player.lv(id) == 0 and b["slot"] != "passive" and slot_taken_by_other(b["slot"], el):
			if is_core_boon(id):
				continue
			w = 0.3
		weights[id] = w
	# 무게를 반영해 섞기: 무게가 클수록 앞에 올 확률이 큼
	var pool: Array = weights.keys()
	var order := {}
	for id in pool:
		order[id] = pow(randf(), 1.0 / weights[id])
	pool.sort_custom(func(a, b): return order[a] > order[b])
	var cards := []
	# v0.8: 50% 확률로 한 장은 "내가 가진 이 원소의 가장 높은 레벨 스킬" (Lv5 두 개를 스테이지 3~4쯤 채우도록)
	var best_id := ""
	for id in pool:
		if player.lv(id) > 0 and (best_id == "" or player.lv(id) > player.lv(best_id)):
			best_id = id
	if best_id != "" and randf() < 0.5:
		pool.erase(best_id)
		pool.push_front(best_id)
	for id in pool.slice(0, 3):
		cards.append(_boon_card(id, 1))
	# 궁극기: 서로 다른 원소 스킬 두 개가 Lv5면 한 칸이 궁극기로 바뀜
	var key := player.ult_ready_key()
	if player.ult == "" and key != "" and el in key.split("+") and stage >= GameData.ULT_MIN_STAGE:
		var u: Dictionary = GameData.ULTIMATES[key]
		var card := {"type": "ult", "id": key, "color": u["color"], "title": "궁극기 [R] " + u["name"], "desc": u["desc"]}
		if cards.size() >= 3:
			cards[2] = card
		else:
			cards.append(card)
	elif player.ult != "" and el in player.ult.split("+") and player.ult_level < 5 and randf() < 0.4:
		var u2: Dictionary = GameData.ULTIMATES[player.ult]
		var up := {"type": "ult_up", "id": player.ult, "color": u2["color"], "title": "%s 강화 Lv%d→%d" % [u2["name"], player.ult_level, player.ult_level + 1], "desc": "궁극기 피해 +30%\n쿨타임 -10%"}
		if cards.size() >= 3:
			cards[2] = up
		else:
			cards.append(up)
	if cards.is_empty():
		cards.append({"type": "heal", "color": Color("60e080"), "title": "생명의 샘", "desc": "모든 스킬이 최대!\n체력 40 회복"})
	return cards


func _open_reward(title: String) -> void:
	if state == "dead":
		return
	get_tree().paused = true   # 고르는 동안 게임 멈춤
	hitstop_end_ms = 0
	Engine.time_scale = GameData.base_time_scale
	hud.show_rewards(title, current_rewards)


# 원소 하나 고르기: 절반은 이미 가진 원소에서 (가진 게 없으면 아무 원소)
func pick_element() -> String:
	var held := held_elements()
	if held.size() > 0 and randf() < 0.5:
		return held[randi() % held.size()]
	var all: Array = GameData.ELEMENTS.keys()
	return all[randi() % all.size()]


# 지금 가진 원소들 (스킬이 하나라도 있는 원소)
func held_elements() -> Array:
	var els := []
	for id in player.boons.keys():
		var el: String = GameData.BOONS[id]["el"]
		if not el in els:
			els.append(el)
	return els


func choose_reward(index: int) -> void:
	var r: Dictionary = current_rewards[index]
	# v0.16: 원소 개수 제한 없음. 대신 원소를 2개 이상 가졌으면 보상 화면에 "원소 버리기" 카드가 있어서
	#   원하면 스스로 원소를 버릴 수 있음 (사용자: 버리기도 사용자 자유). 버리면 그 원소 스킬은 모두 사라짐
	if r["type"] == "drop_menu":
		_open_drop_warning({}, r["back"])
		return
	if r["type"] == "drop" and r["pending"].is_empty():
		_drop_element(r["el"])
		current_rewards = r["back"].filter(func(c): return c["type"] != "drop_menu")
		if held_elements().size() >= 2:
			current_rewards.append(_drop_menu_card(current_rewards))
		hud.show_rewards(drop_back_title, current_rewards)
		return
	if r["type"] == "drop":
		_drop_element(r["el"])
		r = r["pending"]
	if r["type"] == "drop_cancel":
		current_rewards = r["back"]
		hud.show_rewards(drop_back_title, current_rewards)
		return
	if r["type"] == "mago":
		_apply_mago(r)
	if r["type"] == "shop_item":
		if coins < r["price"]:
			hud.show_message("엽전이 모자라요", Color("ff8080"))
			return
		coins -= r["price"]
	Sfx.play("pick", 0.0)
	_apply_reward(r)
	hud.hide_rewards()
	get_tree().paused = false
	match state:
		"start":
			var els: Array = GameData.ELEMENTS.keys()
			_next_room({"type": "element", "el": els[randi() % els.size()]})
		"room_reward", "shop":
			_open_gates()
		"mago", "elite_reward":
			_mago_next()
		"boss_reward":
			if stage < MAX_STAGE:
				_next_stage()
			else:
				_victory()


func _apply_reward(r: Dictionary) -> void:
	match r["type"]:
		"boon":
			player.boons[r["id"]] = player.lv(r["id"]) + r["add"]
			if r["id"] == "water_veil":
				player.shield = 1 + int((player.lv("water_veil") - 1) / 2)
			var key := player.ult_ready_key()
			if player.ult == "" and key != "" and stage >= GameData.ULT_MIN_STAGE:
				hud.show_message("궁극기 조건 달성! 다음 %s 보상에 궁극기가 나와요" % " / ".join(Array(key.split("+")).map(func(e): return GameData.ELEMENTS[e]["god"])), Color("ffe14d"), 3.0)
		"ult":
			player.ult = r["id"]
			player.ult_level = 1
			hud.show_message("궁극기 해금! [R] " + GameData.ULTIMATES[r["id"]]["name"], GameData.ULTIMATES[r["id"]]["color"], 3.0)
		"ult_up":
			player.ult_level += 1
			check_ult_evolve()
		"heal":
			player.heal(40)
		"shop_item":
			_apply_reward(r["item"])
		"life":
			player.lives += 1
		"baksi2":
			GameData.baksi += 2
			GameData.save_game()
		"shard":
			GameData.relic_shards += 1
			GameData.save_game()
		"leave":
			pass
		"skip":
			add_coins(15)
		"bless_hp":
			player.max_hp += 15.0
			player.heal(30.0)
		"bless_power":
			player.power += 0.08


# ===== 원소 버리기 경고 (v0.16 부터는 안 씀: 원소 개수 제한이 없어짐. 나중을 위해 남겨 둠) =====
var drop_back_title := ""


# 해달 가르기(불+얼음)를 Lv5까지 올린 채 스테이지 5에 오면 일월합벽으로 진화
func check_ult_evolve() -> void:
	if player.ult == "fire+ice" and player.ult_level >= 5 and stage >= 5:
		player.ult = "eclipse"
		hud.show_message("궁극기 진화! 일월합벽", GameData.ULTIMATES["eclipse"]["color"], 3.5)


func _with_drop_menu(cards: Array) -> Array:
	if held_elements().size() >= 2:
		cards.append(_drop_menu_card(cards))
	return cards


# 보상 화면 끝에 붙는 "원소 버리기" 카드 (누르면 버릴 원소 목록)
func _drop_menu_card(back: Array) -> Dictionary:
	return {"type": "drop_menu", "back": back, "color": Color("807080"),
		"title": "원소 버리기…", "desc": "가진 원소 하나를 버려\n원하는 원소에 집중하기\n(그 원소 스킬은 모두 사라짐)"}


func _open_drop_warning(pending: Dictionary, back_cards: Array = []) -> void:
	var back := current_rewards if back_cards.is_empty() else back_cards
	drop_back_title = hud.reward_title.text
	var new_el: String = GameData.BOONS[pending["id"]]["el"] if pending.has("id") else ""
	var cards := []
	for el in held_elements():
		var e: Dictionary = GameData.ELEMENTS[el]
		var lost := []
		for id in player.boons.keys():
			if GameData.BOONS[id]["el"] == el:
				lost.append("%s Lv%d" % [GameData.BOONS[id]["name"], player.boons[id]])
		var locked: bool = player.ult != "" and el in player.ult.split("+")
		if locked:
			cards.append({"type": "drop_cancel", "back": back, "color": Color(0.45, 0.45, 0.5),
				"title": "%s 버릴 수 없음" % e["god"], "desc": "궁극기에 쓰는 원소라\n버릴 수 없어요\n(누르면 돌아가기)"})
		else:
			cards.append({"type": "drop", "el": el, "pending": pending, "back": back, "color": e["color"],
				"title": "⚠ %s 버리기" % e["god"], "desc": "잃는 스킬:\n" + "\n".join(lost)})
	if new_el != "":
		cards.append({"type": "skip", "color": Color("e8b83a"),
			"title": "이번 보상 포기", "desc": "원소를 지키고\n대신 엽전 15닢"})
	cards.append({"type": "drop_cancel", "back": back, "color": Color("909090"),
		"title": "취소", "desc": "다른 카드 고르기"})
	current_rewards = cards
	if new_el == "":
		hud.show_rewards("어느 원소를 버릴까요? (궁극기를 노린다면 집중!)", cards)
	else:
		hud.show_rewards("%s의 힘을 받으려면 하나를 버려야 해요" % GameData.ELEMENTS[new_el]["god"], cards)


func _drop_element(el: String) -> void:
	for id in player.boons.keys():
		if GameData.BOONS[id]["el"] == el:
			player.boons.erase(id)
	if player.lv("water_veil") == 0:
		player.shield = 0
	hud.show_message("%s의 힘을 버렸다" % GameData.ELEMENTS[el]["god"], GameData.ELEMENTS[el]["color"], 2.0)


# ===== 도깨비 장터 (엽전으로 사기) =====
func _open_shop() -> void:
	if state != "shop":
		return
	var shop_el := pick_element()   # 절반은 가진 원소
	var boon_pool := []
	for id in GameData.BOONS.keys():
		if GameData.BOONS[id]["el"] == shop_el and player.lv(id) < 5:
			boon_pool.append(id)
	var items := [{"type": "shop_item", "price": 20, "item": {"type": "heal"}, "color": Color("60e080"),
		"title": "회복 약주 · 엽전 20", "desc": "체력 40 회복"}]
	if boon_pool.size() > 0:
		var card := _boon_card(boon_pool[randi() % boon_pool.size()], 1)
		items.append({"type": "shop_item", "price": 35, "item": card, "color": card["color"],
			"title": card["title"] + " · 엽전 35", "desc": card["desc"]})
	items.append({"type": "leave", "color": Color("909090"), "title": "그냥 나가기", "desc": "아무것도 사지 않음\n(엽전 %d닢 보유)" % coins})
	current_rewards = items
	_open_reward("도깨비 장터 — 엽전 %d닢" % coins)


# ===== 보스 보상 (목숨 +1 은 여기서만 고를 수 있음) =====
func _open_boss_reward() -> void:
	state = "boss_reward"
	_clear_room_enemies_only()
	current_rewards = [
		{"type": "life", "color": Color("ffb0c8"), "title": "삼승할망의 실타래", "desc": "목숨 +1\n(다음 단계에서 쓰러지면 한 번 일어남)"},
		{"type": "baksi2", "color": Color("c8e070"), "title": "박씨 두 알", "desc": "박씨 +2\n(영구 성장)"},
		{"type": "shard", "color": Color("ffd25a"), "title": "신물 조각 하나 더", "desc": "신물 조각 +1\n(무기 해금 재료)"},
	]
	get_tree().create_timer(1.2, false).timeout.connect(_open_reward.bind("보스를 쓰러뜨렸다! 보상을 하나 고르세요"))


func _clear_room_enemies_only() -> void:
	for e in get_tree().get_nodes_in_group("enemies"):
		e.remove_from_group("enemies")
		e.queue_free()


# ===== 죽음 / 부활 / 승리 =====
func on_player_dead() -> void:
	# 목숨이 남아 있으면 잠깐 쓰러졌다가 다시 일어남
	if player.lives > 0:
		player.lives -= 1
		hud.show_message("삼승할망의 실이 당신을 붙잡았다! (남은 목숨 %d)" % player.lives, Color("ffd0e0"), 2.5)
		get_tree().create_timer(0.8, false).timeout.connect(player.use_life)
		return
	state = "dead"
	GameData.deaths += 1
	GameData.best_room = maxi(GameData.best_room, room)
	var earned := GameData.bm_reward_run_end(room - 1, false, coins)
	var extra := ""
	if room >= MAX_ROOMS:    # 보스까지 갔으면 박씨 1개는 줌
		GameData.baksi += 1
		GameData.save_game()
		extra = " · 박씨 +1"
	hud.show_end("쓰러졌다...\n방 %d 도달 · 영혼석 +%d%s" % [room, earned, extra], not revive_used)


func revive() -> void:
	if revive_used:
		return
	if GameData.bm_try_ad_revive():
		revive_used = true
		player.use_life()
		player.hp = player.max_hp * 0.5
		state = "fight"
		hud.hide_end()
		hud.show_message("부활!", Color("ffe14d"))


# v0.12: 1장 보스를 잡으면 다음 장으로 (방 번호는 다시 1부터)
func _next_stage() -> void:
	GameData.boss_kills += 1
	if not stage in GameData.stage_bosses:
		GameData.stage_bosses.append(stage)
	GameData.relic_shards += 1   # 보스마다 신물 조각 1개
	GameData.save_game()
	stage += 1
	room = 0
	shop_seen = false
	check_ult_evolve()
	_next_room({"type": "element", "el": pick_element()})
	hud.show_message("%d장 — %s" % [stage, STAGE_NAMES.get(stage, "")], Color("f2e060"), 3.5)
	shake(3.0)


func _victory() -> void:
	state = "victory"
	GameData.boss_kills += 1
	if not stage in GameData.stage_bosses:
		GameData.stage_bosses.append(stage)
	GameData.best_room = maxi(GameData.best_room, MAX_ROOMS)
	var earned := GameData.bm_reward_run_end(room, true, coins)
	# 단계 클리어 보상: 박씨(영구 성장) 3개 + 신물 조각(무기 해금) 1개
	GameData.baksi += 3
	GameData.relic_shards += 1
	GameData.save_game()
	hud.show_end("승리! %d장 %s의 수문장을 쓰러뜨렸다\n" % [stage, STAGE_NAMES.get(stage, "")] + "영혼석 +%d (남은 엽전 포함) · 박씨 +3 · 신물 조각 +1" % earned, false)


# ===== 다른 스크립트가 부르는 도우미 함수들 =====
# 바닥 좌표 → 화면 좌표
func to_screen(p: Vector2) -> Vector2:
	return iso * p


# 화면에서의 방향(키보드 위/아래/좌/우) → 바닥 좌표의 방향
func screen_dir_to_floor(v: Vector2) -> Vector2:
	return counter.basis_xform(v)


# 바닥 좌표의 방향 → 화면에서의 방향 (그림 좌우 반전 판단용)
func floor_dir_to_screen(v: Vector2) -> Vector2:
	return iso.basis_xform(v)

func clamp_to_arena(pos: Vector2, margin: float) -> Vector2:
	return Vector2(
		clamp(pos.x, ARENA.position.x + margin, ARENA.end.x - margin),
		clamp(pos.y, ARENA.position.y + margin, ARENA.end.y - margin))


func add_entity(node: Node2D) -> void:
	entities.add_child(node)


func add_effect_node(node: Node2D) -> void:
	effects.add_child(node)


func spawn_effect(kind: String, pos: Vector2, data: Dictionary) -> void:
	var fx := Effect.new()
	fx.setup(kind, pos, data)
	effects.add_child(fx)


func shake(amount: float) -> void:
	shake_amount = max(shake_amount, amount)


# 히트스톱: 세게 때린 순간 게임을 아주 잠깐(0.05~0.1초) 거의 멈춤 → "퍽!" 하는 손맛
func zoom_punch(amount: float) -> void:
	zoom_extra = maxf(zoom_extra, amount)


# 잠깐 느리게 (실제 시간 기준)
func slowmo(seconds: float, scale: float) -> void:
	slowmo_scale = scale
	Engine.time_scale = scale * GameData.base_time_scale
	slowmo_end_ms = Time.get_ticks_msec() + int(seconds * 1000)


func hitstop(seconds: float) -> void:
	Engine.time_scale = 0.05 * GameData.base_time_scale
	var end_ms := Time.get_ticks_msec() + int(seconds * 1000)
	hitstop_end_ms = max(hitstop_end_ms, end_ms)


# 과부하 반응: 주변 적에게 폭발 피해 (원소 없는 피해라 또 반응하지 않음)
func overload_explosion(pos: Vector2, source) -> void:
	spawn_effect("burst", pos, {"radius": 28.0, "color": Color("ffb040")})
	shake(3.0)
	Sfx.play("boom")
	hitstop(0.05)
	for e in get_tree().get_nodes_in_group("enemies"):
		if e != source and pos.distance_to(e.position) < 28.0 + e.radius:
			e.take_hit(20.0 * player.power, "", (e.position - pos).normalized() * 120.0)
	# 폭발 중심의 적도 추가 피해
	if is_instance_valid(source):
		source.call_deferred("take_hit", 20.0 * player.power, "", Vector2.ZERO)


func on_enemy_killed(enemy) -> void:
	# 보스가 쓰러지면 남은 졸개도 함께 사라짐
	Sfx.play("kill")
	GameData.total_kills += 1
	# 방의 마지막 적: 슬로모션 + 확대 (웨이브가 더 남았으면 안 함)
	if not enemy.kind in Enemy.BOSS_KINDS and state == "fight" and pending_spawns == 0 and wave >= room_waves().size() \
			and get_tree().get_nodes_in_group("enemies").is_empty():
		slowmo(0.45, 0.25)
		zoom_punch(0.12)
		shake(4.0)
	# 대박 괴물은 반쪽 둘을 모두 쓰러뜨려야 끝 (마지막 반쪽이 쓰러지면 남은 졸개도 사라짐)
	if enemy.kind in Enemy.BOSS_KINDS and get_boss() == null:
		shake(6.0)
		hitstop(0.3)
		for e in get_tree().get_nodes_in_group("enemies"):
			if e != enemy:
				e.die()
	elif enemy.kind in ["sun_gen", "moon_gen"]:
		shake(5.0)
		for b in get_bosses():
			if b != enemy:
				b.enrage()
		hud.show_message("%s이 쓰러졌다! %s이 분노한다!" % ["해문장" if enemy.kind == "sun_gen" else "달문장", "달문장" if enemy.kind == "sun_gen" else "해문장"], Color("ffb070"), 2.0)
	elif enemy.kind in Enemy.BOSS_KINDS:
		shake(4.0)
		hud.show_message("반쪽 하나를 쓰러뜨렸다! 나머지 하나!", Color("ffb070"), 1.5)



func get_boss():
	for e in get_tree().get_nodes_in_group("enemies"):
		if e.kind in Enemy.BOSS_KINDS:
			return e
	return null


# 보스 체력바용: 살아 있는 보스(쪼개진 뒤엔 반쪽 둘)
func get_bosses() -> Array:
	return get_tree().get_nodes_in_group("enemies").filter(func(e): return e.kind in Enemy.BOSS_KINDS)


func _clear_room() -> void:
	for child in entities.get_children():
		if child != player:
			child.queue_free()
	for child in effects.get_children():
		child.queue_free()
	for e in get_tree().get_nodes_in_group("enemies"):
		e.remove_from_group("enemies")
	for b in get_tree().get_nodes_in_group("breakables"):
		b.remove_from_group("breakables")


# ===== 엽전 (한 판 안에서 쓰는 돈) =====
func drop_coins(pos: Vector2, amount: int) -> void:
	var left := amount
	while left > 0:
		var v := 1 if left < 8 else 3      # 많으면 큰 엽전(3닢)으로 나눠서
		var c := Pickup.new()
		c.setup(self, pos, v)
		entities.add_child(c)
		left -= v


func add_coins(v: int) -> void:
	if curse_on("no_coins"):
		spawn_effect("text", player.position, {"text": "저주: 엽전 없음", "color": Color("b090d0")})
		return
	v = int(ceil(v * (1.0 + 0.1 * player.lv("ripe_fruit"))))   # 탐스러운 열매
	coins += v
	Sfx.play("pick", 0.0)
	spawn_effect("text", player.position, {"text": "+%d" % v, "color": Color("e8b83a"), "lift": 10.0})


# ===== v0.9 마고할미 방 =====
func curse_on(id: String) -> bool:
	return curses.has(id)


# 싸움 방을 하나 깰 때마다 저주의 남은 방 수가 1씩 줄어듦
func _tick_curses() -> void:
	for id in curses.keys():
		if curses[id] > 0:
			curses[id] -= 1
			if curses[id] == 0:
				curses.erase(id)
				hud.show_message("저주가 풀렸다: " + MagoData.CURSES[id]["name"], Color("d8b8ff"), 2.0)


# 문양을 밟으면: 몬스터 없는 좁은 방 → 마고할미가 선택지를 내밈
func enter_mago() -> void:
	if state != "gates":
		return
	in_mago = true
	state = "mago"
	_build_room("mago")
	var halmi := MagoTile.new()
	halmi.setup(self, room_map.cell_center(room_map.market_cell), "halmi")
	entities.add_child(halmi)
	hud.show_message("마고할미: \"달콤한 것엔 늘 값이 따르지…\"", Color("d8b8ff"), 2.5)
	get_tree().create_timer(1.0, false).timeout.connect(_open_mago_cards)


func _open_mago_cards() -> void:
	if state != "mago":
		return
	var upgradable := 0
	for id in player.boons.keys():
		if player.lv(id) < GameData.BOONS[id]["max"]:
			upgradable += 1
	var opts := MagoData.make_options(randi_range(2, 3), upgradable >= 2)
	var cards := []
	for o in opts:
		var rw: Dictionary = MagoData.REWARDS[o["reward"]]
		cards.append({"type": "mago", "reward": o["reward"], "curse": o["curse"], "color": Color("9a6ad0"),
			"title": rw["name"],
			"desc": "보상: %s\n저주: %s" % [rw["desc"], MagoData.curse_text(o["curse"])]})
	cards.append({"type": "leave", "color": Color("909090"), "title": "거절하고 나가기", "desc": "아무것도 받지 않음"})
	current_rewards = cards
	_open_reward("마고할미 — 보상과 저주는 한 쌍이란다")


# 고른 선택지의 보상과 저주를 적용
func _apply_mago(r: Dictionary) -> void:
	var cid: String = r["curse"]
	var rooms: int = MagoData.CURSES[cid]["rooms"]
	curses[cid] = rooms
	if cid == "maxhp_down":
		player.max_hp = maxf(player.max_hp - 20.0, 20.0)
		player.hp = minf(player.hp, player.max_hp)
	match r["reward"]:
		"element2":
			for i in 2:
				mago_queue.append({"kind": "element", "el": pick_element()})
		"bless2":
			mago_queue.append({"kind": "bless"})
			mago_queue.append({"kind": "bless"})
		"skill_up2":
			var ids := []
			for id in player.boons.keys():
				if player.lv(id) < GameData.BOONS[id]["max"]:
					ids.append(id)
			ids.shuffle()
			var names := []
			for id in ids.slice(0, 2):
				player.boons[id] = player.lv(id) + 1
				names.append("%s Lv%d" % [GameData.BOONS[id]["name"], player.boons[id]])
			hud.show_message("강화: " + ", ".join(names), Color("d8b8ff"), 2.5)
		"coins":
			coins += 200
			GameData.baksi += 1
			GameData.save_game()
		"maxhp":
			player.max_hp += 30.0
			player.hp += 30.0
		"dash_plus":
			player.max_dash += 1
			player.dash_charges = player.dash_max()
		"shard":
			GameData.relic_shards += 1
			GameData.save_game()
		"extra_gate":
			extra_gate_stage = stage
	hud.show_message("저주를 받았다: " + MagoData.curse_text(cid), Color("b090d0"), 2.5)


# 마고할미 보상으로 남은 고르기(원소·축복)가 있으면 이어서, 없으면 문을 엶
func _mago_next() -> void:
	if mago_queue.is_empty():
		_open_gates()
		return
	var q: Dictionary = mago_queue.pop_front()
	if q["kind"] == "element":
		current_rewards = _with_drop_menu(_boon_cards(q["el"]))
		_open_reward("%s의 힘 — 하나를 고르세요 (마고할미)" % GameData.ELEMENTS[q["el"]]["god"])
	else:
		current_rewards = [
			{"type": "bless_hp", "color": Color("ffb0c8"), "title": "삼승할망의 축복", "desc": "최대 체력 +15\n체력 30 회복"},
			{"type": "bless_power", "color": Color("ffd25a"), "title": "꽃감관의 축복", "desc": "공격력 +8%"},
		]
		_open_reward("축복 — 하나를 고르세요 (마고할미)")
