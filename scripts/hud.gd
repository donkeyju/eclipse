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
	message_label.position = Vector2(0, 54)
	message_label.size = Vector2(780, 20)
	message_label.add_theme_font_size_override("font_size", 12)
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

# ===== v0.16 스킬 칸 틀 =====
const SLOT_ORDER := ["attack", "q", "e", "dash", "passive"]
const SLOT_NAMES := {"attack": "평타", "q": "Q 평타 스킬", "e": "E 발사 스킬", "dash": "대시", "passive": "항상"}
var slot_hold := ""          # 지금 누르고 있는 칸 ("" = 안 누름)


func slot_center(i: int) -> Vector2:
	return Vector2(22 + i * 32, 56)


# 이 칸의 스킬들. 칸 원소를 정하는 핵심 스킬이 맨 앞, 그다음은 레벨 높은 순
func slot_ids(slot: String) -> Array:
	var p = main.player
	var ids := []
	for id in p.boons.keys():
		if GameData.BOONS[id]["slot"] == slot:
			ids.append(id)
	ids.sort_custom(func(a, b):
		var ca: bool = main.is_core_boon(a)
		var cb: bool = main.is_core_boon(b)
		if ca != cb:
			return ca
		return p.boons[a] > p.boons[b])
	return ids


# 틀 위를 누르고 있는 동안 설명 (마우스·터치 모두)
func _input(event: InputEvent) -> void:
	if main == null or main.player == null or main.state == "hub":
		return
	var pressed := false
	var released := false
	var pos := Vector2.ZERO
	if event is InputEventScreenTouch:
		pressed = event.pressed
		released = not event.pressed
		pos = event.position
	elif event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT:
		pressed = event.pressed
		released = not event.pressed
		pos = event.position
	else:
		return
	pos = draw_layer.get_global_transform_with_canvas().affine_inverse() * pos
	if pressed:
		for i in SLOT_ORDER.size():
			if pos.distance_to(slot_center(i)) < 15.0:
				slot_hold = SLOT_ORDER[i]
				get_viewport().set_input_as_handled()   # 틀을 누른 건 공격으로 치지 않음
				return
	elif released and slot_hold != "":
		slot_hold = ""


func _draw_slot_tip(c: Control, slot: String) -> void:
	var sf: Font = GameData.small_font
	var p = main.player
	var ids := slot_ids(slot)
	var lines := []
	if ids.is_empty():
		lines.append(["%s 칸: 아직 비어 있어요" % SLOT_NAMES[slot], Color("c0b8c8")])
	else:
		lines.append(["%s 칸" % SLOT_NAMES[slot], Color("f0e0c0")])
		for id in ids:
			var b: Dictionary = GameData.BOONS[id]
			var col: Color = GameData.ELEMENTS[b["el"]]["color"]
			var lvl: int = p.boons[id]
			var desc: String = b["desc"]
			if "%d" in desc:
				desc = desc % (b["per"] * lvl)
			lines.append(["%s Lv%d (%s)" % [GameData.weapon_words(b["name"]), lvl, GameData.ELEMENTS[b["el"]]["name"]], col.lightened(0.2)])
			for dl in GameData.weapon_words(desc).split("\n"):
				lines.append(["  " + dl, Color("d8d0e0")])
	var w := 10.0
	for l in lines:
		w = maxf(w, sf.get_string_size(l[0], HORIZONTAL_ALIGNMENT_LEFT, -1, 9).x)
	var rect := Rect2(4, 80, w + 12, lines.size() * 11 + 8)
	_panel(c, rect, 0.92)
	for i in lines.size():
		c.draw_string(sf, Vector2(10, 92 + i * 11), lines[i][0], HORIZONTAL_ALIGNMENT_LEFT, -1, 9, lines[i][1])

