# arena.gd
# ---------------------------------------------------------------
# 싸우는 방(경기장)의 바닥과 벽을 그립니다. 그림 파일 없이 코드로 칠합니다.
#
# 이 노드는 아이소메트릭으로 비틀린 world 안에 있어서,
#   - 바닥 타일은 "네모"로 그려도 화면에는 "마름모"로 보입니다.
#   - 벽은 똑바로 서 있어야 하므로 counter(되돌리기 변환)를 걸고 화면 좌표로 그립니다.
# 방을 깨면 뒤쪽 벽의 문이 열립니다.
# ---------------------------------------------------------------
class_name Arena
extends Node2D

const WALL_H := 26.0   # 벽 높이 (화면 픽셀)

var main
var rect := Rect2()
var door_open := false
var room := 1
var tile_seed := 0


func _process(_delta: float) -> void:
	queue_redraw()   # 횃불이 흔들리도록 매 프레임 다시 그림


func _draw() -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = tile_seed
	# 방마다 바닥 색을 조금씩 다르게 (깊이 들어갈수록 붉게)
	var base := Color("2b2436").lerp(Color("3a1f26"), clampf((room - 1) / 4.0, 0.0, 1.0))
	var tile := 20

	# ---- 1) 바닥 (바닥 좌표로 그림 → 화면에선 마름모) ----
	for x in range(int(rect.position.x), int(rect.end.x), tile):
		for y in range(int(rect.position.y), int(rect.end.y), tile):
			var checker := (int(x / tile) + int(y / tile)) % 2 == 0
			var c := base.lightened((0.0 if checker else 0.05) + rng.randf_range(0.0, 0.03))
			draw_rect(Rect2(x, y, tile, tile), c)
			draw_rect(Rect2(x, y, tile, 1), base.darkened(0.3))
			draw_rect(Rect2(x, y, 1, tile), base.darkened(0.3))
			if rng.randf() < 0.08:   # 가끔 금 간 타일
				var p := Vector2(x + rng.randi_range(4, 12), y + rng.randi_range(4, 12))
				draw_line(p, p + Vector2(4, 3), base.darkened(0.45), 1.0)
				draw_line(p + Vector2(4, 3), p + Vector2(7, 1), base.darkened(0.45), 1.0)

	# ---- 2) 벽 (똑바로 세워서 화면 좌표로 그림) ----
	draw_set_transform_matrix(main.counter)
	var tl: Vector2 = main.to_screen(rect.position)                          # 화면 맨 위 꼭짓점
	var tr: Vector2 = main.to_screen(Vector2(rect.end.x, rect.position.y))   # 화면 오른쪽 꼭짓점
	var bl: Vector2 = main.to_screen(Vector2(rect.position.x, rect.end.y))   # 화면 왼쪽 꼭짓점
	var br: Vector2 = main.to_screen(rect.end)                               # 화면 맨 아래 꼭짓점
	var up := Vector2(0, -WALL_H)
	var wall_l := Color("3d3150")    # 왼쪽 뒤 벽 (조금 어둡게)
	var wall_r := Color("4a3d5c")    # 오른쪽 뒤 벽
	var wall_top := Color("6a5a80")
	# 뒤쪽 두 벽면
	draw_colored_polygon(PackedVector2Array([bl, tl, tl + up, bl + up]), wall_l)
	draw_colored_polygon(PackedVector2Array([tl, tr, tr + up, tl + up]), wall_r)
	# 벽 윗면 테두리
	draw_line(bl + up, tl + up, wall_top, 2.0)
	draw_line(tl + up, tr + up, wall_top, 2.0)
	# 벽돌 줄무늬
	for i in range(1, 3):
		var h := Vector2(0, -WALL_H * i / 3.0)
		draw_line(bl + h, tl + h, wall_l.darkened(0.3), 1.0)
		draw_line(tl + h, tr + h, wall_r.darkened(0.3), 1.0)
	for i in range(1, 17):
		var a := bl.lerp(tl, i / 17.0)
		var b := tl.lerp(tr, i / 17.0)
		var off := Vector2(0, -WALL_H / 3.0 * (i % 3))
		draw_line(a + off, a + off + Vector2(0, -WALL_H / 3.0), wall_l.darkened(0.3), 1.0)
		draw_line(b + off, b + off + Vector2(0, -WALL_H / 3.0), wall_r.darkened(0.3), 1.0)
	# 앞쪽 두 모서리는 낮은 턱만 (캐릭터를 가리지 않게)
	var lip := Vector2(0, 5)
	draw_colored_polygon(PackedVector2Array([bl, br, br + lip, bl + lip]), Color("151020"))
	draw_colored_polygon(PackedVector2Array([br, tr, tr + lip, br + lip]), Color("1d1628"))

	# ---- 3) 문 (오른쪽 뒤 벽 가운데) ----
	var d0 := tl.lerp(tr, 0.42)
	var d1 := tl.lerp(tr, 0.58)
	var dh := Vector2(0, -WALL_H + 4)
	if door_open:
		draw_colored_polygon(PackedVector2Array([d0, d1, d1 + dh, d0 + dh]), Color("0a0610"))
		draw_colored_polygon(PackedVector2Array([d0, d1, d1 + dh * 0.6, d0 + dh * 0.6]), Color("ffd46a", 0.3))
	else:
		draw_colored_polygon(PackedVector2Array([d0, d1, d1 + dh, d0 + dh]), Color("6b4a2a"))
		for i in 4:
			var p := d0.lerp(d1, (i + 0.5) / 4.0)
			draw_line(p, p + dh, Color("3a2614"), 1.0)

	# ---- 4) 횃불 (벽 위 세 군데) ----
	var t := Time.get_ticks_msec() * 0.01
	for spot in [bl.lerp(tl, 0.5), tl, tl.lerp(tr, 0.2), tl.lerp(tr, 0.8)]:
		var pos: Vector2 = spot + Vector2(0, -WALL_H * 0.6)
		draw_rect(Rect2(pos + Vector2(-1, 0), Vector2(2, 4)), Color("5a3a20"))
		var flick := 1.0 + 0.3 * sin(t + pos.x)
		draw_circle(pos + Vector2(0, -2), 2.0 * flick, Color("ff8a2a"))
		draw_circle(pos + Vector2(0, -2), 1.0, Color("fff0a0"))
		draw_circle(pos + Vector2(0, -2), 8.0 * flick, Color(1, 0.55, 0.2, 0.08))
