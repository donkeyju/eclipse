# touch_controls.gd
# ---------------------------------------------------------------
# 휴대폰(안드로이드)용 화면 버튼입니다. 터치 화면에서만 보입니다.
#   - 화면 왼쪽 절반: 가상 조이스틱 (누른 곳이 중심)
#   - 오른쪽 아래 동그라미: 공격 / 대시 / Q / E / R
# 버튼을 누르면 키보드를 누른 것과 똑같이 "입력 액션"을 눌러 줍니다.
# 그래서 player.gd 는 키보드인지 터치인지 신경 쓸 필요가 없습니다.
# ---------------------------------------------------------------
class_name TouchControls
extends CanvasLayer

# v0.11.2: 버튼과 조이스틱을 크게 + 그림처럼 (어두운 원판 + 금빛 테두리 + 스킬 색 테두리 + 쿨타임 표시)
const BUTTONS := [
	{"action": "attack",  "label": "공격", "pos": Vector2(714, 298), "r": 36.0},
	{"action": "dash",    "label": "대시", "pos": Vector2(636, 330), "r": 23.0},
	{"action": "skill_1", "label": "Q",    "pos": Vector2(636, 268), "r": 21.0},
	{"action": "skill_2", "label": "E",    "pos": Vector2(676, 226), "r": 21.0},
	{"action": "combo",   "label": "R",    "pos": Vector2(734, 216), "r": 21.0},
]
const STICK_R := 40.0            # 조이스틱 판 반지름 (예전 24)
const KNOB_R := 17.0             # 손잡이 반지름 (예전 8)
const STICK_HOME := Vector2(92, 270)   # 손을 떼고 있을 때 조이스틱이 쉬는 자리

var canvas: Control
var stick_finger := -1          # 조이스틱을 누르고 있는 손가락 번호
var stick_center := Vector2.ZERO
var stick_pos := Vector2.ZERO
var button_fingers := {}        # 손가락 번호 -> 누르고 있는 액션


func _ready() -> void:
	layer = 20
	process_mode = Node.PROCESS_MODE_ALWAYS   # 게임이 멈춰도(대화·보상) 숨김 처리가 돌게
	# 터치 화면이 없으면(PC) 숨김.
	visible = DisplayServer.is_touchscreen_available() or OS.get_environment("TOUCHSHOT") == "1"
	canvas = Control.new()
	canvas.set_anchors_preset(Control.PRESET_FULL_RECT)
	canvas.mouse_filter = Control.MOUSE_FILTER_IGNORE
	canvas.draw.connect(_on_draw)
	add_child(canvas)


func _input(event: InputEvent) -> void:
	if not visible or not canvas.visible:
		return
	if event is InputEventScreenTouch:
		# 터치 위치 (Godot가 이미 게임 화면 780x360 좌표로 바꿔서 줌)
		var pos: Vector2 = event.position
		if event.pressed:
			var hit_button := false
			for b in BUTTONS:
				if pos.distance_to(b["pos"]) < b["r"] + 6:
					Input.action_press(b["action"])
					button_fingers[event.index] = b["action"]
					hit_button = true
					break
			if not hit_button and pos.x < 320 and stick_finger == -1:
				stick_finger = event.index
				stick_center = pos
				stick_pos = pos
		else:
			if button_fingers.has(event.index):
				Input.action_release(button_fingers[event.index])
				button_fingers.erase(event.index)
			if event.index == stick_finger:
				stick_finger = -1
				_set_stick(Vector2.ZERO)
		canvas.queue_redraw()
	elif event is InputEventScreenDrag and event.index == stick_finger:
		stick_pos = event.position
		var v := (stick_pos - stick_center) / STICK_R
		_set_stick(v.limit_length(1.0))
		canvas.queue_redraw()


# 조이스틱 방향을 이동 액션의 "세기"로 넘겨줌
func _set_stick(v: Vector2) -> void:
	_press_strength("move_right", max(v.x, 0.0))
	_press_strength("move_left", max(-v.x, 0.0))
	_press_strength("move_down", max(v.y, 0.0))
	_press_strength("move_up", max(-v.y, 0.0))


func _press_strength(action: String, s: float) -> void:
	if s > 0.05:
		Input.action_press(action, s)
	else:
		Input.action_release(action)


# 대화창·보상 카드·끝 화면이 열려 있으면 조이스틱과 버튼을 숨김 (창 버튼을 가리지 않게)
func _blocked() -> bool:
	var main = get_parent()
	if main == null or not "hud" in main or main.hud == null:
		return false
	var h = main.hud
	return h.npc_open != "" or h.reward_panel.visible or h.end_panel.visible


func _process(_delta: float) -> void:
	if visible:
		var show := not _blocked()
		if canvas.visible != show:
			canvas.visible = show
			if not show and stick_finger != -1:
				stick_finger = -1
				_set_stick(Vector2.ZERO)
		canvas.queue_redraw()   # 쿨타임 표시가 계속 바뀌어서 매 프레임 다시 그림


# 버튼 하나의 테두리 색: 공격 = 금색, 대시 = 하늘색, Q·E·R = 지금 스킬의 원소 색
func _button_color(action: String) -> Color:
	var main = get_parent()
	var p = main.player if main != null and "player" in main else null
	match action:
		"attack": return Color("e8c060")
		"dash": return Color("9fd8ff")
		"skill_1":
			if p != null and p.q_element() != "":
				return GameData.ELEMENTS[p.q_element()]["color"]
			return Color("dfe8ff")
		"skill_2":
			if p != null and p.e_kind() != "moon_blade":
				return GameData.ELEMENTS[GameData.BOONS[p.e_kind()]["el"]]["color"]
			return Color("bfc8ff")
		"combo":
			if p != null and p.ult != "":
				return GameData.ULTIMATES[p.ult]["color"]
			return Color(0.45, 0.45, 0.5)
	return Color.WHITE


