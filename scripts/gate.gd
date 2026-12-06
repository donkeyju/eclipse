# gate.gd
# ---------------------------------------------------------------
# 방을 깨면 뒤쪽 벽에 생기는 문(홍살문). 문 위에 "이 문 뒤의 보상" 아이콘이 떠 있습니다.
# 주인공이 문으로 걸어 들어가면 그 보상이 걸린 다음 방으로 넘어갑니다.
# 보상은 다음 방을 깨야 받습니다. (하데스 같은 방식)
# ---------------------------------------------------------------
class_name Gate
extends Node2D

var main
var reward: Dictionary = {}    # {"type": "element", "el": "fire"} 같은 모양
var t := 0.0
var used := false
var masked := false   # 마고할미 저주: 보상 그림을 숨기고 "?" 로 보여 줌


func setup(_main, pos: Vector2, _reward: Dictionary) -> void:
	main = _main
	position = pos
	reward = _reward
	z_index = int(pos.x + pos.y)


func _process(delta: float) -> void:
	t += delta
	# 문 앞(방 안쪽으로 반 칸)에 닿으면 들어감
	if not used and main.state in ["gates", "hub"] and main.player.position.distance_to(position) < 26.0:
		used = true
		main.enter_gate(reward)
	queue_redraw()


func _draw() -> void:
	# 바닥에 빛나는 문턱
	draw_circle(Vector2.ZERO, 14.0, Color(1, 0.85, 0.5, 0.12 + 0.06 * sin(t * 4.0)))
	draw_set_transform_matrix(main.counter)
	var g: Texture2D = RoomMap.tex["prop6"]
	draw_texture(g, Vector2(-g.get_width() / 2.0, 10 - g.get_height()))
	var bob := sin(t * 3.0) * 2.0
	var label := Icons.reward_name(reward)
	if masked:
		label = "???"
		draw_string(GameData.font, Vector2(-4, -50 + bob), "?", HORIZONTAL_ALIGNMENT_LEFT, -1, 16, Color("b090d0"))
	else:
		Icons.draw_reward(self, reward, Vector2(0, -58 + bob), 11.0)
	var f: Font = GameData.small_font
	var wdt := f.get_string_size(label, HORIZONTAL_ALIGNMENT_LEFT, -1, 10).x
	draw_string(f, Vector2(-wdt / 2 + 1, -39 + bob), label, HORIZONTAL_ALIGNMENT_LEFT, -1, 10, Color(0, 0, 0, 0.8))
	draw_string(f, Vector2(-wdt / 2, -40 + bob), label, HORIZONTAL_ALIGNMENT_LEFT, -1, 10, Color("fff0c8"))
