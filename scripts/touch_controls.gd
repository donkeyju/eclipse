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

const BUTTONS := [
	{"action": "attack",  "label": "공격", "pos": Vector2(590, 310), "r": 26.0},
	{"action": "dash",    "label": "대시", "pos": Vector2(534, 332), "r": 18.0},
	{"action": "skill_1", "label": "Q",    "pos": Vector2(540, 276), "r": 15.0},
	{"action": "skill_2", "label": "E",    "pos": Vector2(580, 254), "r": 15.0},
	{"action": "combo",   "label": "R",    "pos": Vector2(618, 262), "r": 15.0},
]

var canvas: Control
var stick_finger := -1          # 조이스틱을 누르고 있는 손가락 번호
var stick_center := Vector2.ZERO
var stick_pos := Vector2.ZERO
var button_fingers := {}        # 손가락 번호 -> 누르고 있는 액션


func _ready() -> void:
	layer = 20
	# 터치 화면이 없으면(PC) 숨김.
	visible = DisplayServer.is_touchscreen_available()
	canvas = Control.new()
	canvas.set_anchors_preset(Control.PRESET_FULL_RECT)
	canvas.mouse_filter = Control.MOUSE_FILTER_IGNORE
	canvas.draw.connect(_on_draw)
	add_child(canvas)


func _input(event: InputEvent) -> void:
	if not visible:
		return
	if event is InputEventScreenTouch:
		# 터치 위치 (Godot가 이미 게임 화면 640x360 좌표로 바꿔서 줌)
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
		var v := (stick_pos - stick_center) / 24.0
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


func _on_draw() -> void:
	for b in BUTTONS:
		var pressed: bool = b["action"] in button_fingers.values()
		canvas.draw_circle(b["pos"], b["r"], Color(1, 1, 1, 0.35 if pressed else 0.15))
		canvas.draw_arc(b["pos"], b["r"], 0, TAU, 24, Color(1, 1, 1, 0.5), 1.0)
		var f: Font = GameData.small_font
		var w := f.get_string_size(b["label"], HORIZONTAL_ALIGNMENT_LEFT, -1, 10).x
		canvas.draw_string(f, b["pos"] + Vector2(-w / 2, 4), b["label"], HORIZONTAL_ALIGNMENT_LEFT, -1, 10)
	if stick_finger != -1:
		canvas.draw_arc(stick_center, 24, 0, TAU, 24, Color(1, 1, 1, 0.4), 1.0)
		var knob := stick_center + (stick_pos - stick_center).limit_length(24)
		canvas.draw_circle(knob, 8, Color(1, 1, 1, 0.35))
