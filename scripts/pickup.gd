# pickup.gd
# ---------------------------------------------------------------
# 바닥에 떨어진 엽전. 튀어나왔다가 주인공이 가까이 오면 빨려 들어가 주워집니다.
# ---------------------------------------------------------------
class_name Pickup
extends Node2D

var main
var value := 1
var vel := Vector2.ZERO
var height := 0.0      # 공중에 뜬 높이 (튀어 오르는 연출)
var vz := 0.0
var t := 0.0


func setup(_main, pos: Vector2, _value: int) -> void:
	main = _main
	position = pos
	value = _value
	vel = Vector2.RIGHT.rotated(randf() * TAU) * randf_range(20, 60)
	vz = randf_range(60, 110)


func _process(delta: float) -> void:
	t += delta
	vz -= 300.0 * delta
	height = max(height + vz * delta, 0.0)
	if height <= 0.0:
		vz = absf(vz) * 0.4 if vz < -30.0 else 0.0
		vel = vel.move_toward(Vector2.ZERO, 120.0 * delta)
	var p = main.player
	var d: Vector2 = p.position - position
	if t > 0.4 and d.length() < 60.0:       # 가까이 오면 빨려 들어옴
		vel = d.normalized() * 220.0
	position = main.room_map.resolve(position, position + vel * delta, 2.0) if main.room_map else position + vel * delta
	if t > 0.3 and d.length() < 8.0:
		main.add_coins(value)
		queue_free()
		return
	z_index = int(position.x + position.y)
	queue_redraw()


func _draw() -> void:
	draw_circle(Vector2.ZERO, 2.0, Color(0, 0, 0, 0.3))
	draw_set_transform_matrix(main.counter)
	var y := -4.0 - height * 0.5
	var spin := absf(sin(t * 6.0))   # 빙글빙글 도는 느낌 (가로 폭이 변함)
	var wdt := 1.0 + 3.0 * spin
	draw_rect(Rect2(Vector2(-wdt, y - 4), Vector2(wdt * 2, 8)), Color("e8b83a"))
	draw_rect(Rect2(Vector2(-wdt, y - 4), Vector2(wdt * 2, 8)), Color("7a5010"), false, 1.0)
	if spin > 0.5:
		draw_rect(Rect2(Vector2(-1, y - 1), Vector2(2, 2)), Color("7a5010"))   # 엽전 가운데 네모 구멍
