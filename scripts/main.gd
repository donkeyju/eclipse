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

const ARENA := Rect2(16, 30, 560, 330)   # 싸우는 공간 (x, y, 너비, 높이) — 화면보다 커서 카메라가 따라다님
const CAMERA_ZOOM := 1.5                  # 1.5배 확대 → 캐릭터가 크게 보임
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
var state := "start"     # start / fight / reward / dead / victory
var pending_spawns := 0  # 곧 나타날 예정인 적 수
var current_rewards: Array = []
var revive_used := false
var shake_amount := 0.0
var camera: Camera2D
var hitstop_end_ms := 0   # 히트스톱이 끝나는 시각 (밀리초)


func _ready() -> void:
	randomize()
	arena = Arena.new()
	arena.rect = ARENA
	add_child(arena)

	entities = Node2D.new()
	entities.y_sort_enabled = true   # 아래쪽에 있는 것이 앞에 그려지도록
	add_child(entities)
	effects = Node2D.new()
	add_child(effects)

	player = Player.new()
	player.main = self
	entities.add_child(player)

	# 카메라: 주인공을 부드럽게 따라감
	camera = Camera2D.new()
	camera.zoom = Vector2(CAMERA_ZOOM, CAMERA_ZOOM)
	camera.position_smoothing_enabled = true
	camera.position_smoothing_speed = 8.0
	camera.limit_left = int(ARENA.position.x - 12)
	camera.limit_top = int(ARENA.position.y - 30)
	camera.limit_right = int(ARENA.end.x + 12)
	camera.limit_bottom = int(ARENA.end.y + 40)
	add_child(camera)
	camera.make_current()

	hud = Hud.new()
	hud.main = self
	add_child(hud)
	add_child(TouchControls.new())

	start_run()


# ===== 한 판 시작 =====
func start_run() -> void:
	get_tree().paused = false
	_clear_room()
	hud.hide_end()
	player.reset_stats()
	player.position = ARENA.get_center()
	camera.reset_smoothing()
	room = 0
	revive_used = false
	state = "reward"
	# 첫 보상 = 시작 원소 고르기
	current_rewards = []
	for el in GameData.ELEMENTS.keys():
		current_rewards.append(_element_reward(el))
	_open_reward("원소 검객 — 시작 원소를 고르세요")


func _process(delta: float) -> void:
	# 히트스톱 끝났으면 원래 속도로
	if hitstop_end_ms > 0 and Time.get_ticks_msec() >= hitstop_end_ms:
		hitstop_end_ms = 0
		Engine.time_scale = GameData.base_time_scale
	# 카메라가 주인공을 따라감
	camera.position = player.position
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
	player.position = Vector2(ARENA.get_center().x, ARENA.end.y - 20)
	camera.position = player.position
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
			if dist > 70.0 and dist < 190.0:   # 너무 가깝지도, 화면 밖으로 너무 멀지도 않게
				break
		if kind == "boss":
			pos = Vector2(ARENA.get_center().x, ARENA.position.y + 50)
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
	current_rewards = _make_rewards()
	# 1초 쉬었다가 보상 창
	get_tree().create_timer(1.0, false).timeout.connect(_open_reward.bind("보상을 하나 고르세요"))


# ===== 보상 =====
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
	pool.append({"type": "heal", "color": Color("60e080"), "title": "생명의 샘", "desc": "체력 40 회복"})
	pool.append({"type": "maxhp", "color": Color("e06080"), "title": "단단한 심장", "desc": "최대 체력 +20\n(그만큼 회복)"})
	pool.append({"type": "power", "color": Color("c0c0ff"), "title": "날카로운 칼날", "desc": "모든 공격력 +15%"})

	pool.shuffle()
	var picks := pool.slice(0, 3)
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
	hud.hide_rewards()
	get_tree().paused = false
	_next_room()


# ===== 죽음 / 부활 / 승리 =====
func on_player_dead() -> void:
	state = "dead"
	var earned := GameData.bm_reward_run_end(room - 1, false)
	hud.show_end("쓰러졌다...\n방 %d 도달 · 영혼석 +%d" % [room, earned], not revive_used)


func revive() -> void:
	if revive_used:
		return
	if GameData.bm_try_ad_revive():
		revive_used = true
		player.dead = false
		player.hp = player.max_hp * 0.5
		player.invuln = 2.0
		state = "fight"
		hud.hide_end()
		hud.show_message("부활!", Color("ffe14d"))


func _victory() -> void:
	state = "victory"
	_clear_room()
	var earned := GameData.bm_reward_run_end(room, true)
	hud.show_end("승리! 심연의 문지기를 쓰러뜨렸다\n영혼석 +%d" % earned, false)


# ===== 다른 스크립트가 부르는 도우미 함수들 =====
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
