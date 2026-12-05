# main.gd
# ---------------------------------------------------------------
# 게임 전체의 진행을 맡는 "관리자" 입니다. (main.tscn 의 맨 위 노드)
# 한 판(런)의 흐름:
#   1. 시작 원소 하나 고르기
#   2. 방 1~4: 적 웨이브를 모두 쓰러뜨리면 → 보상 3개 중 하나 고르기
#   3. 방 5: 보스 → 이기면 승리
#   4. 죽으면 게임오버 (광고 부활 BM 스텁 / 다시 하기)
# ---------------------------------------------------------------
extends Node2D

const ARENA := Rect2(0, 0, 420, 420)     # 싸우는 공간 (게임 속 "바닥 좌표", 정사각형)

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
const CAMERA_ZOOM := 1.0                  # v0.4: 화면 640x360 + 48픽셀 주인공이라 확대 안 함
const MAX_ROOMS := 5

# 방마다 나오는 웨이브 목록. 웨이브 하나 = 등장하는 적 종류 목록
const ROOM_WAVES := [
	[["slime", "slime", "slime"], ["slime", "slime", "archer"]],
	[["slime", "slime", "archer", "archer"], ["brute", "slime", "slime"]],
	[["brute", "archer", "archer", "slime"], ["brute", "brute", "slime", "slime", "archer"]],
	[["archer", "archer", "archer", "brute"], ["brute", "brute", "slime", "slime", "slime", "archer"]],
	[["boss"]],
]

var player: Player
var hud: Hud
var arena: Arena
var entities: Node2D     # 주인공, 적, 탄을 담는 상자
var effects: Node2D      # 효과를 담는 상자
var room := 0
var wave := 0
var state := "start"     # hub(준비 화면) / fight / reward / dead / victory
var pending_spawns := 0  # 곧 나타날 예정인 적 수
var current_rewards: Array = []
var revive_used := false
var shake_amount := 0.0
var camera: Camera2D
var hitstop_end_ms := 0   # 히트스톱이 끝나는 시각 (밀리초)


func _ready() -> void:
	randomize()
	world = Node2D.new()
	world.transform = iso
	add_child(world)

	arena = Arena.new()
	arena.rect = ARENA
	arena.main = self
	arena.z_index = -100
	world.add_child(arena)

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
	# 카메라가 경기장(마름모) 바깥으로 너무 나가지 않게 제한
	camera.limit_left = int(to_screen(Vector2(ARENA.position.x, ARENA.end.y)).x - 30)
	camera.limit_right = int(to_screen(Vector2(ARENA.end.x, ARENA.position.y)).x + 30)
	camera.limit_top = int(to_screen(ARENA.position).y - 60)
	camera.limit_bottom = int(to_screen(ARENA.end).y + 40)
	add_child(camera)
	camera.make_current()

	hud = Hud.new()
	hud.main = self
	add_child(hud)
	add_child(TouchControls.new())

	open_hub()


# ===== 준비 화면 (박씨 나무 / 장식 상점 / 무기) =====
func open_hub() -> void:
	get_tree().paused = false
	_clear_room()
	hud.hide_end()
	hud.hide_rewards()
	state = "hub"
	player.reset_stats()
	player.position = ARENA.get_center()
	camera.position = to_screen(player.position)
	camera.reset_smoothing()
	hud.show_hub()


# ===== 한 판 시작 =====
func start_run() -> void:
	get_tree().paused = false
	_clear_room()
	hud.hide_end()
	hud.hide_hub()
	player.reset_stats()
	player.position = ARENA.get_center()
	camera.position = to_screen(player.position)
	camera.reset_smoothing()
	room = 0
	revive_used = false
	state = "reward"
	# 첫 보상 = 시작 원소 고르기
	current_rewards = []
	for el in GameData.ELEMENTS.keys():
		current_rewards.append(_element_reward(el))
	_open_reward("일식 : ECLIPSE — 시작 원소를 고르세요")


func _process(delta: float) -> void:
	# 히트스톱 끝났으면 원래 속도로
	if hitstop_end_ms > 0 and Time.get_ticks_msec() >= hitstop_end_ms:
		hitstop_end_ms = 0
		Engine.time_scale = GameData.base_time_scale
	# 카메라가 주인공을 따라감
	camera.position = to_screen(player.position)
	# 화면 흔들림 (카메라를 살짝살짝 움직임)
	if shake_amount > 0.0:
		shake_amount = max(shake_amount - 20.0 * delta / Engine.time_scale, 0.0)
		camera.offset = Vector2(randf_range(-1, 1), randf_range(-1, 1)) * shake_amount
	else:
		camera.offset = Vector2.ZERO

	if state == "fight" and pending_spawns == 0 and get_tree().get_nodes_in_group("enemies").is_empty():
		if wave < ROOM_WAVES[room - 1].size():
			_spawn_wave(ROOM_WAVES[room - 1][wave])
			wave += 1
		else:
			_room_cleared()


