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
var palace := false   # v0.12 2장: 벽에 그려진 문루가 문 역할 → 홍살문 그림 없이 아이콘만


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
	if reward.get("type", "") == "start":
		_draw_vine()
		return
	# 바닥에 빛나는 문턱
	draw_circle(Vector2.ZERO, 14.0, Color(1, 0.85, 0.5, 0.12 + 0.06 * sin(t * 4.0)))
	draw_set_transform_matrix(main.counter)
	var bob := sin(t * 3.0) * 2.0
	if palace:
		bob -= 30.0   # 문루 지붕 위로 아이콘을 올림
	else:
		var g: Texture2D = RoomMap.tex["prop6"]
		draw_texture(g, Vector2(-g.get_width() / 2.0, 10 - g.get_height()))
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


# v0.11: 마을 → 1장 입구 = 박씨 나무에서 하늘로 뻗은 덩굴 (스토리: 형제가 박 넝쿨을 타고 하늘로 오름)
func _draw_vine() -> void:
	draw_circle(Vector2.ZERO, 16.0, Color(0.55, 0.8, 0.4, 0.10 + 0.05 * sin(t * 3.0)))
	draw_set_transform_matrix(main.counter)
	var stem := PackedVector2Array()
	var top := -150.0
	for i in 16:
		var y := lerpf(6.0, top, i / 15.0)
		stem.append(Vector2(sin(i * 0.9 + t * 0.8) * 4.0, y))
	draw_polyline(stem, Color("0d0a10"), 7.0)   # 외곽선
	draw_polyline(stem, Color("3a5a2a"), 5.0)
	draw_polyline(stem, Color("5a8a3a"), 2.0)
	# 잎과 박 (1장 소품 그림을 줄기를 따라 붙임)
	for i in range(2, 15, 2):
		var p: Vector2 = stem[i]
		var leaf: Texture2D = RoomMap.tex["deco%d" % (i % 3)]
		var side := 1.0 if i % 4 == 0 else -1.0
		draw_set_transform_matrix(main.counter * Transform2D(0, Vector2(side, 1), 0, Vector2.ZERO))
		draw_texture(leaf, Vector2(p.x * side + 1, p.y - leaf.get_height() * 0.6))
		draw_set_transform_matrix(main.counter)
	var gourd: Texture2D = RoomMap.tex["gourd"]
	draw_texture(gourd, stem[6] + Vector2(2, -10))
	draw_texture(gourd, stem[11] + Vector2(-24, -8))
	var label := "박씨 덩굴 (1장으로)"
	var f: Font = GameData.small_font
	var wdt := f.get_string_size(label, HORIZONTAL_ALIGNMENT_LEFT, -1, 10).x
	draw_string(f, Vector2(-wdt / 2 + 1, top - 7), label, HORIZONTAL_ALIGNMENT_LEFT, -1, 10, Color(0, 0, 0, 0.8))
	draw_string(f, Vector2(-wdt / 2, top - 8), label, HORIZONTAL_ALIGNMENT_LEFT, -1, 10, Color("c8e070"))
