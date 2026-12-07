# 자동 테스트: 게임을 스스로 플레이해 보며 오류가 없는지 확인 (개발용)
extends Node

var main
var t := 0.0
var shots := 0
var picks := [0, 1, 0, 2, 0]
var pick_i := 0
var last_shot := -10.0
var hub_shot := false
var ult_cheat := false
var stuck := 0.0
var dev_done := false
var drop_done := false
var talk_i := 0
var npc_i := 0
var npc_shots := []
var orb_shot := false
var dev_boss := false
var boss_jump_stage := 0   # BOSSTEST=1: 장마다 첫 방에서 바로 보스 방으로

var hug_done := false
var motion_done := false
var mago_shot := false
var elem_done := false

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
	print("buy hp ", GameData.buy_tree("hp"), " life ", GameData.buy_tree("coin"))
	print("decor ", GameData.buy_decor("crescent"), GameData.buy_decor("ribbon"), GameData.buy_decor("robe"))
	if OS.get_environment("SPEAR") == "1":
		print("spear ", GameData.try_unlock_weapon("spear"))
		GameData.weapon = "spear"
	if OS.get_environment("BOW") == "1":   # v0.14 천근 활 (시험이라 조건 무시하고 바로 듦)
		GameData.unlocked_weapons.append("bow")
		GameData.weapon = "bow"

