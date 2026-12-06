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
	message_label.size = Vector2(780, 20)
	message_label.add_theme_color_override("font_outline_color", Color.BLACK)
	message_label.add_theme_constant_override("outline_size", 3)
	add_child(message_label)

	_build_reward_panel()
	_build_end_panel()
	_build_hub_panel()
	_build_fullscreen_button()


# v0.11.1: 전체화면 버튼 (오른쪽 위). 웹에서도 누르면 브라우저 주소창 없이 화면 전체로
# (아이폰 사파리는 브라우저가 전체화면을 막아서 안 됨 → 홈 화면에 추가해서 열기)
var fs_button: Button

func _build_fullscreen_button() -> void:
	fs_button = Button.new()
	fs_button.add_theme_font_size_override("font_size", 9)
	fs_button.position = Vector2(722, 44)
	fs_button.focus_mode = Control.FOCUS_NONE
	fs_button.pressed.connect(toggle_fullscreen)
	add_child(fs_button)
	_update_fs_text()


func toggle_fullscreen() -> void:
	if DisplayServer.window_get_mode() == DisplayServer.WINDOW_MODE_FULLSCREEN:
		DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_WINDOWED)
	else:
		DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_FULLSCREEN)
	_update_fs_text.call_deferred()


func _update_fs_text() -> void:
	fs_button.text = "창 모드" if DisplayServer.window_get_mode() == DisplayServer.WINDOW_MODE_FULLSCREEN else "전체화면"


