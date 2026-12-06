# icons.gd
# ---------------------------------------------------------------
# 보상 아이콘. v0.10부터 원소·축복·궁극기·신은 그림(art/icons), 나머지는 아직 코드로 그림.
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
		"elite": return Color("ffb070")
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
		"elite": return "왕"
	return "?"


static func reward_name(r: Dictionary) -> String:
	match r["type"]:
		"element": return GameData.ELEMENTS[r["el"]]["god"]
		"heal": return "생명의 샘"
		"coins": return "엽전 꾸러미"
		"baksi": return "박씨 한 알"
		"shop": return "도깨비 장터"
		"boss": return "보스의 방"
		"start": return "박씨 덩굴 (1장으로)"
		"elite": return "엘리트: 가시박 왕 (보상 2번)"
	return ""


static func draw_reward(canvas: CanvasItem, r: Dictionary, center: Vector2, radius: float) -> void:
	var col := reward_color(r)
	canvas.draw_circle(center, radius + 2, Color("120c14"))
	canvas.draw_circle(center, radius, col.darkened(0.55))
	canvas.draw_arc(center, radius, 0, TAU, 20, col, 1.5)
	# v0.10: 원소 보상은 원소 문양 그림으로
	if r["type"] == "element" and element_tex(r["el"]) != null:
		var s := radius * 2.0
		canvas.draw_texture_rect(element_tex(r["el"]), Rect2(center - Vector2(s, s) * 0.5, Vector2(s, s)), false)
		return
	canvas.draw_circle(center, radius * 0.55, Color(col, 0.35))
	var f: Font = GameData.small_font
	var g := reward_glyph(r)
	var size := 10 if g.length() <= 1 else 9
	var wdt := f.get_string_size(g, HORIZONTAL_ALIGNMENT_LEFT, -1, size).x
	canvas.draw_string(f, center + Vector2(-wdt / 2, 4), g, HORIZONTAL_ALIGNMENT_LEFT, -1, size, Color.WHITE)


# ===== v0.10: 그림 아이콘 (art/icons) =====
# 원소 문양 24px, 신 문양 24px, 축복 32px(가운데 24px 그림), 궁극기 40px
# 축복 아이콘의 "틀"은 코드로 그림: 모양 = 칸(평타 원 · Q 마름모 · E 오각 화살촉 · 대시 날개 · 항상 네모),
# 색 = 원소 색, 틀 아래 눈금 1~3개 = 갈래, 오른쪽 위 점 = 원소
static var tex_cache := {}


static func _tex(path: String) -> Texture2D:
	if not tex_cache.has(path):
		tex_cache[path] = load(path) if ResourceLoader.exists(path) else null
	return tex_cache[path]


static func element_tex(el: String) -> Texture2D:
	return _tex("res://art/icons/elements/%s.png" % el)


static func god_tex(id: String) -> Texture2D:
	return _tex("res://art/icons/gods/%s.png" % id)


static func boon_tex(id: String) -> Texture2D:
	return _tex("res://art/icons/boons/%s/%s.png" % [GameData.BOONS[id]["el"], id])


static func ult_tex(key: String) -> Texture2D:
	return _tex("res://art/icons/ult/%s.png" % key.replace("+", "_"))


# 같은 원소 안에서 몇 번째 갈래인지 (1, 2, 3)
static func branch_index(id: String) -> int:
	var b: Dictionary = GameData.BOONS[id]
	var seen := []
	for k in GameData.BOONS.keys():
		var o: Dictionary = GameData.BOONS[k]
		if o["el"] == b["el"] and not o["branch"] in seen:
			seen.append(o["branch"])
	return seen.find(b["branch"]) + 1


# 칸 모양 틀의 꼭짓점들 (가운데 c, 반지름 r)
static func _frame_points(slot: String, c: Vector2, r: float) -> PackedVector2Array:
	var pts := PackedVector2Array()
	match slot:
		"attack":
			for i in 20:
				pts.append(c + Vector2.RIGHT.rotated(TAU * i / 20.0) * r)
		"q":
			pts = PackedVector2Array([c + Vector2(0, -r), c + Vector2(r, 0), c + Vector2(0, r), c + Vector2(-r, 0)])
		"e":
			for i in 5:
				pts.append(c + Vector2.UP.rotated(TAU * i / 5.0) * r)
		"dash":
			pts = PackedVector2Array([c + Vector2(-r, -r * 0.4), c + Vector2(0, -r), c + Vector2(r, -r * 0.4), c + Vector2(r * 0.8, r), c + Vector2(-r * 0.8, r)])
		_:
			var h := r * 0.9
			pts = PackedVector2Array([c + Vector2(-h, -h), c + Vector2(h, -h), c + Vector2(h, h), c + Vector2(-h, h)])
	return pts