func _process(delta: float) -> void:
	t += delta
	var p = main.player
	if int(t * 10) % 50 == 0 and OS.get_environment("DBG") == "1":
		print("t=%.1f state=%s room=%d pos=%s en=%s" % [t, main.state, main.room, p.position, get_tree().get_nodes_in_group("enemies").map(func(e): return [e.position, e.get("kind")])])
	if main.state == "hub":
		# 마을 시험: 촌장 첫 대사 → 사람마다 말 걸기 → 홍살문으로 걸어가서 출발
		if main.hud.npc_open != "":
			if t - last_shot > 0.4:
				if main.hud.npc_open in ["2", "6"] and not main.hud.npc_open in npc_shots:
					npc_shots.append(main.hud.npc_open)
					_shot("npc" + main.hud.npc_open)
					return
				print("npc ", main.hud.npc_open, ": ", main.hud.npc_line.left(30))
				main.hud.close_npc()
				npc_i += 1
			return
		# 마을 캡처 (VILLAGESHOT=1): 마을 여러 곳으로 옮겨 다니며 찍음
		if OS.get_environment("VILLAGESHOT") == "1" and not hub_shot:
			hub_shot = true
			main.hud.close_npc()
			for c in [Vector2i(17, 13), Vector2i(9, 12), Vector2i(3, 8), Vector2i(6, 7), Vector2i(10, 3), Vector2i(15, 2)]:
				p.position = main.room_map.cell_center(c)
				await get_tree().create_timer(0.8).timeout
				await _shot("village_%d_%d" % [c.x, c.y])
			# 덩굴 타기 장면
			main.enter_gate({"type": "start"})
			await get_tree().create_timer(0.9).timeout
			await _shot("climb")
			get_tree().quit()
			return
		if OS.get_environment("VILLAGESHOT") == "1":
			return
		if t > 1.0 and not hub_shot:
			hub_shot = true
			_shot("village")
			return
		if t > 1.2 and talk_i < 6:
			talk_i += 1
			npc_i += 1
			main.talk_to(str(talk_i))
			return
		if talk_i >= 6:
			for g in main.entities.get_children():
				if g is Gate:
					_walk_to(p, g.position)
					stuck += delta
					if stuck > 6.0:
						p.position = g.position
		return
	if main.hud.reward_panel.visible and t - last_shot > 2.0:
		_shot("reward")
		return
	if main.hud.reward_panel.visible and t - last_shot > 0.3:
		var idx: int = mini(picks[pick_i % picks.size()], main.current_rewards.size() - 1)
		pick_i += 1
		if main.current_rewards[idx]["type"] in ["drop_menu", "drop", "drop_cancel"]:
			idx = 0   # 원소 버리기는 봇이 고르지 않음 (DROPTEST 에서 따로 시험)
		# 궁극기 카드가 있으면 그걸 고름 (테스트용)
		for i in main.current_rewards.size():
			if main.current_rewards[i]["type"] == "ult":
				idx = i
		print("room ", main.room, " ", main.state, " pick ", main.current_rewards[idx]["title"], " held=", main.held_elements(), (" curses=" + str(main.curses) if not main.curses.is_empty() else ""))
		main.choose_reward(idx)
		if main.hud.reward_panel.visible and main.state == "shop" and main.current_rewards[-1]["type"] == "leave":   # 장터에서 돈이 모자라면 나가기
			main.choose_reward(main.current_rewards.size() - 1)
		if OS.get_environment("ULT") == "1" and main.player.boons.size() > 0 and not ult_cheat:
			ult_cheat = true
			main.stage = 3   # 궁극기 테스트: 3스테이지라고 가정
			main.player.boons["fire_ball"] = 5
			main.player.boons["chain_slash"] = 5
		return
	if main.state == "victory" or main.state == "dead":
		_shot(main.state)
		print("END state=", main.state, " room=", main.room, " t=", t, " gems=", GameData.soul_gems)
		get_tree().quit()
		return
	for a in ["move_left","move_right","move_up","move_down","attack","skill_1","skill_2","combo","dash"]:
		Input.action_release(a)
	if main.state == "room_reward":
		# 보상 구슬로 걸어감
		for o in main.entities.get_children():
			if o is RewardOrb:
				if o.drop_h == 0.0 and not orb_shot:
					orb_shot = true
					_shot("orb")
				_walk_to(p, o.position)
				stuck += delta
				if stuck > 5.0:
					p.position = o.position
		return
	if main.state == "gates":
		# 가장 가까운 문으로 걸어감
		var best = null
		for g in main.entities.get_children():
			if g is Gate and (best == null or g.position.distance_to(p.position) < best.position.distance_to(p.position)):
				best = g
		# 엘리트 시험 (ELITE=1): 엘리트 문이 있으면 그 문으로
		if OS.get_environment("ELITE") == "1":
			for g in main.entities.get_children():
				if g is Gate and g.reward.get("type", "") == "elite":
					best = g
		# 마고할미 시험 (MAGO=1): 문양이 있으면 문 대신 문양으로 감
		if OS.get_environment("MAGO") == "1":
			for g in main.entities.get_children():
				if g is MagoTile and g.kind == "tile" and not g.used:
					best = g
					if not mago_shot:
						mago_shot = true
						_shot("mago_tile")
		if best != null:
			_walk_to(p, best.position)
			stuck += delta
			if stuck > 5.0:   # 소품에 걸리면 테스트용으로 문 앞으로 옮김
				p.position = best.position
		
		if t - last_shot > 3.0:
			_shot("gates")
		return
	stuck = 0.0
	if main.state != "fight":
		return
	# 원소 2개 제한 시험 (DROPTEST=1): 불·물을 가진 채 번개 카드를 고르면 경고 → 불 버리기
	if OS.get_environment("DROPTEST") == "1" and main.room == 1 and not drop_done:
		drop_done = true
		main.player.boons = {"fire_ball": 3, "wave_slash": 2}
		main.current_rewards = main._boon_cards("lightning")
		main.hud.show_rewards("test", main.current_rewards)
		main.choose_reward(0)
		print("warning cards: ", main.current_rewards.map(func(c): return c["title"]))
		main.choose_reward(0)
		print("after drop: ", main.player.boons, " held=", main.held_elements())
		var hi := 0
		for i in 200:
			main.player.boons = {"fire_ball": 3, "fire_slash": 1}
			if main._boon_cards("fire")[0]["id"] == "fire_ball":
				hi += 1
		print("highest-first ratio: ", hi / 200.0)
		get_tree().quit()
		return
	# 동작 캡처 (MOTIONSHOT=1): 4방향으로 휘두르는 순간과 대시를 찍음 (xvfb 에서)
	if OS.get_environment("MOTIONSHOT") == "1" and main.room == 1 and not motion_done:
		if t < 2.0:
			return
		motion_done = true
		GameData.mouse_aim = false
		for o in get_tree().get_nodes_in_group("enemies"):
			o.position = p.position + Vector2(120, 120)
			o.speed = 0.0
		var names := ["SW", "NW", "NE", "SE"]
		var screen_dirs := [Vector2(-1, 1), Vector2(-1, -1), Vector2(1, -1), Vector2(1, 1)]
		for i in 4:
			var best := Vector2.RIGHT
			var best_dot := -9.0
			for k in 16:
				var fd := Vector2.RIGHT.rotated(TAU * k / 16.0)
				var dd: float = main.floor_dir_to_screen(fd).normalized().dot(screen_dirs[i].normalized())
				if dd > best_dot:
					best_dot = dd
					best = fd
			p.facing = best
			p.aim = best
			p.attack_cd = 0.0
			p.combo_window = 0.0
			p.attack_buffer = 0.25
			await get_tree().create_timer(Player.hit_time("attack1") + 0.01).timeout
			await _shot("swing_" + names[i])
			await get_tree().create_timer(0.6).timeout
			p.play_anim("idle")
			p._face(best)
			await get_tree().create_timer(0.2).timeout
			await _shot("idle_" + names[i])
		p.dash_dir = Vector2(-1, 0)
		p.dash_time = Player.DASH_TIME
		p.play_anim("dash", true)
		p._face(p.dash_dir)
		await get_tree().create_timer(0.12).timeout
		await _shot("dash")
		p.combo_window = 1.0
		p.attack_step = 2
		p.attack_cd = 0.0
		p.attack_buffer = 0.25
		await get_tree().create_timer(Player.hit_time("attack3") + 0.03).timeout
		await _shot("attack3")
		Input.action_release("move_left")
		get_tree().quit()
		return
	if OS.get_environment("MOTIONSHOT") == "1" and main.room == 1:
		return
	# 붙은 적 때리기 시험 (HUGTEST=1): 등 뒤·옆에 딱 붙은 적을 제자리 공격으로 맞히는지
	if OS.get_environment("HUGTEST") == "1" and main.room == 1 and not hug_done:
		var es = get_tree().get_nodes_in_group("enemies")
		if es.size() == 0 or t < 2.0:
			return
		hug_done = true
		var ok := 0
		var trials := 0
		for ang in [180.0, 90.0, -90.0, 135.0, 0.0, 45.0, -135.0, -45.0, 1012.0, 1020.0, 1026.0]:
			es = get_tree().get_nodes_in_group("enemies")
			if es.size() == 0:
				break
			var e = es[0]
			for o in es:
				if o != e:
					o.position = p.position + Vector2(200, 200)
			p.aim = Vector2.RIGHT
			p.facing = Vector2.RIGHT
			p.invuln = 0.0
			p.attack_cd = 0.0
			p.swing_left = 0.0
			e.knock_vel = Vector2.ZERO
			e.position = p.position + Vector2.RIGHT.rotated(deg_to_rad(ang)) * 12.0
			if ang >= 1000.0:   # 화면에서 몸통 위에 겹쳐 보이는 자리 (화면 위로 ang-1000 픽셀)
				var sy: float = -(ang - 1000.0)
				e.position = p.position + Vector2(sy, sy)
			e.hp = 1000.0
			var hp0: float = e.hp
			p.attack_buffer = 0.25   # 공격 버튼을 한 번 누른 것과 같음
			await get_tree().create_timer(0.6).timeout
			trials += 1
			var hit: bool = not is_instance_valid(e) or e.hp < hp0
			if hit:
				ok += 1
			print("hug angle ", ang, " hit=", hit, " hp ", hp0, "->", (e.hp if is_instance_valid(e) else -1.0), " kind=", (e.kind if is_instance_valid(e) else ""), " step=", p.attack_step, " dist_after=", (e.position.distance_to(p.position) if is_instance_valid(e) else -1.0))
			p.hp = p.max_hp
		print("HUGTEST ", ok, "/", trials)
		get_tree().quit()
		return
	if OS.get_environment("HUGTEST") == "1" and main.room == 1:
		return
	# 원소 8개 시험 (ELEMTEST=1): 첫 방에서 모든 축복 Lv5 + E 스킬 8종 + 궁극기 29개를 차례로 써 봄
	if OS.get_environment("ELEMTEST") == "1" and main.room == 1 and not elem_done and enemies_now() > 0:
		elem_done = true
		p.hp = 9999.0
		for id in GameData.BOONS.keys():
			p.boons[id] = 5
		print("ELEMTEST dash_max=", p.dash_max(), " crit=", p.crit_chance(), " range+", p.bonus("range"), " dash_dist+", p.bonus("dash_dist"))
		var n_e := 0
		for k in p.E_KINDS:
			# 이 E 스킬을 "가장 나중에 고른 것"으로 만들기
			var lvk: int = p.boons[k]
			p.boons.erase(k)
			p.boons[k] = lvk
			p.e_cd = 0.0
			p.cast_e()
			p.q_cd = 0.0
			p.cast_q()
			n_e += 1
			await get_tree().create_timer(0.4).timeout
			_refill()
		print("ELEMTEST e/q kinds ", n_e)
		var n_u := 0
		for key in GameData.ULTIMATES.keys():
			p.ult = key
			p.ult_level = 3
			p.ult_cd = 0.0
			p.cast_ult()
			n_u += 1
			await get_tree().create_timer(0.7).timeout
			_refill()
			if n_u % 6 == 0:
				await _shot("ult_" + key.replace("+", "_"))
		print("ELEMTEST ults ", n_u, " enemies=", enemies_now())
		# 진화 확인
		p.ult = "fire+ice"
		p.ult_level = 5
		main.stage = 5
		main.check_ult_evolve()
		print("ELEMTEST evolve -> ", p.ult)
		main.stage = 1
		get_tree().quit()
		return
	if OS.get_environment("ELEMTEST") == "1":
		if main.room == 1:
			p.hp = 9999.0
		return
	# 개발자 모드 도구 시험 (DEVTEST=1): 첫 방에서 도구를 차례로 눌러 봄
	if OS.get_environment("DEVTEST") == "1" and main.room == 1 and not dev_done:
		dev_done = true
		var dev = null
		for c in main.get_children():
			if c is DevMode:
				dev = c
		GameData.dev_mode = true
		dev.toggle()
		dev._give_money(); dev._unlock_all(); dev._set_lv("fire_ball", 5); dev._set_lv("fire_ball", -1)
		dev._unlock_ult(); dev._toggle_god(); dev._refresh()
		# 궁극기 고르기: 29개 모두 골라서 바로 써 보기 (쿨타임 없음 켜고)
		dev._toggle_ult_free()
		var cast_n := 0
		for key in GameData.ULTIMATES.keys():
			dev._pick_ult(key)
			dev._ult_lv(1)
			main.player.cast_ult()
			if main.player.ult == key:
				cast_n += 1
			main.player.ult_cd = 0.0
		dev._refresh()
		print("dev ult pick ", cast_n, "/", GameData.ULTIMATES.size(), " lv=", main.player.ult_level)
		# v0.16 같은 칸 겹침: 불 평타(불타는 베기)를 가지면 물 평타 원소 스킬(파도 베기)은 안 나와야 함
		var saved: Dictionary = main.player.boons.duplicate()
		main.player.boons = {"fire_slash": 1, "fire_ball": 1}
		var wave_seen := 0
		var arrow_seen := 0
		var spring_seen := 0
		for k in 300:
			for cd in main._boon_cards("water"):
				if cd.get("id", "") == "wave_slash": wave_seen += 1
				if cd.get("id", "") == "water_arrow": arrow_seen += 1
				if cd.get("id", "") == "spring_slash": spring_seen += 1
		print("SLOTTEST wave_slash=", wave_seen, " water_arrow=", arrow_seen, " spring_slash(30%)=", spring_seen)
		print("SLOTTEST drop menu cards=", main._with_drop_menu([]).size(), " preview=", main._stat_preview("sun_crit", 1))
		main.player.boons = saved
		print("dev ult=", main.player.ult, " coins=", main.coins, " weapons=", GameData.unlocked_weapons)
		await get_tree().create_timer(0.5, true, false, true).timeout
		_shot("devpanel")
		if DisplayServer.get_name() != "headless":
			await RenderingServer.frame_post_draw
		dev.toggle()
		dev._clear_room()
		return
	if OS.get_environment("DEVTEST") == "1" and main.room == 2 and not dev_boss:
		dev_boss = true
		for c in main.get_children():
			if c is DevMode:
				c._go_boss()
		print("dev jump room=", main.room)
		return
	if OS.get_environment("BOSSTEST") == "1" and main.room == 1 and main.state == "fight" and boss_jump_stage != main.stage and t > 1.0:
		boss_jump_stage = main.stage
		for c in main.get_children():
			if c is DevMode:
				c._go_boss()
		print("BOSSTEST stage ", main.stage, " jump room=", main.room)
		return
	if OS.get_environment("MORTAL") != "1":
		p.hp = p.max_hp  # 테스트용 무적
	var enemies = get_tree().get_nodes_in_group("enemies")
	for a in ["move_left","move_right","move_up","move_down","attack","skill_1","skill_2","combo","dash"]:
		Input.action_release(a)
	if enemies.size() > 0:
		var target = enemies[0]
		var bow: bool = GameData.weapon == "bow"
		if (target.position - p.position).length() > (45 if bow else 20):
			_walk_to(p, target.position)
		elif bow:
			p.aim = (target.position - p.position).normalized()
		if not bow:
			Input.action_press("attack")
		elif fmod(t, 3.0) < 0.9 or int(t * 5) % 2 == 0:   # 활: 짧게 톡톡 (가끔 꾹 눌러 모아 쏘기)
			Input.action_press("attack")
		if randf() < 0.05: Input.action_press("skill_1")
		if randf() < 0.08: Input.action_press("skill_2")
		if randf() < 0.02: Input.action_press("combo")
		if randf() < 0.03: Input.action_press("dash")
		if t - last_shot > 4.0 and enemies.size() >= 2:
			_shot("fight")
	if t > 600:
		print("TIMEOUT room=", main.room)
		get_tree().quit()

