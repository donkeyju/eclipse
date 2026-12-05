# arena.gd
# ---------------------------------------------------------------
# 싸우는 방(경기장) 바닥과 벽을 그립니다. 그림 파일 없이 코드로 타일을 칠합니다.
# 방을 깨면 위쪽 문이 열립니다.
# ---------------------------------------------------------------
class_name Arena
extends Node2D

var rect := Rect2()
var door_open := false
var room := 1
var tile_seed := 0


func _draw() -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = tile_seed
	# 방마다 바닥 색을 조금씩 다르게 (깊이 들어갈수록 붉게)
	var base := Color("2b2436").lerp(Color("3a1f26"), clamp((room - 1) / 4.0, 0.0, 1.0))
	var tile := 16
	# 바닥 타일
	for x in range(int(rect.position.x), int(rect.end.x), tile):
		for y in range(int(rect.position.y), int(rect.end.y), tile):
			var shade := 0.0 if ((x / tile + y / tile) % 2 == 0) else 0.04
			var c := base.lightened(shade + rng.randf_range(0.0, 0.03))
			draw_rect(Rect2(x, y, tile, tile), c)
			draw_rect(Rect2(x, y, tile, 1), base.darkened(0.25))
			draw_rect(Rect2(x, y, 1, tile), base.darkened(0.25))
			# 가끔 금 간 타일
			if rng.randf() < 0.08:
				var p := Vector2(x + rng.randi_range(3, 10), y + rng.randi_range(3, 10))
				draw_line(p, p + Vector2(3, 2), base.darkened(0.4), 1.0)
				draw_line(p + Vector2(3, 2), p + Vector2(5, 1), base.darkened(0.4), 1.0)
	# 벽 테두리
	var wall := Color("120d18")
	var wall_top := Color("4a3d5c")
	draw_rect(Rect2(rect.position.x - 8, rect.position.y - 10, rect.size.x + 16, 10), wall_top)
	draw_rect(Rect2(rect.position.x - 8, rect.end.y, rect.size.x + 16, 8), wall)
	draw_rect(Rect2(rect.position.x - 8, rect.position.y, 8, rect.size.y), wall)
	draw_rect(Rect2(rect.end.x, rect.position.y, 8, rect.size.y), wall)
	# 벽의 벽돌 줄
	for x in range(int(rect.position.x - 8), int(rect.end.x + 8), 12):
		draw_rect(Rect2(x, rect.position.y - 6, 1, 6), wall_top.darkened(0.3))
	# 위쪽 가운데 문
	var door := Rect2(rect.get_center().x - 14, rect.position.y - 10, 28, 10)
	if door_open:
		draw_rect(door, Color("0a0610"))
		draw_rect(Rect2(door.position.x + 4, door.position.y + 2, 20, 8), Color("ffd46a", 0.35))
	else:
		draw_rect(door, Color("6b4a2a"))
		for i in 4:
			draw_rect(Rect2(door.position.x + 3 + i * 6, door.position.y + 1, 2, 9), Color("3a2614"))
	# 네 귀퉁이 횃불
	var t := Time.get_ticks_msec() * 0.01
	for corner in [rect.position + Vector2(10, -4), Vector2(rect.end.x - 10, rect.position.y - 4)]:
		draw_rect(Rect2(corner + Vector2(-1, 0), Vector2(2, 4)), Color("5a3a20"))
		var flick := 1.0 + 0.3 * sin(t + corner.x)
		draw_circle(corner + Vector2(0, -2), 2.0 * flick, Color("ff8a2a"))
		draw_circle(corner + Vector2(0, -2), 1.0, Color("fff0a0"))


func _process(_delta: float) -> void:
	queue_redraw()   # 횃불이 흔들리도록 매 프레임 다시 그림
