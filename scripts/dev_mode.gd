# dev_mode.gd
# ---------------------------------------------------------------
# 개발자 모드 (테스트용 도구 모음)
#
# 켜는 방법 (숨은 버튼)
#   - 준비 화면 오른쪽 아래의 버전 글자(v0.6)를 빠르게 5번 누르기 → 켜짐 / 다시 5번 → 꺼짐
#   - (개발용 지름길) 웹 주소 끝 ?dev=1, PC 실행 옵션 --dev
# 켜져 있으면 오른쪽 위에 작은 "DEV" 버튼이 생기고, 누르면(또는 F1) 도구 창이 열립니다.
# 켠 상태는 저장되어 다음에 켜도 유지돼요. 일반(사용자) 모드에서는 아무것도 안 보여요.
#
# 도구 창에서 할 수 있는 것
#   무적 켜기/끄기, 지금 방 바로 깨기, 보스 방으로 가기, 스테이지 올리기(궁극기 시험용),
#   재화 넣기, 무기·장식 모두 열기, 궁극기 바로 열기, 스킬 레벨 마음대로 올리고 내리기
# ---------------------------------------------------------------
class_name DevMode
extends CanvasLayer

var main
var panel: PanelContainer
var badge: Label
var gear: Button
var skill_grid: GridContainer
var info: Label
var god_mode := false
var was_paused := false


static func wanted() -> bool:
	# 개발자 모드를 켜야 하는지 확인
	if OS.has_feature("web"):
		var q = JavaScriptBridge.eval("window.location.search", true)
		if q is String and "dev=1" in q:
			return true
	return "--dev" in OS.get_cmdline_user_args() or "--dev" in OS.get_cmdline_args() or OS.get_environment("ECLIPSE_DEV") == "1"


func _ready() -> void:
	layer = 50
	process_mode = Node.PROCESS_MODE_ALWAYS   # 게임이 멈춰 있어도 동작
	badge = Label.new()
	badge.position = Vector2(4, 312)
	badge.add_theme_font_size_override("font_size", 10)
	badge.add_theme_color_override("font_color", Color("ff60c0"))
	add_child(badge)
	gear = Button.new()   # 휴대폰에서도 누를 수 있는 도구 창 버튼
	gear.text = "DEV"
	gear.position = Vector2(738, 22)
	gear.focus_mode = Control.FOCUS_NONE
	gear.add_theme_font_size_override("font_size", 9)
	gear.add_theme_color_override("font_color", Color("ff60c0"))
	gear.pressed.connect(toggle)
	add_child(gear)
	_build_panel()
	_refresh_badge()


func _refresh_badge() -> void:
	badge.visible = GameData.dev_mode and god_mode
	badge.text = "무적"
	gear.visible = GameData.dev_mode


func _unhandled_input(event: InputEvent) -> void:
	if not (event is InputEventKey and event.pressed and not event.echo):
		return
	if event.keycode == KEY_F1 and GameData.dev_mode:
		toggle()


func set_dev(on: bool) -> void:
	GameData.dev_mode = on
	GameData.save_game()
	main.hud.show_message("개발자 모드 " + ("켜짐" if on else "꺼짐"), Color("ff60c0"))
	if not on:
		god_mode = false
		if panel.visible:
			toggle()
	_refresh_badge()


func toggle() -> void:
	panel.visible = not panel.visible
	if panel.visible:
		was_paused = get_tree().paused
		get_tree().paused = true
		_refresh()
	else:
		get_tree().paused = was_paused


func _process(_delta: float) -> void:
	if god_mode and is_instance_valid(main.player):
		main.player.hp = main.player.max_hp


# ---------- 화면 만들기 ----------
func _build_panel() -> void:
	panel = PanelContainer.new()
	panel.position = Vector2(90, 14)
	panel.size = Vector2(600, 330)
	panel.visible = false
	var bg := StyleBoxFlat.new()
	bg.bg_color = Color(0.06, 0.04, 0.08, 0.94)
	bg.border_color = Color("ff60c0")
	bg.set_border_width_all(1)
	bg.set_content_margin_all(8)
	panel.add_theme_stylebox_override("panel", bg)
	add_child(panel)
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 4)
	panel.add_child(v)

	var title := Label.new()
	title.text = "개발자 모드 (F1 닫기)"
	title.add_theme_color_override("font_color", Color("ff60c0"))
	v.add_child(title)
	info = Label.new()
	info.add_theme_font_size_override("font_size", 10)
	v.add_child(info)

	# 버튼 줄
	var row := HFlowContainer.new()
	v.add_child(row)
	var buttons := [
		["무적 켜기/끄기", _toggle_god],
		["방 바로 깨기", _clear_room],
		["보스 방으로", _go_boss],
		["스테이지 +1", _stage_up],
		["재화 넣기", _give_money],
		["무기·장식 모두 열기", _unlock_all],
		["궁극기 바로 열기", _unlock_ult],
		["스킬 모두 초기화", _reset_skills],
	]
	for b in buttons:
		row.add_child(_button(b[0], b[1]))

	# 스킬 레벨 표 (스크롤)
	var scroll := ScrollContainer.new()
	scroll.custom_minimum_size = Vector2(580, 200)
	v.add_child(scroll)
	skill_grid = GridContainer.new()
	skill_grid.columns = 4
	skill_grid.add_theme_constant_override("h_separation", 6)
	scroll.add_child(skill_grid)