# ===== 방 진행 =====
func _next_room() -> void:
	room += 1
	wave = 0
	_clear_room()
	arena.room = room
	arena.tile_seed = randi()
	arena.door_open = false
	player.position = ARENA.end - Vector2(50, 50)   # 화면 아래쪽 구석에서 시작
	player.shield = player.bless_level("moon")      # 달빛 보호막은 방마다 다시 채움
	camera.position = to_screen(player.position)
	camera.reset_smoothing()
	state = "fight"
	if room == MAX_ROOMS:
		hud.show_message("보스 방! 심연의 문지기가 나타났다", Color("ff8090"), 3.0)
	else:
		hud.show_message("방 %d" % room, Color.WHITE, 1.5)


func _spawn_wave(list: Array) -> void:
	for kind in list:
		var pos := Vector2.ZERO
		# 주인공과 너무 가깝지 않은 곳을 고름
		for tries in 20:
			pos = Vector2(randf_range(ARENA.position.x + 20, ARENA.end.x - 20), randf_range(ARENA.position.y + 20, ARENA.end.y - 20))
			var dist := pos.distance_to(player.position)
			if dist > 90.0 and dist < 230.0:   # 너무 가깝지도, 화면 밖으로 너무 멀지도 않게
				break
		if kind == "boss":
			pos = ARENA.position + Vector2(110, 110)   # 화면 위쪽 안쪽
		spawn_effect("spawn", pos, {})
		pending_spawns += 1
		# 0.6초 뒤에 진짜 등장 (그 동안 빨간 표시가 보임)
		get_tree().create_timer(0.6, false).timeout.connect(_finish_spawn.bind(kind, pos))


func _finish_spawn(kind: String, pos: Vector2) -> void:
	pending_spawns -= 1
	if state != "fight":
		return
	spawn_enemy(kind, pos)


func spawn_enemy(kind: String, pos: Vector2) -> Enemy:
	var e := Enemy.new()
	e.setup(self, kind, room)
	e.position = clamp_to_arena(pos, 8)
	entities.add_child(e)
	return e


func _room_cleared() -> void:
	state = "reward"
	arena.door_open = true
	if room >= MAX_ROOMS:
		_victory()
		return
	hud.show_message("방 클리어!", Color("ffe14d"), 1.5)
	# 영구 성장(꽃피는 가지) + 삼승할망 축복: 방을 깨면 회복
	var regen := 4.0 * GameData.tree_level("bloom") + 8.0 * player.bless_level("samseung")
	if regen > 0.0:
		player.heal(regen)
		spawn_effect("text", player.position, {"text": "+%d" % int(regen), "color": Color("60e080")})
	current_rewards = _make_rewards()
	# 1초 쉬었다가 보상 창
	get_tree().create_timer(1.0, false).timeout.connect(_open_reward.bind("보상을 하나 고르세요"))


# ===== 보상 =====
func _blessing_reward(id: String) -> Dictionary:
	var b: Dictionary = GameData.BLESSINGS[id]
	var lv: int = player.bless_level(id) + 1
	var title := "%s의 축복 — %s" % [b["god"], b["name"]]
	if lv > 1:
		title += " Lv%d" % lv
	return {"type": "blessing", "id": id, "color": b["color"], "title": title,
		"desc": b["desc"] % (b["per_level"] * lv)}


func _element_reward(el: String) -> Dictionary:
	var info: Dictionary = GameData.ELEMENTS[el]
	return {"type": "element", "id": el, "color": info["color"],
		"title": "%s 원소 — %s" % [info["name"], info["skill"]], "desc": info["desc"]}


