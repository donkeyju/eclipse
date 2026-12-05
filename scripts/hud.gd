# hud.gd
# ---------------------------------------------------------------
# 화면 위에 겹쳐 보이는 정보(UI)입니다.
#   - 왼쪽 위: 체력바, 방 번호, 영혼석
#   - 왼쪽 아래: 스킬 칸 (Q / E / R) 과 쿨타임
#   - 가운데: 알림 메시지, 보상 고르기 카드, 게임오버/승리 창
# CanvasLayer 는 "카메라와 상관없이 화면에 고정되는 층" 입니다.
# ---------------------------------------------------------------
class_name Hud
extends CanvasLayer

var main
var draw_layer: Control        # 체력바 등을 직접 그리는 판
var message_label: Label
var message_time := 0.0
var reward_panel: PanelContainer
var reward_title: Label
var reward_box: HBoxContainer
var end_panel: PanelContainer
var end_label: Label
var revive_button: Button
var retry_button: Button
var hub_panel: PanelContainer
var hub_box: VBoxContainer


func _ready() -> void:
	layer = 10
	process_mode = Node.PROCESS_MODE_ALWAYS   # 게임이 멈춰도(보상 고를 때) UI는 동작

	draw_layer = Control.new()
	draw_layer.set_anchors_preset(Control.PRESET_FULL_RECT)
	draw_layer.mouse_filter = Control.MOUSE_FILTER_IGNORE
	draw_layer.draw.connect(_on_draw)
	add_child(draw_layer)

	message_label = Label.new()
	message_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	message_label.position = Vector2(0, 52)
	message_label.size = Vector2(640, 20)
	message_label.add_theme_color_override("font_outline_color", Color.BLACK)
	message_label.add_theme_constant_override("outline_size", 3)
	add_child(message_label)

	_build_reward_panel()
	_build_end_panel()
	_build_hub_panel()


func _process(delta: float) -> void:
	message_time = max(message_time - delta, 0.0)
	message_label.modulate.a = clamp(message_time, 0.0, 1.0)
	draw_layer.queue_redraw()


func show_message(text: String, color: Color = Color.WHITE, time: float = 2.0) -> void:
	message_label.text = text
	message_label.add_theme_color_override("font_color", color)
	message_time = time


# ---------- 직접 그리는 부분 ----------
func _on_draw() -> void:
	var p = main.player
	var c := draw_layer
	if main.state == "hub":
		return   # 준비 화면에서는 전투 정보를 숨김
	# 체력바
	c.draw_rect(Rect2(6, 5, 104, 10), Color("1a1020"))
	c.draw_rect(Rect2(8, 7, 100 * p.hp / p.max_hp, 6), Color("e04050"))
	c.draw_string(GameData.small_font, Vector2(112, 14), "%d/%d" % [int(p.hp), int(p.max_hp)], HORIZONTAL_ALIGNMENT_LEFT, -1, 10)
	# 방 번호 / 영혼석
	c.draw_string(GameData.font, Vector2(290, 15), "방 %d / %d" % [max(main.room, 1), main.MAX_ROOMS], HORIZONTAL_ALIGNMENT_LEFT, -1, 12)
	c.draw_string(GameData.small_font, Vector2(560, 14), "영혼석 %d" % GameData.soul_gems, HORIZONTAL_ALIGNMENT_LEFT, -1, 10, Color("b9a0ff"))

	# 목숨 (하트) / 가진 축복 목록 (체력바 아래)
	for i in p.lives:
		c.draw_rect(Rect2(8 + i * 9, 18, 7, 6), Color("ffd0e0"))
	var by := 38.0
	for id in p.blessings.keys():
		var b: Dictionary = GameData.BLESSINGS[id]
		c.draw_rect(Rect2(8, by - 7, 6, 6), b["color"])
		c.draw_string(GameData.small_font, Vector2(17, by), "%s Lv%d" % [b["name"], p.blessings[id]], HORIZONTAL_ALIGNMENT_LEFT, -1, 10, b["color"])
		by += 11.0
	if p.shield > 0:
		c.draw_string(GameData.small_font, Vector2(8, by), "보호막 %d" % p.shield, HORIZONTAL_ALIGNMENT_LEFT, -1, 10, Color("c8d8ff"))

	# 스킬 칸 (화면 아래 왼쪽)
	var keys := ["Q", "E"]
	for i in 2:
		var pos := Vector2(8 + i * 26, 334)
		var box := Rect2(pos, Vector2(22, 22))
		c.draw_rect(box, Color("1a1020"))
		if i < p.slots.size():
			var el: String = p.slots[i]
			var info: Dictionary = GameData.ELEMENTS[el]
			c.draw_rect(box.grow(-3), info["color"])
			var cd: float = p.skill_cd.get(el, 0.0)
			if cd > 0.0:
				var ratio: float = cd / info["cooldown"]
				c.draw_rect(Rect2(pos + Vector2(3, 3), Vector2(16, 16 * ratio)), Color(0, 0, 0, 0.65))
			c.draw_string(GameData.small_font, pos + Vector2(2, -2), "Lv%d" % p.levels.get(el, 1), HORIZONTAL_ALIGNMENT_LEFT, -1, 10, Color.WHITE)
		c.draw_string(GameData.small_font, pos + Vector2(8, 20), keys[i], HORIZONTAL_ALIGNMENT_LEFT, -1, 10, Color.WHITE)
	# 조합 스킬 칸
	var cpos := Vector2(62, 334)
	var cbox := Rect2(cpos, Vector2(22, 22))
	c.draw_rect(cbox, Color("1a1020"))
	if p.has_combo():
		var key := GameData.combo_key(p.slots[0], p.slots[1])
		var combo: Dictionary = GameData.COMBOS[key]
		var a: Color = GameData.ELEMENTS[p.slots[0]]["color"]
		var b: Color = GameData.ELEMENTS[p.slots[1]]["color"]
		c.draw_rect(Rect2(cpos + Vector2(3, 3), Vector2(8, 16)), a)
		c.draw_rect(Rect2(cpos + Vector2(11, 3), Vector2(8, 16)), b)
		if p.combo_cd > 0.0:
			c.draw_rect(Rect2(cpos + Vector2(3, 3), Vector2(16, 16 * p.combo_cd / GameData.COMBO_COOLDOWN)), Color(0, 0, 0, 0.65))
		c.draw_string(GameData.small_font, cpos + Vector2(26, 14), combo["name"], HORIZONTAL_ALIGNMENT_LEFT, -1, 10, combo["color"])
	else:
		c.draw_string(GameData.small_font, cpos + Vector2(26, 14), "조합 잠김", HORIZONTAL_ALIGNMENT_LEFT, -1, 10, Color(1, 1, 1, 0.4))
	c.draw_string(GameData.small_font, cpos + Vector2(8, 20), "R", HORIZONTAL_ALIGNMENT_LEFT, -1, 10, Color.WHITE)

	# 보스 체력바
	var boss = main.get_boss()
	if boss != null:
		c.draw_string(GameData.small_font, Vector2(220, 342), "심연의 문지기", HORIZONTAL_ALIGNMENT_LEFT, -1, 10, Color("ff8090"))
		c.draw_rect(Rect2(220, 346, 200, 7), Color("1a1020"))
		c.draw_rect(Rect2(221, 347, 198 * boss.hp / boss.max_hp, 5), Color("b03060"))