func _button(text: String, cb: Callable) -> Button:
	var b := Button.new()
	b.text = text
	b.add_theme_font_size_override("font_size", 10)
	b.pressed.connect(func(): cb.call(); _refresh())
	return b


func _refresh() -> void:
	_refresh_badge()
	var p = main.player
	info.text = "상태: %s · 방 %d · 스테이지 %d (궁극기는 스테이지 %d부터) · 엽전 %d · 박씨 %d · 영혼석 %d · 신물 조각 %d" % [
		main.state, main.room, main.stage, GameData.ULT_MIN_STAGE, main.coins, GameData.baksi, GameData.soul_gems, GameData.relic_shards]
	for c in skill_grid.get_children():
		c.queue_free()
	# 스킬마다: [원소색 이름 LvN] [-] [+] [Lv5]
	for id in GameData.BOONS.keys():
		var b: Dictionary = GameData.BOONS[id]
		var name_l := Label.new()
		name_l.text = "%s (%s) Lv%d" % [b["name"], b["branch"], p.lv(id)]
		name_l.custom_minimum_size = Vector2(170, 0)
		name_l.add_theme_font_size_override("font_size", 10)
		name_l.add_theme_color_override("font_color", GameData.ELEMENTS[b["el"]]["color"])
		skill_grid.add_child(name_l)
		skill_grid.add_child(_button(" - ", _set_lv.bind(id, -1)))
		skill_grid.add_child(_button(" + ", _set_lv.bind(id, 1)))
		skill_grid.add_child(_button("Lv5", _set_lv.bind(id, 5)))


# ---------- 버튼이 하는 일 ----------
func _set_lv(id: String, change: int) -> void:
	var p = main.player
	var n: int = 5 if change == 5 else clampi(p.lv(id) + change, 0, 5)
	if n == 0:
		p.boons.erase(id)
	else:
		p.boons[id] = n
	if id == "water_veil":
		p.shield = 0 if n == 0 else 1 + int((n - 1) / 2)


func _toggle_god() -> void:
	god_mode = not god_mode


func _clear_room() -> void:
	if main.state != "fight":
		return
	main.wave = 99   # 남은 파도 없음 → 적이 다 사라지면 방 클리어
	for e in get_tree().get_nodes_in_group("enemies"):
		e.die()


func _go_boss() -> void:
	if main.state in ["hub", "dead", "victory", "boss_reward"]:
		return
	if panel.visible:
		toggle()
	main.dev_jump_to_boss()


func _stage_up() -> void:
	main.stage += 1
	main.check_ult_evolve()


func _give_money() -> void:
	main.add_coins(200)
	GameData.baksi += 10
	GameData.soul_gems += 300
	GameData.relic_shards += 2
	GameData.save_game()


func _unlock_all() -> void:
	for w in GameData.WEAPONS.keys():
		if not w in GameData.unlocked_weapons:
			GameData.unlocked_weapons.append(w)
	for d in GameData.DECOR.keys():
		if not d in GameData.owned_decor:
			GameData.owned_decor.append(d)
	GameData.save_game()


func _unlock_ult() -> void:
	# 스테이지 조건을 맞추고, 불·번개 스킬 하나씩 Lv5 → 궁극기 바로 지급
	var p = main.player
	main.stage = maxi(main.stage, GameData.ULT_MIN_STAGE)
	p.boons["fire_ball"] = 5
	p.boons["bolt_spear"] = 5
	var key: String = p.ult_ready_key()
	if key != "" and p.ult == "":
		p.ult = key
		p.ult_level = 1


func _reset_skills() -> void:
	var p = main.player
	p.boons.clear()
	p.ult = ""
	p.ult_level = 0
	p.shield = 0