func _make_rewards() -> Array:
	var pool := []
	# 원소 칸이 비어 있으면 새 원소 후보 추가
	if player.slots.size() < 2:
		for el in GameData.ELEMENTS.keys():
			if not el in player.slots:
				var r := _element_reward(el)
				var other: String = player.slots[0] if player.slots.size() > 0 else ""
				if other != "":
					var combo: Dictionary = GameData.COMBOS[GameData.combo_key(other, el)]
					r["desc"] += "\n\n★조합 해금: " + combo["name"]
				pool.append(r)
	# 가진 원소 강화
	for el in player.slots:
		var info: Dictionary = GameData.ELEMENTS[el]
		pool.append({"type": "upgrade", "id": el, "color": info["color"],
			"title": "%s 강화 (Lv%d→%d)" % [info["skill"], player.levels[el], player.levels[el] + 1],
			"desc": "피해량 +30%\n범위/튕김 수 증가"})
	# 신의 축복 (항상 전부 후보에 들어감)
	for id in GameData.BLESSINGS.keys():
		pool.append(_blessing_reward(id))
	pool.append({"type": "heal", "color": Color("60e080"), "title": "생명의 샘", "desc": "체력 40 회복"})
	pool.append({"type": "maxhp", "color": Color("e06080"), "title": "단단한 심장", "desc": "최대 체력 +20\n(그만큼 회복)"})
	pool.append({"type": "power", "color": Color("c0c0ff"), "title": "날카로운 칼날", "desc": "모든 공격력 +15%"})

	pool.shuffle()
	var picks := pool.slice(0, 3)
	# 선택의 무게: 가끔 한 칸이 "목숨 +1" 로 바뀜 → 원소·축복을 포기하고 목숨을 챙길지 고민
	if randf() < 0.4:
		picks[2] = {"type": "life", "color": Color("ffd0e0"), "title": "삼승할망의 실타래",
			"desc": "목숨 +1\n(쓰러지면 한 번 다시 일어남)\n\n대신 다른 보상은 포기"}
	# 원소 칸이 비었는데 새 원소가 하나도 안 뽑혔으면, 하나는 꼭 넣어 줌
	if player.slots.size() < 2:
		var has_element := false
		for r in picks:
			if r["type"] == "element":
				has_element = true
		if not has_element:
			for r in pool:
				if r["type"] == "element":
					picks[0] = r
					break
	return picks


func _open_reward(title: String) -> void:
	if state == "dead":
		return
	get_tree().paused = true   # 고르는 동안 게임 멈춤
	hitstop_end_ms = 0
	Engine.time_scale = GameData.base_time_scale
	hud.show_rewards(title, current_rewards)


func choose_reward(index: int) -> void:
	var r: Dictionary = current_rewards[index]
	Sfx.play("pick", 0.0)
	match r["type"]:
		"element":
			player.slots.append(r["id"])
			player.levels[r["id"]] = 1
			if player.has_combo():
				var combo: Dictionary = GameData.COMBOS[GameData.combo_key(player.slots[0], player.slots[1])]
				hud.show_message("조합 스킬 해금! [R] " + combo["name"], combo["color"], 3.0)
		"upgrade":
			player.levels[r["id"]] += 1
		"heal":
			player.heal(40)
		"maxhp":
			player.max_hp += 20
			player.heal(20)
		"power":
			player.power += 0.15
		"blessing":
			player.blessings[r["id"]] = player.bless_level(r["id"]) + 1
			if r["id"] == "moon":
				player.shield = player.bless_level("moon")
		"life":
			player.lives += 1
	hud.hide_rewards()
	get_tree().paused = false
	_next_room()


# ===== 죽음 / 부활 / 승리 =====
func on_player_dead() -> void:
	# 목숨이 남아 있으면 잠깐 쓰러졌다가 다시 일어남
	if player.lives > 0:
		player.lives -= 1
		hud.show_message("삼승할망의 실이 당신을 붙잡았다! (남은 목숨 %d)" % player.lives, Color("ffd0e0"), 2.5)
		get_tree().create_timer(0.8, false).timeout.connect(player.use_life)
		return
	state = "dead"
	var earned := GameData.bm_reward_run_end(room - 1, false)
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


func _victory() -> void:
	state = "victory"
	_clear_room()
	var earned := GameData.bm_reward_run_end(room, true)
	# 단계 클리어 보상: 박씨(영구 성장) 3개 + 신물 조각(무기 해금) 1개
	GameData.baksi += 3
	GameData.relic_shards += 1
	GameData.save_game()
	hud.show_end("승리! 심연의 문지기를 쓰러뜨렸다\n영혼석 +%d · 박씨 +3 · 신물 조각 +1" % earned, false)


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
	if enemy.kind == "boss":
		shake(6.0)
		hitstop(0.3)
		for e in get_tree().get_nodes_in_group("enemies"):
			if e != enemy:
				e.die()
	# 나중에 처치 보상(돈, 경험치 등)을 넣을 자리


func get_boss():
	for e in get_tree().get_nodes_in_group("enemies"):
		if e.kind == "boss":
			return e
	return null


func _clear_room() -> void:
	for child in entities.get_children():
		if child != player:
			child.queue_free()
	for child in effects.get_children():
		child.queue_free()
	for e in get_tree().get_nodes_in_group("enemies"):
		e.remove_from_group("enemies")
