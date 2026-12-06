# mago_tile.gd
# ---------------------------------------------------------------
# v0.9: 마고할미
#   kind = "tile"  : 방을 깬 뒤 가끔(10%) 생기는 보랏빛 문양 바닥. 밟으면 마고할미 방으로 감
#   kind = "halmi" : 마고할미 방 가운데 서 있는 할머니 (임시 그림, 코드로 그림)
# ---------------------------------------------------------------
class_name MagoTile
extends Node2D

var main
var kind := "tile"
var t := 0.0
var used := false


func setup(_main, pos: Vector2, _kind := "tile") -> void:
	main = _main
	position = pos
	kind = _kind
	z_index = int(pos.x + pos.y) - (40 if kind == "tile" else 0)   # 바닥 문양은 캐릭터보다 뒤에


func _process(delta: float) -> void:
	t += delta
	if kind == "tile" and not used and main.state == "gates" and main.player.position.distance_to(position) < 14.0:
		used = true
		main.spawn_effect("burst", position, {"radius": 30.0, "color": Color("9a6ad0")})
		main.enter_mago()
	queue_redraw()


func _draw() -> void:
	if kind == "tile":
		# 바닥에 그린 마름모 문양 (바닥 좌표로 그리므로 화면에서는 납작한 마름모)
		var glow := 0.5 + 0.3 * sin(t * 3.0)
		var r := 11.0
		var pts := PackedVector2Array([Vector2(-r, -r), Vector2(r, -r), Vector2(r, r), Vector2(-r, r)])
		draw_colored_polygon(pts, Color(0.25, 0.12, 0.35, 0.85))
		pts.append(pts[0])
		draw_polyline(pts, Color(0.75, 0.5, 1.0, glow), 1.5)
		draw_circle(Vector2.ZERO, 4.0, Color(0.85, 0.65, 1.0, glow))
		draw_arc(Vector2.ZERO, 16.0 + sin(t * 2.0) * 2.0, 0, TAU, 20, Color(0.6, 0.4, 0.9, 0.35), 1.0)
		draw_set_transform_matrix(main.counter)
		var f: Font = GameData.small_font
		var label := "마고할미의 문양"
		var w := f.get_string_size(label, HORIZONTAL_ALIGNMENT_LEFT, -1, 9).x
		draw_string(f, Vector2(-w / 2 + 1, -13), label, HORIZONTAL_ALIGNMENT_LEFT, -1, 9, Color(0, 0, 0, 0.8))
		draw_string(f, Vector2(-w / 2, -14), label, HORIZONTAL_ALIGNMENT_LEFT, -1, 9, Color("d8b8ff"))
	else:
		# 마고할미 (임시 그림): 굽은 허리, 흰머리, 지팡이, 몸 둘레 보랏빛
		draw_circle(Vector2.ZERO, 9.0, Color(0, 0, 0, 0.35))
		draw_set_transform_matrix(main.counter)
		var b := sin(t * 1.5) * 0.8
		draw_circle(Vector2(0, -16), 16.0, Color(0.55, 0.35, 0.8, 0.12 + 0.05 * sin(t * 2.0)))
		draw_colored_polygon(PackedVector2Array([Vector2(-9, 2), Vector2(9, 2), Vector2(6, -16 + b), Vector2(-4, -18 + b)]), Color("3a2a4a"))
		draw_rect(Rect2(-5, -18 + b, 10, 3), Color("5a4070"))
		draw_circle(Vector2(-3, -22 + b), 5.0, Color("d8c0a8"))
		draw_circle(Vector2(-3, -26 + b), 5.0, Color("e8e4ec"))   # 흰머리
		draw_rect(Rect2(-7, -23 + b, 1, 1), Color.BLACK)
		draw_line(Vector2(9, 2), Vector2(11, -22), Color("6a5040"), 2.0)   # 지팡이
		draw_circle(Vector2(11, -23), 2.0, Color("9a6ad0"))
		var f2: Font = GameData.small_font
		var nm := "마고할미"
		var w2 := f2.get_string_size(nm, HORIZONTAL_ALIGNMENT_LEFT, -1, 9).x
		draw_string(f2, Vector2(-w2 / 2 + 1, -35), nm, HORIZONTAL_ALIGNMENT_LEFT, -1, 9, Color(0, 0, 0, 0.8))
		draw_string(f2, Vector2(-w2 / 2, -36), nm, HORIZONTAL_ALIGNMENT_LEFT, -1, 9, Color("d8b8ff"))