# 0 = 쓸 수 있음, 1 = 막 썼음
func _cooldown(action: String) -> float:
	var main = get_parent()
	if main == null or not "player" in main:
		return 0.0
	var p = main.player
	match action:
		"skill_1": return clampf(p.q_cd / p.Q_COOLDOWN, 0.0, 1.0)
		"skill_2": return 1.0 if p.e_ammo <= 0 else 0.0   # 달 조각이 없으면 어둡게
		"combo": return 1.0 if p.ult == "" else clampf(p.ult_cd / GameData.ULT_COOLDOWN, 0.0, 1.0)
		"dash": return 0.0 if p.dash_charges > 0 else 1.0
	return 0.0


func _on_draw() -> void:
	var f: Font = GameData.font
	for b in BUTTONS:
		var pressed: bool = b["action"] in button_fingers.values()
		var col := _button_color(b["action"])
		var c: Vector2 = b["pos"]
		var r: float = b["r"] * (0.94 if pressed else 1.0)
		# 그림자 → 어두운 원판 → 안쪽 무늬 원 → 바깥 테두리 (원소 색)
		canvas.draw_circle(c + Vector2(0, 2), r, Color(0, 0, 0, 0.35))
		canvas.draw_circle(c, r, Color(0.07, 0.05, 0.1, 0.62 if not pressed else 0.8))
		canvas.draw_circle(c, r * 0.72, Color(col, 0.1 if not pressed else 0.28))
		canvas.draw_arc(c, r * 0.72, 0, TAU, 32, Color(col, 0.35), 1.0)
		canvas.draw_arc(c, r, 0, TAU, 40, Color(col, 0.9), 2.0)
		# 쿨타임: 시계 방향으로 어둡게 덮였다가 걷힘
		var cd := _cooldown(b["action"])
		if cd > 0.0:
			var pts := PackedVector2Array([c])
			for k in 25:
				pts.append(c + Vector2.UP.rotated(TAU * cd * k / 24.0) * r)
			if pts.size() >= 3:
				canvas.draw_colored_polygon(pts, Color(0, 0, 0, 0.55))
		var size := 14 if b["action"] == "attack" else 12
		var label: String = b["label"]
		var main = get_parent()
		if b["action"] == "attack" and main != null and "state" in main and main.state == "hub":
			label = "말 걸기"   # 마을에서는 공격 버튼 = 말 걸기
			size = 12
		var w := f.get_string_size(label, HORIZONTAL_ALIGNMENT_LEFT, -1, size).x
		canvas.draw_string(f, c + Vector2(-w / 2 + 1, size * 0.4 + 1), label, HORIZONTAL_ALIGNMENT_LEFT, -1, size, Color(0, 0, 0, 0.7))
		canvas.draw_string(f, c + Vector2(-w / 2, size * 0.4), label, HORIZONTAL_ALIGNMENT_LEFT, -1, size, Color("f8f0e0") if cd <= 0.0 else Color(0.6, 0.6, 0.6))
	# 조이스틱: 손을 떼면 왼쪽 아래 제자리에 흐리게, 누르면 누른 곳에 진하게
	var active := stick_finger != -1
	var center: Vector2 = stick_center if active else STICK_HOME
	var a := 1.0 if active else 0.55
	canvas.draw_circle(center + Vector2(0, 2), STICK_R, Color(0, 0, 0, 0.3 * a))
	canvas.draw_circle(center, STICK_R, Color(0.07, 0.05, 0.1, 0.5 * a))
	canvas.draw_arc(center, STICK_R, 0, TAU, 48, Color(0.91, 0.75, 0.38, 0.8 * a), 2.0)
	canvas.draw_arc(center, STICK_R * 0.62, 0, TAU, 40, Color(0.91, 0.75, 0.38, 0.25 * a), 1.0)
	for k in 4:   # 네 방향 표시 (작은 삼각형)
		var d := Vector2.UP.rotated(TAU * k / 4.0)
		var tip := center + d * (STICK_R - 5.0)
		canvas.draw_colored_polygon(PackedVector2Array([tip, tip - d * 6.0 + d.orthogonal() * 4.0, tip - d * 6.0 - d.orthogonal() * 4.0]), Color(0.91, 0.75, 0.38, 0.6 * a))
	var knob := center + ((stick_pos - stick_center).limit_length(STICK_R) if active else Vector2.ZERO)
	# 손잡이: 달빛 보라 구슬 (아래 그림자 + 밝은 윗부분)
	canvas.draw_circle(knob + Vector2(0, 2), KNOB_R, Color(0, 0, 0, 0.35 * a))
	canvas.draw_circle(knob, KNOB_R, Color(0.42, 0.33, 0.6, 0.9 * a))
	canvas.draw_circle(knob + Vector2(-3, -3), KNOB_R * 0.6, Color(0.62, 0.52, 0.82, 0.9 * a))
	canvas.draw_circle(knob + Vector2(-5, -6), KNOB_R * 0.22, Color(0.9, 0.86, 1.0, 0.8 * a))
	canvas.draw_arc(knob, KNOB_R, 0, TAU, 32, Color(0.91, 0.75, 0.38, 0.9 * a), 1.5)