func _process(delta: float) -> void:
	if Engine.get_process_frames() % 30 == 0:
		_update_fs_text()   # 브라우저에서 Esc 로 빠져나온 경우도 글자 맞춤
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
	c.draw_string(GameData.font, Vector2(360, 15), ("보스 방" if main.room >= main.MAX_ROOMS else "방 %d / %d" % [max(main.room, 1), main.MAX_ROOMS - 1]), HORIZONTAL_ALIGNMENT_LEFT, -1, 12)
	c.draw_string(GameData.small_font, Vector2(700, 14), "영혼석 %d" % GameData.soul_gems, HORIZONTAL_ALIGNMENT_LEFT, -1, 10, Color("b9a0ff"))

	# 대시 횟수 (작은 칸 2개)
	for i in p.dash_max():
		c.draw_rect(Rect2(172 + i * 9, 7, 7, 6), Color("9fd8ff") if i < p.dash_charges else Color("2a3040"))
	# 목숨 (하트) / 엽전
	for i in p.lives:
		c.draw_rect(Rect2(8 + i * 9, 18, 7, 6), Color("ffd0e0"))
	c.draw_string(GameData.small_font, Vector2(610, 14), "엽전 %d" % main.coins, HORIZONTAL_ALIGNMENT_LEFT, -1, 10, Color("e8b83a"))
	# 가진 원소 강화 목록 (체력바 아래, 원소 색)
	var by := 38.0
	for id in p.boons.keys():
		var b: Dictionary = GameData.BOONS[id]
		var col: Color = GameData.ELEMENTS[b["el"]]["color"]
		var bt := Icons.boon_tex(id)
		if bt != null:
			c.draw_texture_rect(bt, Rect2(5, by - 10, 12, 12), false)   # 축복 그림 작게
		else:
			c.draw_rect(Rect2(8, by - 7, 6, 6), col)
		c.draw_string(GameData.small_font, Vector2(19, by), "%s Lv%d" % [b["name"], p.boons[id]], HORIZONTAL_ALIGNMENT_LEFT, -1, 10, col.lightened(0.2))
		by += 11.0
	if p.shield > 0:
		c.draw_string(GameData.small_font, Vector2(8, by), "물 장막 %d" % p.shield, HORIZONTAL_ALIGNMENT_LEFT, -1, 10, Color("c8d8ff"))
		by += 11.0
	# 마고할미 저주 (보라색)
	for cid in main.curses.keys():
		var left: int = main.curses[cid]
		var txt := "저주: %s" % MagoData.CURSES[cid]["name"] + ("" if left < 0 else " (방 %d)" % left)
		c.draw_string(GameData.small_font, Vector2(8, by), txt, HORIZONTAL_ALIGNMENT_LEFT, -1, 10, Color("b090d0"))
		by += 11.0

	# 스킬 칸 (화면 아래 왼쪽): Q 평타 스킬 / E 발사 스킬 / R 궁극기
	var e_names := {"moon_blade": "월광 표창"}
	var e_cols := {"moon_blade": Color("bfc8ff")}
	for k in p.E_KINDS:   # v0.11: E 스킬 이름·색은 축복 표에서
		e_names[k] = GameData.BOONS[k]["name"]
		e_cols[k] = GameData.ELEMENTS[GameData.BOONS[k]["el"]]["color"]
	var ael: String = p.q_element()
	var q_col: Color = Color("dfe8ff") if ael == "" else GameData.ELEMENTS[ael]["color"]
	var slots_info := [
		["Q", "저승창 돌진" if GameData.weapon == "spear" else "회전 베기", q_col, p.q_cd / p.Q_COOLDOWN],
		["E", e_names[p.e_kind()], e_cols[p.e_kind()], p.e_cd / 1.8],
	]
	if p.ult != "":
		var u: Dictionary = GameData.ULTIMATES[p.ult]
		slots_info.append(["R", "%s Lv%d" % [u["name"], p.ult_level], u["color"], p.ult_cd / GameData.ULT_COOLDOWN])
	else:
		slots_info.append(["R", "궁극기 잠김", Color(0.4, 0.4, 0.45), 0.0])
	for i in slots_info.size():
		var info: Array = slots_info[i]
		var pos := Vector2(8 + i * 88, 334)
		var box := Rect2(pos, Vector2(22, 22))
		c.draw_rect(box, Color("1a1020"))
		c.draw_rect(box.grow(-3), info[2])
		var ratio := clampf(info[3], 0.0, 1.0)
		if ratio > 0.0:
			c.draw_rect(Rect2(pos + Vector2(3, 3), Vector2(16, 16 * ratio)), Color(0, 0, 0, 0.65))
		c.draw_string(GameData.small_font, pos + Vector2(8, 16), info[0], HORIZONTAL_ALIGNMENT_LEFT, -1, 10, Color.BLACK)
		c.draw_string(GameData.small_font, pos + Vector2(26, 15), info[1], HORIZONTAL_ALIGNMENT_LEFT, -1, 10, info[2].lightened(0.2))

	# 보스 체력바
	# v0.11: 대박 괴물. 쪼개진 뒤에는 반쪽 둘의 체력을 따로 보여 줌
	var bosses: Array = main.get_bosses()
	if bosses.size() == 1 and bosses[0].kind == "boss":
		var boss = bosses[0]
		c.draw_string(GameData.small_font, Vector2(362, 324), "대박 괴물", HORIZONTAL_ALIGNMENT_LEFT, -1, 10, Color("ff8090"))
		c.draw_rect(Rect2(290, 328, 200, 7), Color("1a1020"))
		c.draw_rect(Rect2(291, 329, 198 * boss.hp / boss.max_hp, 5), Color("b03060"))
		c.draw_rect(Rect2(390, 328, 1, 7), Color("e8d8b0"))   # 절반 표시 (여기서 쪼개짐)
	elif bosses.size() > 0:
		c.draw_string(GameData.small_font, Vector2(340, 324), "대박 괴물 — 반쪽 둘", HORIZONTAL_ALIGNMENT_LEFT, -1, 10, Color("ff8090"))
		for i in bosses.size():
			var b = bosses[i]
			var x := 290.0 + (0.0 if b.kind == "boss_l" else 104.0)
			c.draw_rect(Rect2(x, 328, 96, 7), Color("1a1020"))
			c.draw_rect(Rect2(x + 1, 329, 94 * b.hp / b.max_hp, 5), Color("b03060"))


