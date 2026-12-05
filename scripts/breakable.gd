# breakable.gd
# ---------------------------------------------------------------
# 때리면 부서지는 것: 항아리(1번), 보물상자(3번). 부서지면 엽전(돈)이 튀어나옴.
# 공격은 "breakables" 그룹을 보고 맞힙니다.
# ---------------------------------------------------------------
class_name Breakable
extends Node2D

var main
var kind := "pot"
var hp := 1
var radius := 7.0
var flash := 0.0
var shake_t := 0.0


func setup(_main, _kind: String, pos: Vector2) -> void:
	main = _main
	kind = _kind
	position = pos
	hp = 1 if kind == "pot" else 3
	z_index = int(pos.x + pos.y)
	add_to_group("breakables")


func hit() -> void:
	if hp <= 0:
		return
	hp -= 1
	flash = 0.12
	shake_t = 0.15
	Sfx.play("hit", 0.0)
	if hp <= 0:
		_break()


func _break() -> void:
	remove_from_group("breakables")
	var coins := randi_range(2, 4) if kind == "pot" else randi_range(12, 18)
	main.spawn_effect("burst", position, {"radius": 12.0 if kind == "pot" else 20.0, "color": Color("c08040")})
	main.spawn_effect("spark", position, {"color": Color("ffd25a")})
	main.shake(1.5 if kind == "pot" else 3.0)
	Sfx.play("kill", 0.0)
	main.drop_coins(position, coins)
	queue_free()


func _process(delta: float) -> void:
	flash = max(flash - delta, 0.0)
	shake_t = max(shake_t - delta, 0.0)
	queue_redraw()


func _draw() -> void:
	draw_circle(Vector2.ZERO, radius, Color(0, 0, 0, 0.3))
	draw_set_transform_matrix(main.counter)
	var off := Vector2(randf_range(-1, 1), 0) if shake_t > 0.0 else Vector2.ZERO
	var m := Color(1 + flash * 8, 1 + flash * 8, 1 + flash * 8)
	if kind == "pot":
		var t: Texture2D = RoomMap.tex["prop5"]
		draw_texture(t, off + Vector2(-t.get_width() / 2.0, 4 - t.get_height()), m)
	else:
		# 보물상자 (임시: 코드로 그린 나무 상자 + 금테)
		var wood := Color("6a3a22") * m
		var dark := Color("3a1e12")
		var gold := Color("e0b040") * m
		draw_rect(Rect2(off + Vector2(-11, -14), Vector2(22, 14)), wood)
		draw_rect(Rect2(off + Vector2(-12, -20), Vector2(24, 7)), wood.lightened(0.1))
		draw_rect(Rect2(off + Vector2(-12, -20), Vector2(24, 7)), dark, false, 1.0)
		draw_rect(Rect2(off + Vector2(-11, -14), Vector2(22, 14)), dark, false, 1.0)
		draw_rect(Rect2(off + Vector2(-2, -15), Vector2(4, 5)), gold)
		draw_line(off + Vector2(-12, -13), off + Vector2(12, -13), gold, 1.0)
		if hp < 3:
			draw_line(off + Vector2(-6, -8), off + Vector2(-2, -3), dark, 1.0)