func _build_fullscreen_button() -> void:
	fs_button = Button.new()
	fs_button.add_theme_font_size_override("font_size", 9)
	fs_button.position = Vector2(728, 26)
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
	_draw_message_banner(c)
	if main.state == "hub":
		if npc_open == "":
			_draw_village_hud(c)
		return   # 마을에서는 전투 정보를 숨김
	var sf: Font = GameData.small_font
	# --- 왼쪽 위: 체력 판 (체력바 + 대시 칸 + 목숨) ---
	_panel(c, Rect2(4, 4, 172, 31))
	var hp_ratio := clampf(p.hp / p.max_hp, 0.0, 1.0)
	c.draw_rect(Rect2(10, 9, 122, 10), Color("1a0c14"))
	c.draw_rect(Rect2(11, 10, 120 * hp_ratio, 8), Color("b83048"))
	c.draw_rect(Rect2(11, 10, 120 * hp_ratio, 2), Color("e8687a"))   # 윗줄 반짝임
	c.draw_string(sf, Vector2(137, 18), "%d/%d" % [int(p.hp), int(p.max_hp)], HORIZONTAL_ALIGNMENT_LEFT, -1, 9, Color("f0d8d8"))
	var x := 10.0
	for i in p.dash_max():
		c.draw_rect(Rect2(x, 24, 8, 5), Color("9fd8ff") if i < p.dash_charges else Color("2a3040"))
		x += 10.0
	x += 4.0
	for i in p.lives:   # 목숨 = 작은 하트
		_heart(c, Vector2(x + 4, 27), Color("ffb0c8"))
		x += 10.0
	if p.shield > 0:
		c.draw_string(sf, Vector2(x + 2, 30), "물 장막 %d" % p.shield, HORIZONTAL_ALIGNMENT_LEFT, -1, 9, Color("a8d0ff"))
	# --- v0.13 3장: 햇볕 열기 막대 (가운데 위, 장·방 표 아래) ---
	if main.room_map.theme == "s3":
		var hr: float = p.heat / 100.0
		var shade: bool = main.room_map.in_shade(p.position)
		_panel(c, Rect2(330, 25, 120, 13))
		c.draw_rect(Rect2(358, 29, 88, 5), Color("1a0c0c"))
		var hc := Color("e8892e").lerp(Color("ff3a1a"), hr)
		if hr > 0.8 and int(Time.get_ticks_msec() / 120) % 2 == 0:
			hc = Color("ffd070")   # 거의 찼으면 깜빡임
		c.draw_rect(Rect2(358, 29, 88 * hr, 5), hc)
		c.draw_string(sf, Vector2(334, 35), "그늘" if shade else "열기", HORIZONTAL_ALIGNMENT_LEFT, -1, 9, Color("a8c8e8") if shade else Color("f2c46a"))
	# --- 가운데 위: 몇 장 · 몇 번째 방 ---
	var room_txt: String = "보스 방" if main.room >= main.MAX_ROOMS else "방 %d / %d" % [max(main.room, 1), main.MAX_ROOMS - 1]
	if main.elite_room:
		room_txt += " · 엘리트"
	var plaque := "%d장  %s" % [main.stage, room_txt]
	var pw := GameData.font.get_string_size(plaque, HORIZONTAL_ALIGNMENT_LEFT, -1, 11).x
	_panel(c, Rect2(390 - pw / 2 - 12, 4, pw + 24, 18))
	c.draw_string(GameData.font, Vector2(390 - pw / 2, 17), plaque, HORIZONTAL_ALIGNMENT_LEFT, -1, 11, Color("f0e0c0"))
	# --- 오른쪽 위: 엽전 · 영혼석 ---
	_currency_chips(c, [["coin", main.coins], ["gem", GameData.soul_gems]])
	# --- 왼쪽: v0.16 스킬 칸 틀 5개 (체력바 밑) ---
	#   평타 동그라미 · Q 마름모 · E 오각형 · 대시 방패 · 항상 네모
	#   가진 스킬이 있으면 아이콘 + 레벨 점, 없으면 빈 틀 → 아직 못 채운 칸이 한눈에 보임
	#   한 칸에 여러 개면 가장 중요한 것(칸 원소를 정하는 스킬, 없으면 레벨 높은 것)을 크게 + "+N"
	#   틀을 누르고 있는 동안 그 칸 스킬들의 설명이 뜸 (slot_hold)
	_panel(c, Rect2(4, 39, SLOT_ORDER.size() * 32 + 6, 38), 0.45)
	for si in SLOT_ORDER.size():
		var slot: String = SLOT_ORDER[si]
		var sc := slot_center(si)
		var ids := slot_ids(slot)
		if ids.is_empty():
			var pts := Icons._frame_points(slot, sc, 11.0)
			pts.append(pts[0])
			c.draw_polyline(pts, Color(1, 1, 1, 0.25), 1.0)
			var lab: String = {"attack": "평", "q": "Q", "e": "E", "dash": "대", "passive": "항"}[slot]
			c.draw_string(sf, sc + Vector2(-4, 4), lab, HORIZONTAL_ALIGNMENT_LEFT, -1, 9, Color(1, 1, 1, 0.3))
		else:
			var main_id: String = ids[0]
			Icons.draw_boon(c, main_id, sc, 22.0)
			var col0: Color = GameData.ELEMENTS[GameData.BOONS[main_id]["el"]]["color"]
			for k in 5:   # 레벨 점
				c.draw_rect(Rect2(sc.x - 12 + k * 5, sc.y + 15, 3, 2), col0 if k < p.boons[main_id] else Color(1, 1, 1, 0.12))
			if ids.size() > 1:
				c.draw_string(sf, sc + Vector2(7, -6), "+%d" % (ids.size() - 1), HORIZONTAL_ALIGNMENT_LEFT, -1, 8, Color("f0e0c0"))
		if slot_hold == slot:
			var hp2 := Icons._frame_points(slot, sc, 13.5)
			hp2.append(hp2[0])
			c.draw_polyline(hp2, Color("ffe14d"), 1.0)
	var by := 88.0
	# 마고할미 저주 (보라색)
	for cid in main.curses.keys():
		var left: int = main.curses[cid]
		var txt := "저주: %s" % MagoData.CURSES[cid]["name"] + ("" if left < 0 else " (방 %d)" % left)
		c.draw_string(sf, Vector2(9, by), txt, HORIZONTAL_ALIGNMENT_LEFT, -1, 9, Color("c0a0e0"))
		by += 11.0

	if slot_hold != "":
		_draw_slot_tip(c, slot_hold)
	# 스킬 칸 (화면 아래 왼쪽): Q 평타 스킬 / E 발사 스킬 / R 궁극기
	var e_names := {"moon_blade": "월광 표창"}
	var e_cols := {"moon_blade": Color("bfc8ff")}
	for k in p.E_KINDS:   # v0.11: E 스킬 이름·색은 축복 표에서
		e_names[k] = GameData.BOONS[k]["name"]
		e_cols[k] = GameData.ELEMENTS[GameData.BOONS[k]["el"]]["color"]
	var ael: String = p.q_element()
	var q_col: Color = Color("dfe8ff") if ael == "" else GameData.ELEMENTS[ael]["color"]
	var slots_info := [
		["Q", GameData.WEAPONS[GameData.weapon]["q_name"], q_col, p.q_cd / p.Q_COOLDOWN],
		["E", e_names[p.e_kind()], e_cols[p.e_kind()], 1.0 if p.e_ammo <= 0 else 0.0],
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
		if info[0] == "E":   # v0.16 달 조각: 상자 위에 작은 초승달 칸 (들고 있으면 밝게)
			for k in p.E_MAX:
				var mc := pos + Vector2(5 + k * 12, -5)
				c.draw_circle(mc, 3.5, Color("e8e4c0") if k < p.e_ammo else Color(1, 1, 1, 0.15))
				c.draw_circle(mc + Vector2(1.6, -0.9), 3.0, Color("1a1020"))

	# 보스 체력바
	# v0.11: 대박 괴물. 쪼개진 뒤에는 반쪽 둘의 체력을 따로 보여 줌
	var bosses: Array = main.get_bosses()
	if bosses.size() == 1 and bosses[0].kind == "boss":
		var boss = bosses[0]
		c.draw_string(GameData.small_font, Vector2(362, 324), "대박 괴물", HORIZONTAL_ALIGNMENT_LEFT, -1, 10, Color("ff8090"))
		c.draw_rect(Rect2(290, 328, 200, 7), Color("1a1020"))
		c.draw_rect(Rect2(291, 329, 198 * boss.hp / boss.max_hp, 5), Color("b03060"))
		c.draw_rect(Rect2(390, 328, 1, 7), Color("e8d8b0"))   # 절반 표시 (여기서 쪼개짐)
	elif bosses.size() == 1 and bosses[0].kind == "second_sun":
		# v0.13 3장 보스
		var sb = bosses[0]
		c.draw_string(GameData.small_font, Vector2(360, 324), "두 번째 해", HORIZONTAL_ALIGNMENT_LEFT, -1, 10, Color("ff8a3a"))
		c.draw_rect(Rect2(290, 328, 200, 7), Color("1a1020"))
		c.draw_rect(Rect2(291, 329, 198 * sb.hp / sb.max_hp, 5), Color("d0561c"))
		if sb.spots > 0:
			c.draw_string(GameData.small_font, Vector2(496, 336), "흑점 %d" % sb.spots, HORIZONTAL_ALIGNMENT_LEFT, -1, 9, Color("ffd070"))
	elif bosses.size() > 0 and bosses[0].kind in ["sun_gen", "moon_gen"]:
		# v0.12 2장: 해문장·달문장 체력을 나란히
		c.draw_string(GameData.small_font, Vector2(318, 324), "궁전 수문장 — 해문장 · 달문장", HORIZONTAL_ALIGNMENT_LEFT, -1, 10, Color("ffd070"))
		for b in bosses:
			var gx := 290.0 if b.kind == "sun_gen" else 394.0
			var col := Color("d0602a") if b.kind == "sun_gen" else Color("5aa0d8")
			c.draw_rect(Rect2(gx, 328, 96, 7), Color("1a1020"))
			c.draw_rect(Rect2(gx + 1, 329, 94 * b.hp / b.max_hp, 5), col)
	elif bosses.size() > 0:
		c.draw_string(GameData.small_font, Vector2(340, 324), "대박 괴물 — 반쪽 둘", HORIZONTAL_ALIGNMENT_LEFT, -1, 10, Color("ff8090"))
		for i in bosses.size():
			var b = bosses[i]
			var bx := 290.0 + (0.0 if b.kind == "boss_l" else 104.0)
			c.draw_rect(Rect2(bx, 328, 96, 7), Color("1a1020"))
			c.draw_rect(Rect2(bx + 1, 329, 94 * b.hp / b.max_hp, 5), Color("b03060"))



# ---------- v0.11.2 화면 꾸미기 도우미 ----------
# 반투명 어두운 판 + 금빛 테두리 한 줄 (모든 상태 판이 같은 모양)
func _panel(c: Control, r: Rect2, alpha: float = 0.72) -> void:
	c.draw_rect(r, Color(0.06, 0.04, 0.08, alpha))
	c.draw_rect(r, Color(0.55, 0.42, 0.24, alpha * 0.9), false, 1.0)


func _heart(c: Control, at: Vector2, col: Color) -> void:
	c.draw_circle(at + Vector2(-2, -1), 2.2, col)
	c.draw_circle(at + Vector2(2, -1), 2.2, col)
	c.draw_colored_polygon(PackedVector2Array([at + Vector2(-4.2, -0.5), at + Vector2(4.2, -0.5), at + Vector2(0, 4)]), col)


# 재화 아이콘 (엽전 = 구멍 뚫린 동전, 영혼석 = 보라 마름모, 박씨 = 연두 씨앗, 신물 = 금 조각)
func _money_icon(c: Control, kind: String, at: Vector2) -> void:
	match kind:
		"coin":
			c.draw_circle(at, 4.0, Color("e8b83a"))
			c.draw_rect(Rect2(at - Vector2(1, 1), Vector2(2, 2)), Color("3a2a10"))
		"gem":
			c.draw_colored_polygon(PackedVector2Array([at + Vector2(0, -4), at + Vector2(4, 0), at + Vector2(0, 4), at + Vector2(-4, 0)]), Color("b9a0ff"))
		"seed":
			c.draw_circle(at, 3.2, Color("c8e070"))
			c.draw_rect(Rect2(at + Vector2(-0.5, -5), Vector2(1, 2)), Color("7a9a40"))
		"shard":
			c.draw_colored_polygon(PackedVector2Array([at + Vector2(-3, 3), at + Vector2(0, -4), at + Vector2(3, 2)]), Color("ffd25a"))


const MONEY_COLS := {"coin": Color("e8c060"), "gem": Color("c8b8ff"), "seed": Color("d0e890"), "shard": Color("ffe090")}

# 오른쪽 위 재화 칩들: [[종류, 값], ...]
func _currency_chips(c: Control, items: Array) -> void:
	var sf: Font = GameData.small_font
	var w := 0.0
	for it in items:
		w += 14.0 + sf.get_string_size(str(it[1]), HORIZONTAL_ALIGNMENT_LEFT, -1, 10).x + 10.0
	var x := 776.0 - w - 6.0
	_panel(c, Rect2(x - 4, 4, w + 8, 18))
	for it in items:
		_money_icon(c, it[0], Vector2(x + 6, 13))
		var t := str(it[1])
		c.draw_string(sf, Vector2(x + 14, 17), t, HORIZONTAL_ALIGNMENT_LEFT, -1, 10, MONEY_COLS[it[0]])
		x += 14.0 + sf.get_string_size(t, HORIZONTAL_ALIGNMENT_LEFT, -1, 10).x + 10.0


# 알림 글 뒤에 깔리는 띠 (가운데가 진하고 양 끝이 흐려짐)
func _draw_message_banner(c: Control) -> void:
	var a: float = message_label.modulate.a
	if a <= 0.01 or message_label.text == "":
		return
	var w := GameData.font.get_string_size(message_label.text, HORIZONTAL_ALIGNMENT_LEFT, -1, 12).x + 60.0
	var x0 := 390.0 - w / 2.0
	var y0 := message_label.position.y - 3.0
	var h := 22.0
	var steps := 12
	for i in steps:
		var t := float(i) / steps
		var edge := minf(t, 1.0 - t) * 2.0   # 0 (끝) → 1 (가운데)
		c.draw_rect(Rect2(x0 + w * t, y0, w / steps + 1.0, h), Color(0.05, 0.03, 0.07, 0.8 * a * clampf(edge * 2.5, 0.0, 1.0)))
	c.draw_line(Vector2(390 - w * 0.35, y0), Vector2(390 + w * 0.35, y0), Color(0.75, 0.58, 0.3, 0.6 * a), 1.0)
	c.draw_line(Vector2(390 - w * 0.35, y0 + h), Vector2(390 + w * 0.35, y0 + h), Color(0.75, 0.58, 0.3, 0.6 * a), 1.0)


# 마을 화면: 왼쪽 위 = 마을 이름 + 영구 재화, 아래 가운데 = 지금 할 일
func _draw_village_hud(c: Control) -> void:
	var sf: Font = GameData.small_font
	_panel(c, Rect2(4, 4, 124, 18))
	c.draw_string(GameData.font, Vector2(12, 17), "시작 마을", HORIZONTAL_ALIGNMENT_LEFT, -1, 11, Color("f0e0c0"))
	c.draw_string(sf, Vector2(70, 17), "%d번째 출발" % (GameData.runs + 1), HORIZONTAL_ALIGNMENT_LEFT, -1, 9, Color("a89880"))
	_currency_chips(c, [["seed", GameData.baksi], ["shard", GameData.relic_shards], ["gem", GameData.soul_gems]])
	# 할 일 띠
	var goal := "박씨 덩굴을 타고 1장으로"
	var sub := "ㄷ자 길 끝 · 마을 사람에게 다가가 [공격]으로 말 걸기"
	var gw := maxf(GameData.font.get_string_size(goal, HORIZONTAL_ALIGNMENT_LEFT, -1, 11).x + 40.0, sf.get_string_size(sub, HORIZONTAL_ALIGNMENT_LEFT, -1, 9).x) + 28.0
	var r := Rect2(390 - gw / 2, 322, gw, 32)
	_panel(c, r)
	c.draw_string(sf, Vector2(r.position.x + 12, 336), "목표", HORIZONTAL_ALIGNMENT_LEFT, -1, 9, Color("ffe14d"))
	c.draw_string(GameData.font, Vector2(r.position.x + 40, 337), goal, HORIZONTAL_ALIGNMENT_LEFT, -1, 11, Color("f0e8d0"))
	c.draw_string(sf, Vector2(r.position.x + 40, 349), sub, HORIZONTAL_ALIGNMENT_LEFT, -1, 9, Color("a89880"))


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
		# 카드가 많으면 (원소 버리기 목록 등) 폭을 줄여 화면에 다 들어가게
		btn.custom_minimum_size = Vector2(minf(152.0, 720.0 / rewards.size() - 6.0), 172)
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
		label.text = GameData.weapon_words(r["title"] + "\n\n" + r["desc"])   # v0.14: 무기에 맞춰 낱말 바꾸기
		# v0.11: 설명이 길면 (보조 능력치 줄 등) 빈 줄을 빼고 글자를 조금 작게 → 카드 밖으로 안 넘치게
		if (r["title"] + r["desc"]).length() > 62:
			label.text = GameData.weapon_words(r["title"] + "\n" + r["desc"])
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
var npc_face: Control
var npc_text: Label
var type_tween: Tween
var ver_button: Button


func _build_hub_panel() -> void:
	# v0.11.2 대화창: 화면 아래에 붙은 넓은 창 = 왼쪽 얼굴 그림 + 이름표 + 대사(한 글자씩) + 할 수 있는 일 + 버튼
	hub_panel = PanelContainer.new()
	hub_panel.position = Vector2(16, 230)
	hub_panel.size = Vector2(748, 0)
	hub_panel.visible = false
	var bg := StyleBoxFlat.new()
	bg.bg_color = Color(0.06, 0.04, 0.08, 0.95)
	bg.border_color = Color("8a6a3a")
	bg.set_border_width_all(1)
	bg.border_width_top = 2
	bg.set_corner_radius_all(3)
	bg.set_content_margin_all(8)
	hub_panel.add_theme_stylebox_override("panel", bg)
	add_child(hub_panel)
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 10)
	hub_panel.add_child(row)
	npc_face = Control.new()
	npc_face.custom_minimum_size = Vector2(72, 72)
	npc_face.size_flags_vertical = Control.SIZE_SHRINK_BEGIN
	npc_face.draw.connect(_draw_npc_face)
	row.add_child(npc_face)
	hub_box = VBoxContainer.new()
	hub_box.add_theme_constant_override("separation", 3)
	hub_box.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	row.add_child(hub_box)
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
	village_hint.visible = false   # v0.11.2: 할 일은 아래 가운데 띠로 그림 (_draw_village_hud)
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
	# 이름표: 이름(사람 색) + 하는 일(작게)
	var name_row := HBoxContainer.new()
	name_row.add_theme_constant_override("separation", 8)
	hub_box.add_child(name_row)
	var nm := Label.new()
	nm.text = info["name"]
	nm.add_theme_font_size_override("font_size", 13)
	nm.add_theme_color_override("font_color", info["color"].lightened(0.35))
	name_row.add_child(nm)
	var role := Label.new()
	role.text = info["role"]
	role.add_theme_font_size_override("font_size", 9)
	role.add_theme_color_override("font_color", Color("a89880"))
	role.size_flags_vertical = Control.SIZE_SHRINK_END
	name_row.add_child(role)
	# 대사: 한 글자씩 나타남 (더 이야기하기를 누르면 바로 끝까지)
	npc_text = Label.new()
	npc_text.text = npc_line
	npc_text.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	npc_text.custom_minimum_size = Vector2(620, 30)
	npc_text.add_theme_font_size_override("font_size", 12)
	npc_text.add_theme_color_override("font_color", Color("f0e8d8"))
	npc_text.visible_ratio = 0.0
	hub_box.add_child(npc_text)
	if type_tween != null:
		type_tween.kill()
	type_tween = create_tween()
	type_tween.tween_property(npc_text, "visible_ratio", 1.0, clampf(npc_line.length() * 0.025, 0.2, 1.6))
	var sep := HSeparator.new()
	sep.add_theme_constant_override("separation", 4)
	if info["shop"].size() > 0:
		hub_box.add_child(sep)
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
	# 아래 줄: 왼쪽 = 가진 재화, 오른쪽 = 버튼
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 6)
	hub_box.add_child(row)
	if info["shop"].size() > 0 and info["shop"][0] != "stats":
		var money := Label.new()
		money.text = "박씨 %d   신물 조각 %d   영혼석 %d" % [GameData.baksi, GameData.relic_shards, GameData.soul_gems]
		money.add_theme_font_size_override("font_size", 9)
		money.add_theme_color_override("font_color", Color("b0a8d0"))
		row.add_child(money)
	var gap := Control.new()
	gap.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	row.add_child(gap)
	var more := Button.new()
	more.text = "▶ 더 이야기하기"
	more.add_theme_font_size_override("font_size", 10)
	more.pressed.connect(func():
		# 아직 글자가 나오는 중이면 먼저 끝까지 보여 줌
		if npc_text != null and npc_text.visible_ratio < 1.0:
			if type_tween != null:
				type_tween.kill()
			npc_text.visible_ratio = 1.0
			return
		npc_line = VillageData.next_line(npc_open)
		_rebuild_npc())
	row.add_child(more)
	var close := Button.new()
	close.text = "닫기"
	close.add_theme_font_size_override("font_size", 10)
	close.pressed.connect(close_npc)
	row.add_child(close)
	close.call_deferred("grab_focus")
	hub_panel.size = Vector2(748, 0)   # 내용에 맞게 높이 자동
	hub_panel.visible = true
	npc_face.queue_redraw()
	_place_dialog.call_deferred()