# ---------- 보상 고르기 창 ----------
func _build_reward_panel() -> void:
	reward_panel = PanelContainer.new()
	reward_panel.position = Vector2(150, 80)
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
		# v0.10: 카드 위쪽에 아이콘 그림 (축복·궁극기·신·원소)
		var icon := Control.new()
		icon.set_anchors_preset(Control.PRESET_FULL_RECT)
		icon.mouse_filter = Control.MOUSE_FILTER_IGNORE
		var has_icon: bool = r.get("type", "") in ["boon", "ult", "ult_up", "mago", "bless_hp", "bless_power", "life", "drop"] or (r.get("type", "") == "shop_item" and r["item"].get("type", "") == "boon")
		icon.draw.connect(func(): Icons.draw_card_icon(icon, r, Vector2(76, 30)))
		btn.add_child(icon)
		var label := Label.new()
		label.text = r["title"] + "\n\n" + r["desc"]
		# v0.11: 설명이 길면 (보조 능력치 줄 등) 빈 줄을 빼고 글자를 조금 작게 → 카드 밖으로 안 넘치게
		if (r["title"] + r["desc"]).length() > 62:
			label.text = r["title"] + "\n" + r["desc"]
			label.add_theme_font_size_override("font_size", 11)
		label.autowrap_mode = TextServer.AUTOWRAP_WORD
		label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		label.set_anchors_preset(Control.PRESET_FULL_RECT)
		label.offset_left = 6
		label.offset_right = -6
		label.offset_top = 56 if has_icon else 8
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
	end_panel.position = Vector2(240, 110)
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


# ---------- 시작 마을 (v0.6) ----------
# 준비 화면 대신 걸어 다니는 마을. 사람에게 말을 걸면 이 창이 열려서
# 대사 + 그 사람이 도와주는 일(박씨 나무·장식·무기·기록)을 보여 줍니다.
var npc_open := ""          # 지금 대화 중인 사람 번호 ("" = 대화 안 함)
var npc_line := ""
var village_hint: Label
var ver_button: Button


func _build_hub_panel() -> void:
	hub_panel = PanelContainer.new()
	hub_panel.position = Vector2(150, 110)
	hub_panel.size = Vector2(480, 240)
	hub_panel.visible = false
	var bg := StyleBoxFlat.new()
	bg.bg_color = Color(0.07, 0.05, 0.09, 0.93)
	bg.border_color = Color("8a6a3a")
	bg.set_border_width_all(1)
	bg.set_content_margin_all(8)
	hub_panel.add_theme_stylebox_override("panel", bg)
	add_child(hub_panel)
	hub_box = VBoxContainer.new()
	hub_box.add_theme_constant_override("separation", 2)
	hub_panel.add_child(hub_box)
	village_hint = Label.new()
	village_hint.position = Vector2(0, 342)
	village_hint.size = Vector2(740, 14)
	village_hint.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	village_hint.add_theme_font_size_override("font_size", 10)
	village_hint.add_theme_color_override("font_color", Color("d8c8a0"))
	village_hint.visible = false
	add_child(village_hint)
	# 버전 글자 = 숨은 버튼: 빠르게 5번 누르면 개발자 모드가 켜지고 꺼짐
	ver_button = Button.new()
	ver_button.flat = true
	ver_button.text = GameData.VERSION
	ver_button.focus_mode = Control.FOCUS_NONE
	ver_button.position = Vector2(744, 340)
	ver_button.add_theme_font_size_override("font_size", 9)
	ver_button.add_theme_color_override("font_color", Color(1, 1, 1, 0.3))
	ver_button.pressed.connect(_on_version_tap)
	ver_button.visible = false
	add_child(ver_button)


func hide_hub() -> void:
	hub_panel.visible = false
	village_hint.visible = false
	ver_button.visible = false
	npc_open = ""


# 마을에 들어왔을 때: 위쪽 안내 글 + 오른쪽 아래 버전 글자
func show_hub() -> void:
	hub_panel.visible = false
	npc_open = ""
	village_hint.text = "시작 마을 · 박씨 %d · 신물 조각 %d · 영혼석 %d   —   사람들에게 말을 걸어 보세요. ㄷ자 길 끝의 박씨 덩굴을 타고 오르면 출발!" % [GameData.baksi, GameData.relic_shards, GameData.soul_gems]
	village_hint.visible = true
	ver_button.visible = true


# 마을 사람과 대화 창 열기
func show_npc(npc_id: String, line: String) -> void:
	npc_open = npc_id
	npc_line = line
	get_tree().paused = true
	_rebuild_npc()


func close_npc() -> void:
	hub_panel.visible = false
	npc_open = ""
	get_tree().paused = false
	show_hub()


