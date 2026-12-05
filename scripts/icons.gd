# icons.gd
# ---------------------------------------------------------------
# 보상 아이콘 (임시: 코드로 그림). 아이콘 그림 파일이 오면 여기만 바꾸면 됩니다.
# 둥근 메달 안에 색과 글자 하나로 무엇인지 보여 줍니다.
# ---------------------------------------------------------------
class_name Icons
extends RefCounted


static func reward_color(r: Dictionary) -> Color:
	match r["type"]:
		"element": return GameData.ELEMENTS[r["el"]]["color"]
		"heal": return Color("60e080")
		"coins": return Color("e8b83a")
		"baksi": return Color("c8e070")
		"shop": return Color("ff9060")
		"boss": return Color("ff4060")
		"life": return Color("ffb0c8")
		"start": return Color("ffe14d")
	return Color.WHITE


static func reward_glyph(r: Dictionary) -> String:
	match r["type"]:
		"element": return GameData.ELEMENTS[r["el"]]["name"]
		"heal": return "회복"
		"coins": return "엽전"
		"baksi": return "박씨"
		"shop": return "장터"
		"boss": return "보스"
		"life": return "목숨"
		"start": return "출발"
	return "?"


static func reward_name(r: Dictionary) -> String:
	match r["type"]:
		"element": return GameData.ELEMENTS[r["el"]]["god"]
		"heal": return "생명의 샘"
		"coins": return "엽전 꾸러미"
		"baksi": return "박씨 한 알"
		"shop": return "도깨비 장터"
		"boss": return "보스의 방"
		"start": return "출발 (1단계부터)"
	return ""


static func draw_reward(canvas: CanvasItem, r: Dictionary, center: Vector2, radius: float) -> void:
	var col := reward_color(r)
	canvas.draw_circle(center, radius + 2, Color("120c14"))
	canvas.draw_circle(center, radius, col.darkened(0.55))
	canvas.draw_arc(center, radius, 0, TAU, 20, col, 1.5)
	canvas.draw_circle(center, radius * 0.55, Color(col, 0.35))
	var f: Font = GameData.small_font
	var g := reward_glyph(r)
	var size := 10 if g.length() <= 1 else 9
	var wdt := f.get_string_size(g, HORIZONTAL_ALIGNMENT_LEFT, -1, size).x
	canvas.draw_string(f, center + Vector2(-wdt / 2, 4), g, HORIZONTAL_ALIGNMENT_LEFT, -1, size, Color.WHITE)
