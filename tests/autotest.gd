# 자동 테스트: 게임을 스스로 플레이해 보며 오류가 없는지 확인 (개발용)
extends Node

var main
var t := 0.0
var shots := 0
var picks := [0, 1, 0, 2, 0]
var pick_i := 0
var last_shot := -10.0
var hub_shot := false

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	main = load("res://scenes/main.tscn").instantiate()
	add_child(main)
	GameData.base_time_scale = 2.0
	Engine.time_scale = 2.0
	# v0.4 영구 성장 테스트: 재화를 넣고 박씨 나무·장식·무기를 사 봄
	GameData.baksi = 6
	GameData.soul_gems = 200
	GameData.relic_shards = 2
	GameData.tree_levels = {}
	GameData.owned_decor = []
	GameData.unlocked_weapons = ["sword"]
	GameData.weapon = "sword"
	print("buy hp ", GameData.buy_tree("hp"), " life ", GameData.buy_tree("life"))
	print("decor ", GameData.buy_decor("crescent"), GameData.buy_decor("ribbon"), GameData.buy_decor("robe"))
	if OS.get_environment("SPEAR") == "1":
		print("spear ", GameData.try_unlock_weapon("spear"))
		GameData.weapon = "spear"

func _process(delta: float) -> void:
	t += delta
	var p = main.player
	if main.state == "hub":
		if t > 1.0 and not hub_shot:
			hub_shot = true
			main.hud.show_hub()
			_shot("hub")
		elif t > 1.6:
			main.start_run()
		return
	if main.hud.reward_panel.visible and t - last_shot > 2.0:
		_shot("reward")
		return
	if main.hud.reward_panel.visible and t - last_shot > 0.3:
		var idx: int = picks[pick_i % picks.size()]
		pick_i += 1
		print("room ", main.room, " pick ", main.current_rewards[idx]["title"])
		main.choose_reward(min(idx, main.current_rewards.size() - 1))
		return
	if main.state == "victory" or main.state == "dead":
		_shot(main.state)
		print("END state=", main.state, " room=", main.room, " t=", t, " gems=", GameData.soul_gems)
		get_tree().quit()
		return
	if main.state != "fight":
		return
	if OS.get_environment("MORTAL") != "1":
		p.hp = p.max_hp  # 테스트용 무적
	var enemies = get_tree().get_nodes_in_group("enemies")
	for a in ["move_left","move_right","move_up","move_down","attack","skill_1","skill_2","combo","dash"]:
		Input.action_release(a)
	if enemies.size() > 0:
		var target = enemies[0]
		var d0: Vector2 = target.position - p.position
		var d: Vector2 = main.floor_dir_to_screen(d0)   # 화면 기준 방향으로 바꿔서 키 입력
		if d0.length() > 20:
			if d.x > 2: Input.action_press("move_right")
			if d.x < -2: Input.action_press("move_left")
			if d.y > 2: Input.action_press("move_down")
			if d.y < -2: Input.action_press("move_up")
		Input.action_press("attack")
		if randf() < 0.05: Input.action_press("skill_1")
		if randf() < 0.05: Input.action_press("skill_2")
		if randf() < 0.02: Input.action_press("combo")
		if randf() < 0.03: Input.action_press("dash")
		if t - last_shot > 4.0 and enemies.size() >= 2:
			_shot("fight")
	if t > 400:
		print("TIMEOUT room=", main.room)
		get_tree().quit()

func _shot(tag: String) -> void:
	last_shot = t
	if DisplayServer.get_name() == "headless":
		return
	shots += 1
	if shots > 18: return
	await RenderingServer.frame_post_draw
	var img := get_viewport().get_texture().get_image()
	img.save_png("/tmp/shots/%02d_%s_room%d.png" % [shots, tag, main.room])