# ---------- 보상 고르기 창 ----------
func _build_reward_panel() -> void:
	reward_panel = PanelContainer.new()
	reward_panel.position = Vector2(80, 80)
	reward_panel.size = Vector2(480, 190)
	reward_panel.visible = false
	add_child(reward_panel)
	var v := VBoxContainer.new()
	reward_panel.add_child(v)
	reward_title = Label.new()
	reward_title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	v.add_child(reward_title)
	reward_box = HBoxContainer.new()
	reward_box.add_theme_constant_override("separation", 6)
	v.add_child(reward_box)


# rewards: [{"title":..., "desc":..., "color":...}, ...]
func show_rewards(title: String, rewards: Array) -> void:
	for child in reward_box.get_children():
		child.queue_free()
	reward_title.text = title
	for i in rewards.size():
		var r: Dictionary = rewards[i]
		var btn := Button.new()
		btn.custom_minimum_size = Vector2(152, 160)
		btn.self_modulate = r["color"].lerp(Color.WHITE, 0.5)
		btn.pressed.connect(main.choose_reward.bind(i))
		var label := Label.new()
		label.text = r["title"] + "\n\n" + r["desc"]
		label.autowrap_mode = TextServer.AUTOWRAP_WORD
		label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		label.set_anchors_preset(Control.PRESET_FULL_RECT)
		label.offset_left = 6
		label.offset_right = -6
		label.offset_top = 8
		label.mouse_filter = Control.MOUSE_FILTER_IGNORE
		label.add_theme_font_size_override("font_size", 12)
		btn.add_child(label)
		reward_box.add_child(btn)
		if i == 0:
			btn.call_deferred("grab_focus")   # 키보드(엔터)로도 고를 수 있게
	reward_panel.visible = true


func hide_rewards() -> void:
	reward_panel.visible = false


# ---------- 게임오버 / 승리 창 ----------
func _build_end_panel() -> void:
	end_panel = PanelContainer.new()
	end_panel.position = Vector2(170, 110)
	end_panel.size = Vector2(300, 130)
	end_panel.visible = false
	add_child(end_panel)
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 8)
	end_panel.add_child(v)
	end_label = Label.new()
	end_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	end_label.autowrap_mode = TextServer.AUTOWRAP_WORD
	v.add_child(end_label)
	revive_button = Button.new()
	revive_button.text = "광고 보고 부활 (BM 테스트)"
	revive_button.pressed.connect(func(): main.revive())
	v.add_child(revive_button)
	retry_button = Button.new()
	retry_button.text = "준비 화면으로"
	retry_button.pressed.connect(func(): main.open_hub())
	v.add_child(retry_button)