# 대화창을 화면 아래에 붙임 (높이가 내용마다 달라서 그린 뒤에 자리를 잡음)
func _place_dialog() -> void:
	hub_panel.size = Vector2(748, 0)
	hub_panel.position = Vector2(16, 354 - hub_panel.get_combined_minimum_size().y)


# 대화창 왼쪽 얼굴 칸: 마을에 서 있는 모습을 3배로 크게 (임시 그림)
func _draw_npc_face() -> void:
	if npc_open == "":
		return
	var info: Dictionary = VillageData.NPCS[npc_open]
	var c := npc_face
	var body: Color = info["color"]
	c.draw_rect(Rect2(0, 0, 72, 72), body.darkened(0.82))
	c.draw_rect(Rect2(0, 52, 72, 20), body.darkened(0.7))
	c.draw_rect(Rect2(0, 0, 72, 72), body.darkened(0.3), false, 1.0)
	if npc_open == "6":
		var tex: Texture2D = RoomMap.tex["prop3"]
		var sc := 64.0 / maxf(tex.get_height(), 1.0)
		c.draw_texture_rect(tex, Rect2(36 - tex.get_width() * sc / 2, 70 - tex.get_height() * sc, tex.get_width() * sc, tex.get_height() * sc), false)
		return
	var o := Vector2(36, 68)
	var k := 1.95
	c.draw_colored_polygon(PackedVector2Array([o + Vector2(-8, 2) * k, o + Vector2(8, 2) * k, o + Vector2(5, -18) * k, o + Vector2(-5, -18) * k]), body.darkened(0.2))
	c.draw_rect(Rect2(o + Vector2(-5, -18) * k, Vector2(10, 3) * k), body)
	c.draw_circle(o + Vector2(0, -23) * k, 5.0 * k, Color("f0d0b0"))
	c.draw_rect(Rect2(o + Vector2(-6, -30) * k, Vector2(12, 4) * k), info["hat"])
	c.draw_rect(Rect2(o + Vector2(-2, -24) * k, Vector2(1, 1) * k), Color.BLACK)
	c.draw_rect(Rect2(o + Vector2(2, -24) * k, Vector2(1, 1) * k), Color.BLACK)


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
			if not GameData.weapon_boss_ok(id):
				text += " · %d장 보스를 쓰러뜨린 뒤" % w["need_boss"]
			can = GameData.relic_shards >= w["shards"] and GameData.weapon_boss_ok(id)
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
