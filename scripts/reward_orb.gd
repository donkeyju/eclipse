# reward_orb.gd
# ---------------------------------------------------------------
# v0.6: 방을 깨면 그 방에 걸린 보상이 "빛나는 구슬"로 떨어집니다. (하데스 방식)
# 주인공이 직접 걸어가서 구슬에 닿아야 보상을 받아요.
#   - 원소 신의 구슬 → 닿으면 스킬 카드 3장이 뜸
#   - 회복·엽전·박씨 → 닿으면 바로 받음
# ---------------------------------------------------------------
class_name RewardOrb
extends Node2D

var main
var reward: Dictionary = {}
var t := 0.0
var taken := false
var drop_h := 60.0     # 하늘에서 떨어지는 높이 (0이 되면 바닥에 닿음)


func setup(_main, pos: Vector2, _reward: Dictionary) -> void:
	main = _main
	position = pos
	reward = _reward
	z_index = int(pos.x + pos.y)


func _process(delta: float) -> void:
	t += delta
	if drop_h > 0.0:
		drop_h = max(drop_h - 200.0 * delta, 0.0)
		if drop_h == 0.0:
			main.spawn_effect("ring", position, {"radius": 22.0, "color": Icons.reward_color(reward)})
			main.shake(2.0)
			Sfx.play("pick", 0.0)
	elif not taken and main.player.position.distance_to(position) < 18.0:
		taken = true
		main.spawn_effect("burst", position, {"radius": 26.0, "color": Icons.reward_color(reward)})
		main.take_room_reward()
		queue_free()
	queue_redraw()


func _draw() -> void:
	var col: Color = Icons.reward_color(reward)
	# 바닥의 빛 웅덩이
	draw_circle(Vector2.ZERO, 14.0 + sin(t * 4.0) * 2.0, Color(col, 0.18))
	draw_set_transform_matrix(main.counter)
	var bob := sin(t * 3.0) * 2.0 - 18.0 - drop_h
	# 위로 솟는 빛기둥
	draw_rect(Rect2(-2, bob - 30, 4, 30), Color(col, 0.25))
	Icons.draw_reward(self, reward, Vector2(0, bob), 10.0)
	if drop_h == 0.0:
		var label := Icons.reward_name(reward)
		var f: Font = GameData.small_font
		var w := f.get_string_size(label, HORIZONTAL_ALIGNMENT_LEFT, -1, 10).x
		draw_string(f, Vector2(-w / 2, bob - 16), label, HORIZONTAL_ALIGNMENT_LEFT, -1, 10, Color("fff0c8"))
