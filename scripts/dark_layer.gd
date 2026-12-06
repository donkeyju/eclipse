# dark_layer.gd
# ---------------------------------------------------------------
# 4장 달 사냥: 달빛 원 밖을 어둡게 덮는 층.
# 바닥 좌표로 작은 칸(12픽셀)마다 "가장 가까운 달빛 원까지 거리"로 어둡기를 정해 그림
# → 바닥 좌표로 그리면 자동으로 납작한 마름모 칸이 되어 아이소메트릭 바닥과 맞음.
# 캐릭터 위에 덮여야 하므로 z_index 를 크게 둠 (HUD 는 따로라 안 가려짐).
# 사용자 규칙: 4장은 3장보다 한 단계 어둡게, 하지만 새까맣지 않게 (가장 어두운 곳 알파 0.5)
# ---------------------------------------------------------------
class_name DarkLayer
extends Node2D

var map   # RoomMap
const STEP := 12.0
const MAX_DARK := 0.5


func _ready() -> void:
	z_as_relative = false
	z_index = 3000


func _draw() -> void:
	if map == null or map.theme != "s4":
		return
	var w: float = map.w * map.CELL
	var h: float = map.h * map.CELL
	var y := -STEP * 2
	while y < h + STEP * 2:
		var x := -STEP * 2
		while x < w + STEP * 2:
			var c := Vector2(x + STEP * 0.5, y + STEP * 0.5)
			var light := 0.0
			for s in map.moon_spots:
				var d: float = c.distance_to(s[0])
				light = maxf(light, clampf(1.0 - (d - s[1] * 0.6) / (s[1] * 0.7), 0.0, 1.0))
			var a := MAX_DARK * (1.0 - light)
			if a > 0.01:
				draw_rect(Rect2(x, y, STEP, STEP), Color(0.02, 0.03, 0.08, a))
			x += STEP
		y += STEP
	# 달빛 원 가장자리: 아주 가는 차가운 빛 테두리
	for s in map.moon_spots:
		draw_arc(s[0], s[1], 0, TAU, 40, Color(0.75, 0.85, 1.0, 0.08), 2.0)