func enemies_now() -> int:
	return get_tree().get_nodes_in_group("enemies").size()


# 시험 중 적이 다 쓰러지면 다시 채움
func _refill() -> void:
	if enemies_now() < 3:
		for k in ["slime", "brute", "archer", "crow"]:
			main.spawn_enemy(k, main.room_map.random_free_spot(main.player.position, 30.0, 80.0))


func _shot(tag: String) -> void:
	last_shot = t
	if DisplayServer.get_name() == "headless":
		return
	shots += 1
	if shots > 40: return
	await RenderingServer.frame_post_draw
	var img := get_viewport().get_texture().get_image()
	img.save_png("/tmp/shots/%02d_%s_room%d.png" % [shots, tag, main.room])
	var sp: Vector2 = main.player.get_global_transform_with_canvas().origin
	print("SHOTPOS %02d %d %d" % [shots, sp.x, sp.y])


# 칸 단위 길찾기(BFS): 벽에 막히지 않게 다음 칸 중심을 목표로 삼음
func _next_waypoint(from: Vector2, to: Vector2) -> Vector2:
	var rm = main.room_map
	var a: Vector2i = rm.cell_of(from)
	var b: Vector2i = rm.cell_of(to)
	if a == b:
		return to
	var prev := {a: a}
	var q := [a]
	while q.size() > 0:
		var c: Vector2i = q.pop_front()
		if c == b:
			break
		for o in [Vector2i(1,0), Vector2i(-1,0), Vector2i(0,1), Vector2i(0,-1)]:
			var n: Vector2i = c + o
			if n.x < 0 or n.y < 0 or n.x >= rm.w or n.y >= rm.h or prev.has(n):
				continue
			if rm.blocked_cell(n) and n != b:
				continue
			prev[n] = c
			q.append(n)
	if not prev.has(b):
		return to
	var c2: Vector2i = b
	while prev[c2] != a:
		c2 = prev[c2]
	return rm.cell_center(c2)


func _walk_to(p, target: Vector2) -> void:
	target = _next_waypoint(p.position, target)
	var d0: Vector2 = target - p.position
	var d: Vector2 = main.floor_dir_to_screen(d0)
	if d.x > 2: Input.action_press("move_right")
	if d.x < -2: Input.action_press("move_left")
	if d.y > 2: Input.action_press("move_down")
	if d.y < -2: Input.action_press("move_up")