func _rebuild_npc() -> void:
	for child in hub_box.get_children():
		hub_box.remove_child(child)
		child.queue_free()
	var info: Dictionary = VillageData.NPCS[npc_open]
	_hub_label("%s  ·  %s" % [info["name"], info["role"]], 12, info["color"].lightened(0.3))
	var l := Label.new()
	l.text = npc_line
	l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	l.custom_minimum_size = Vector2(460, 0)
	l.add_theme_font_size_override("font_size", 11)
	hub_box.add_child(l)
	for part in info["shop"]:
		match part:
			"hp", "power", "dash", "bloom", "coin":
				_tree_button(part)
			"decor":
				_decor_buttons()
			"weapons":
				_weapon_buttons()
			"stats":
				_stats_labels()
	if info["shop"].size() > 0 and info["shop"][0] != "stats":
		_hub_label("박씨 %d · 신물 조각 %d · 영혼석 %d" % [GameData.baksi, GameData.relic_shards, GameData.soul_gems], 9, Color("b0a8d0"))
	var row := HBoxContainer.new()
	hub_box.add_child(row)
	var more := Button.new()
	more.text = "더 이야기하기"
	more.add_theme_font_size_override("font_size", 10)
	more.pressed.connect(func():
		npc_line = VillageData.next_line(npc_open)
		_rebuild_npc())
	row.add_child(more)
	var close := Button.new()
	close.text = "닫기"
	close.add_theme_font_size_override("font_size", 10)
	close.pressed.connect(close_npc)
	row.add_child(close)
	close.call_deferred("grab_focus")
	hub_panel.size = Vector2(480, 0)   # 내용에 맞게 높이 자동
	hub_panel.visible = true


func _refresh_after_buy() -> void:
	Sfx.play("pick", 0.0)
	main.player.reset_stats()
	main.player.hp = main.player.max_hp
	_rebuild_npc()


func _tree_button(id: String) -> void:
	var node: Dictionary = GameData.BAKSI_TREE[id]
	var lv := GameData.tree_level(id)
	var text := "%s  %s  [%d/%d]" % [node["name"], node["desc"], lv, node["max"]]
	var can: bool = lv < node["max"] and GameData.baksi >= node["cost"]
	_hub_button(text + ("" if lv >= node["max"] else "  · 박씨 %d" % node["cost"]), can, func():
		GameData.buy_tree(id)
		_refresh_after_buy())


func _decor_buttons() -> void:
	for id in GameData.DECOR.keys():
		var d: Dictionary = GameData.DECOR[id]
		var owned: bool = id in GameData.owned_decor
		var text := "%s  %s  %s" % [d["name"], d["desc"], "(장착 중)" if owned else "· 영혼석 %d" % d["price"]]
		_hub_button(text, not owned and GameData.soul_gems >= d["price"], func():
			GameData.buy_decor(id)
			_refresh_after_buy())


func _weapon_buttons() -> void:
	for id in GameData.WEAPONS.keys():
		var w: Dictionary = GameData.WEAPONS[id]
		var text := ""
		var can := true
		if id in GameData.unlocked_weapons:
			text = "%s  %s  %s" % [w["name"], w["desc"], "(사용 중)" if GameData.weapon == id else "· 바꾸기"]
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
			_refresh_after_buy())


func _stats_labels() -> void:
	var lines := [
		"출발한 횟수  %d번" % GameData.runs,
		"쓰러진 횟수  %d번" % GameData.deaths,
		"보스 처치  %d번" % GameData.boss_kills,
		"최고 기록  %s" % ("보스 방" if GameData.best_room >= main.MAX_ROOMS else "방 %d / %d" % [GameData.best_room, main.MAX_ROOMS - 1]),
		"쓰러뜨린 적  %d마리" % GameData.total_kills,
		"모은 박씨 나무  %d칸" % _tree_total(),
	]
	for t in lines:
		_hub_label("  " + t, 11, Color("d0d0e0"))


func _tree_total() -> int:
	var n := 0
	for id in GameData.BAKSI_TREE.keys():
		n += GameData.tree_level(id)
	return n


var ver_taps := 0
var ver_last_ms := 0


func _on_version_tap() -> void:
	var now := Time.get_ticks_msec()
	ver_taps = ver_taps + 1 if now - ver_last_ms < 600 else 1
	ver_last_ms = now
	if ver_taps >= 5:
		ver_taps = 0
		main.dev.set_dev(not GameData.dev_mode)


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
