# npc.gd
# ---------------------------------------------------------------
# v0.6: 마을 사람 한 명. 가까이 가면 "말 걸기" 표시가 뜨고,
# 공격 버튼(또는 J·마우스 왼쪽·휴대폰 공격 버튼)을 누르면 대화 창이 열립니다.
# 그림은 임시(코드로 그린 사람 모양)이고, 진짜 그림이 오면 바꿀 예정입니다.
# ---------------------------------------------------------------
class_name Npc
extends Node2D

const TALK_RANGE := 34.0

var main
var npc_id := "1"
var t := 0.0


func setup(_main, id: String, pos: Vector2) -> void:
	main = _main
	npc_id = id
	position = pos
	z_index = int(pos.x + pos.y)
	t = randf() * 3.0


func near_player() -> bool:
	return main.player.position.distance_to(position) < TALK_RANGE


func _process(delta: float) -> void:
	t += delta
	queue_redraw()


func _draw() -> void:
	var info: Dictionary = VillageData.NPCS[npc_id]
	draw_circle(Vector2.ZERO, 9.0, Color(0, 0, 0, 0.35))   # 그림자
	draw_set_transform_matrix(main.counter)
	var breathe := sin(t * 2.0) * 0.8
	var body: Color = info["color"]
	# 하르방은 돌 모양, 나머지는 사람 모양 (임시 그림)
	if npc_id == "6":
		var tex: Texture2D = RoomMap.tex["prop3"]
		draw_texture(tex, Vector2(-tex.get_width() / 2.0, 6 - tex.get_height()))
	else:
		draw_colored_polygon(PackedVector2Array([Vector2(-8, 2), Vector2(8, 2), Vector2(5, -18 + breathe), Vector2(-5, -18 + breathe)]), body.darkened(0.2))
		draw_rect(Rect2(-5, -18 + breathe, 10, 3), body)
		draw_circle(Vector2(0, -23 + breathe), 5.0, Color("f0d0b0"))
		draw_rect(Rect2(-6, -30 + breathe, 12, 4), info["hat"])
		draw_rect(Rect2(-2, -24 + breathe, 1, 1), Color.BLACK)
		draw_rect(Rect2(2, -24 + breathe, 1, 1), Color.BLACK)
	# 이름표
	var f: Font = GameData.small_font
	var nm: String = info["name"]
	var w := f.get_string_size(nm, HORIZONTAL_ALIGNMENT_LEFT, -1, 9).x
	draw_string(f, Vector2(-w / 2 + 1, -35), nm, HORIZONTAL_ALIGNMENT_LEFT, -1, 9, Color(0, 0, 0, 0.8))
	draw_string(f, Vector2(-w / 2, -36), nm, HORIZONTAL_ALIGNMENT_LEFT, -1, 9, Color("fff0c8"))
	# 새로 할 말이 있으면 "!" / 가까이 있으면 "말 걸기"
	if VillageData.has_new(npc_id):
		draw_string(GameData.font, Vector2(-3, -46 + sin(t * 5.0) * 2.0), "!", HORIZONTAL_ALIGNMENT_LEFT, -1, 14, Color("ffe14d"))
	if near_player():
		var tip := "[공격] 말 걸기"
		var w2 := f.get_string_size(tip, HORIZONTAL_ALIGNMENT_LEFT, -1, 9).x
		draw_rect(Rect2(-w2 / 2 - 3, 6, w2 + 6, 12), Color(0, 0, 0, 0.6))
		draw_string(f, Vector2(-w2 / 2, 15), tip, HORIZONTAL_ALIGNMENT_LEFT, -1, 9, Color("ffe14d"))
