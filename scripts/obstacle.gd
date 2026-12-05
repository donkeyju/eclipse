# obstacle.gd
# ---------------------------------------------------------------
# 지나갈 수 없는 것: 돌담 블록, 장승, 돌하르방, 초가집 같은 소품.
# 적의 화살도 막아 주는 "엄폐물"입니다.
# 캐릭터와 앞뒤 순서를 맞추려고 하나하나 따로 그립니다(z_index).
# ---------------------------------------------------------------
class_name Obstacle
extends Node2D

# 글자 -> 소품 그림 번호 (art/maps/prologue/props)
const PROP := {"h": 0, "t": 1, "T": 2, "d": 3, "s": 4, "f": 7, "w": 8}

var main
var kind := "#"
var seed_value := 0
var variant := ""     # 돌담 모양: "pillar"(테두리 높은 담), "rubble"(안쪽 낮은 담) 등


func setup(_main, _kind: String, pos: Vector2) -> void:
	main = _main
	kind = _kind
	position = pos
	seed_value = int(pos.x * 7 + pos.y * 13)
	z_index = int(pos.x + pos.y)


func _draw() -> void:
	draw_set_transform_matrix(main.counter)
	if kind == "#":
		if variant == "":
			_draw_block()   # 그림이 없을 때 쓰는 예비 (코드로 그린 돌담)
			return
		var key: String = {"pillar": "wall4", "rubble": "wall5"}.get(variant, variant)
		var wt: Texture2D = RoomMap.tex[key]
		# 그림 아래 꼭짓점이 칸 마름모의 아래 꼭짓점(+12)에 오게
		draw_texture(wt, Vector2(-wt.get_width() / 2.0, 12 - wt.get_height()))
		return
	if kind == "M":
		_draw_stall()
		return
	var t: Texture2D = RoomMap.tex["prop%d" % PROP[kind]]
	# 그림 아래쪽 가운데가 칸의 가운데(발 닿는 곳)보다 살짝 아래에 오게
	draw_texture(t, Vector2(-t.get_width() / 2.0, 8 - t.get_height()))


# 현무암 돌담 블록 하나를 코드로 그림 (모든 블록 크기가 같아서 줄이 딱 맞음)
func _draw_block() -> void:
	var H := 26.0
	var l := Vector2(-24, 0)
	var r := Vector2(24, 0)
	var b := Vector2(0, 12)
	var t := Vector2(0, -12)
	var up := Vector2(0, -H)
	var top := Color("4a4048")
	var left := Color("2a2228")
	var right := Color("362d34")
	draw_colored_polygon(PackedVector2Array([l, b, b + up, l + up]), left)
	draw_colored_polygon(PackedVector2Array([b, r, r + up, b + up]), right)
	draw_colored_polygon(PackedVector2Array([l + up, t + up, r + up, b + up]), top)
	# 돌 무늬 (울퉁불퉁한 현무암)
	var rng := RandomNumberGenerator.new()
	rng.seed = seed_value
	for i in 7:
		var side := rng.randf() < 0.5
		var u := rng.randf_range(0.1, 0.85)
		var v := rng.randf_range(0.15, 0.85)
		var base := l.lerp(b, u) if side else b.lerp(r, u)
		var p := base + up * v
		draw_rect(Rect2(p, Vector2(rng.randi_range(4, 8), rng.randi_range(3, 5))), (left if side else right).darkened(0.35))
		draw_rect(Rect2(p + Vector2(1, 0), Vector2(3, 1)), (left if side else right).lightened(0.12))
	# 윗면 가장자리 불빛 (불타는 마을)
	draw_line(l + up, t + up, Color("a0583a"), 1.0)
	draw_line(t + up, r + up, Color("7a4a3a"), 1.0)
	# 테두리
	var o := Color("0e0a0c")
	draw_polyline(PackedVector2Array([l, b, r, r + up, t + up, l + up, l]), o, 1.0)
	draw_line(b, b + up, o, 1.0)
	draw_line(l + up, b + up, o, 1.0)
	draw_line(b + up, r + up, o, 1.0)


# 도깨비 장터 좌판 (임시: 코드로 그림) — 멍석 + 등불
func _draw_stall() -> void:
	draw_colored_polygon(PackedVector2Array([Vector2(-22, 0), Vector2(0, -11), Vector2(22, 0), Vector2(0, 11)]), Color("8a6a3a"))
	for i in 5:
		var a := Vector2(-22, 0).lerp(Vector2(0, -11), i / 5.0)
		draw_line(a, a + Vector2(22, 11), Color("5a4020"), 1.0)
	draw_line(Vector2(14, 0), Vector2(14, -34), Color("3a2414"), 2.0)
	var t := Time.get_ticks_msec() * 0.004
	draw_circle(Vector2(14, -36), 12.0 + sin(t), Color(1, 0.5, 0.2, 0.15))
	draw_rect(Rect2(Vector2(9, -42), Vector2(10, 10)), Color("e04a2a"))
	draw_rect(Rect2(Vector2(11, -40), Vector2(6, 6)), Color("ffd070"))
	# 물건들 (색 구슬)
	draw_circle(Vector2(-8, -3), 3.0, Color("60e080"))
	draw_circle(Vector2(0, -6), 3.0, Color("ff6a2a"))
	draw_circle(Vector2(4, 1), 3.0, Color("ffb0c8"))