# 축복 아이콘 하나 (틀 + 그림 + 눈금 + 원소 점). size = 틀 한 변 크기
static func draw_boon(canvas: CanvasItem, id: String, c: Vector2, size: float = 32.0) -> void:
	var b: Dictionary = GameData.BOONS[id]
	var col: Color = GameData.ELEMENTS[b["el"]]["color"]
	var r := size * 0.5
	var pts := _frame_points(b["slot"], c, r)
	canvas.draw_colored_polygon(pts, Color("16101c"))
	var loop := pts.duplicate()
	loop.append(pts[0])
	canvas.draw_polyline(loop, col, maxf(1.0, size / 16.0))
	var tex := boon_tex(id)
	if tex != null:
		var s := size * 0.75
		canvas.draw_texture_rect(tex, Rect2(c - Vector2(s, s) * 0.5 * 32.0 / 24.0, Vector2(s, s) * 32.0 / 24.0), false)
	var n := branch_index(id)
	var dot := maxf(1.0, size / 16.0)
	for i in n:
		canvas.draw_rect(Rect2(c + Vector2((i - (n - 1) * 0.5) * dot * 2.5 - dot * 0.5, r + dot), Vector2(dot * 1.5, dot)), col)
	canvas.draw_rect(Rect2(c + Vector2(r - dot, -r - dot), Vector2(dot * 1.5, dot * 1.5)), col)


# 궁극기 아이콘 (금색 이중 원 + 그림)
static func draw_ult(canvas: CanvasItem, key: String, c: Vector2, size: float = 40.0) -> void:
	var r := size * 0.5
	canvas.draw_circle(c, r, Color("16101c"))
	var tex := ult_tex(key)
	if tex != null:
		canvas.draw_texture_rect(tex, Rect2(c - Vector2(r, r), Vector2(size, size)), false)
	canvas.draw_arc(c, r + 1.0, 0, TAU, 28, Color("f2c46a"), 1.5)
	canvas.draw_arc(c, r + 4.0, 0, TAU, 28, Color("b0844a"), 1.0)


# 문양 하나 (원소 또는 신) 를 동그란 받침 위에
static func draw_emblem(canvas: CanvasItem, tex: Texture2D, c: Vector2, size: float, col: Color) -> void:
	canvas.draw_circle(c, size * 0.6, Color("16101c"))
	canvas.draw_arc(c, size * 0.6, 0, TAU, 20, col, 1.0)
	if tex != null:
		canvas.draw_texture_rect(tex, Rect2(c - Vector2(size, size) * 0.5, Vector2(size, size)), false)


# 보상 카드 위쪽에 그릴 아이콘 (없으면 false)
static func draw_card_icon(canvas: CanvasItem, card: Dictionary, c: Vector2) -> bool:
	match card.get("type", ""):
		"boon":
			draw_boon(canvas, card["id"], c, 40.0)
		"shop_item":
			if card["item"].get("type", "") == "boon":
				draw_boon(canvas, card["item"]["id"], c, 40.0)
			else:
				return false
		"ult", "ult_up":
			draw_ult(canvas, card["id"], c, 40.0)
		"mago":
			draw_emblem(canvas, god_tex("mago"), c, 32.0, Color("9a6ad0"))
		"bless_hp", "life":
			draw_emblem(canvas, god_tex("samseung"), c, 32.0, Color("ffb0c8"))
		"bless_power":
			draw_emblem(canvas, god_tex("kkotgamgwan"), c, 32.0, Color("ffd25a"))
		"drop":
			draw_emblem(canvas, element_tex(card["el"]), c, 32.0, GameData.ELEMENTS[card["el"]]["color"])
		_:
			return false
	return true
