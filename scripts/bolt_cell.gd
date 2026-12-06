# bolt_cell.gd
# ---------------------------------------------------------------
# v0.12 2장 궁전의 "번개 칸" 하나.
# 바닥 무늬가 빛나는 예고는 RoomMap 이 바닥과 함께 그리고,
# 번개가 내리꽂히는 순간(그림 3·4번)만 이 노드가 캐릭터와 앞뒤를 맞춰 그립니다.
# 낙뢰가 떨어지는 순간 칸 위에 있는 적도 번개를 맞아요 (젖은 적은 감전!).
# ---------------------------------------------------------------
class_name BoltCell
extends Node2D

var main
var map
var cell := Vector2i.ZERO
var last_frame := 0


func setup(_main, _map, c: Vector2i) -> void:
	main = _main
	map = _map
	cell = c
	position = map.cell_center(c)
	z_index = int(position.x + position.y) + 6


func _process(_delta: float) -> void:
	var f: int = map.bolt_frame(cell)
	if f == 3 and last_frame != 3:
		_strike()
	last_frame = f
	queue_redraw()


func _strike() -> void:
	var sun: bool = map.theme == "s3"   # 3장: 번개 대신 햇빛 기둥 (원소 없는 피해)
	var ice: bool = map.theme == "s4"   # 4장: 얼음 가시가 솟음 (얼음 피해 → 적에게 냉기)
	Sfx.play("hit_ice" if ice else ("boom" if sun else "zap"))
	if main.player.position.distance_to(position) < 60.0:
		main.shake(2.0)
	# 칸 위의 적에게도 떨어짐 (크기가 큰 적도 맞음)
	for e in get_tree().get_nodes_in_group("enemies"):
		if map.cell_of(e.position) == cell and e.drop_h <= 0.0:
			e.take_hit(10.0, "ice" if ice else ("" if sun else "lightning"), Vector2.ZERO)


func _draw() -> void:
	var f: int = map.bolt_frame(cell)
	if f != 3 and f != 4:
		return
	draw_set_transform_matrix(main.counter)
	var t: Texture2D = RoomMap.tex[map.theme + "haz%d" % f]
	# 그림 아래 꼭짓점 = 칸 마름모의 아래 꼭짓점 (칸 가운데에서 화면 아래로 12)
	draw_texture(t, Vector2(-24, 12 - t.get_height()))
	if f == 3:
		draw_circle(Vector2(0, 0), 26.0, Color(1.0, 0.95, 0.5, 0.12) if map.theme == "s2" else Color(1.0, 0.6, 0.25, 0.14))