func show_end(text: String, can_revive: bool) -> void:
	end_label.text = text
	revive_button.visible = can_revive
	end_panel.visible = true
	retry_button.call_deferred("grab_focus")


func hide_end() -> void:
	end_panel.visible = false


# ---------- 준비 화면 (v0.4) ----------
# 판과 판 사이에 들르는 곳. 박씨 나무에 박씨를 심고, 장식을 사고, 무기를 고릅니다.
func _build_hub_panel() -> void:
	hub_panel = PanelContainer.new()
	hub_panel.position = Vector2(100, 6)
	hub_panel.size = Vector2(440, 348)
	hub_panel.visible = false
	add_child(hub_panel)
	hub_box = VBoxContainer.new()
	hub_box.add_theme_constant_override("separation", 2)
	hub_panel.add_child(hub_box)


func hide_hub() -> void:
	hub_panel.visible = false


# 버튼을 누를 때마다 화면 내용을 통째로 다시 만듦 (간단해서 초보자에게 좋음)
func show_hub() -> void:
	for child in hub_box.get_children():
		hub_box.remove_child(child)
		child.queue_free()
	_hub_label("일식 : ECLIPSE — 준비", 14, Color("ffe14d"))
	_hub_label("박씨 %d  ·  신물 조각 %d  ·  영혼석 %d" % [GameData.baksi, GameData.relic_shards, GameData.soul_gems], 11, Color("d0c8ff"))

	_hub_label("■ 박씨 나무 (단계를 깨면 박씨를 받아요)", 11, Color("9be08a"))
	for id in GameData.BAKSI_TREE.keys():
		var node: Dictionary = GameData.BAKSI_TREE[id]
		var lv := GameData.tree_level(id)
		var text := "%s  %s  [%d/%d]" % [node["name"], node["desc"], lv, node["max"]]
		var can: bool = lv < node["max"] and GameData.baksi >= node["cost"]
		_hub_button(text + ("" if lv >= node["max"] else "  · 박씨 %d" % node["cost"]), can, func():
			GameData.buy_tree(id)
			Sfx.play("pick", 0.0)
			main.player.reset_stats()
			show_hub())

	_hub_label("■ 장식 상점 (영혼석으로 사면 영구 능력치 + 겉모습)", 11, Color("f0b0c0"))
	for id in GameData.DECOR.keys():
		var d: Dictionary = GameData.DECOR[id]
		var owned: bool = id in GameData.owned_decor
		var text := "%s  %s  %s" % [d["name"], d["desc"], "(장착 중)" if owned else "· 영혼석 %d" % d["price"]]
		_hub_button(text, not owned and GameData.soul_gems >= d["price"], func():
			GameData.buy_decor(id)
			Sfx.play("pick", 0.0)
			main.player.reset_stats()
			show_hub())

	_hub_label("■ 무기 (보스의 신물 조각을 모아 해금)", 11, Color("a0d0ff"))
	for id in GameData.WEAPONS.keys():
		var w: Dictionary = GameData.WEAPONS[id]
		var text := ""
		var can := true
		if id in GameData.unlocked_weapons:
			text = "%s  %s  %s" % [w["name"], w["desc"], "(사용 중)" if GameData.weapon == id else "· 고르기"]
			can = GameData.weapon != id
		else:
			text = "%s  잠김 · 신물 조각 %d개로 해금" % [w["name"], w["shards"]]
			can = GameData.relic_shards >= w["shards"]
		_hub_button(text, can, func():
			if not id in GameData.unlocked_weapons:
				GameData.try_unlock_weapon(id)
			if id in GameData.unlocked_weapons:
				GameData.weapon = id
				GameData.save_game()
			Sfx.play("pick", 0.0)
			main.player.reset_stats()
			show_hub())

	var go := Button.new()
	go.text = "▶ 출발 (시작 원소 고르기)"
	go.pressed.connect(func(): main.start_run())
	hub_box.add_child(go)
	go.call_deferred("grab_focus")
	hub_panel.visible = true


func _hub_label(text: String, size: int, color: Color) -> void:
	var l := Label.new()
	l.text = text
	l.add_theme_font_size_override("font_size", size)
	l.add_theme_color_override("font_color", color)
	hub_box.add_child(l)


func _hub_button(text: String, enabled: bool, on_press: Callable) -> void:
	var b := Button.new()
	b.text = text
	b.disabled = not enabled
	b.alignment = HORIZONTAL_ALIGNMENT_LEFT
	b.add_theme_font_size_override("font_size", 10)
	b.pressed.connect(on_press)
	hub_box.add_child(b)
