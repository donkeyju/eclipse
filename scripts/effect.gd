# effect.gd
# ---------------------------------------------------------------
# 눈으로만 보이는 효과 (피해 없음). 잠깐 보였다가 사라집니다.
#   slash : 칼 휘두른 궤적      ring  : 퍼지는 원
#   bolt  : 번개 줄기           burst : 터지는 원
#   text  : 피해 숫자/글자       after : 대시 잔상
#   spawn : 적이 나타날 자리 표시
# ---------------------------------------------------------------
class_name Effect
extends Node2D

var kind := "burst"
var life := 0.3
var max_life := 0.3
var data := {}
# 캐릭터처럼 똑바로 세워 그릴 때 쓰는 "되돌리기 변환" (main.gd 의 counter 와 같음)
const COUNTER := Transform2D(Vector2(0.5, -0.5), Vector2(1.0, 1.0), Vector2.ZERO)


func setup(_kind: String, pos: Vector2, _data: Dictionary) -> void:
	kind = _kind
	position = pos
	data = _data
	var default_life := {
		"slash": 0.15, "ring": 0.3, "bolt": 0.18, "burst": 0.25,
		"text": 0.8, "after": 0.2, "spawn": 0.6, "thrust": 0.18,
		"spin": 0.25, "beam": 0.25, "spark": 0.22, "dust": 0.25, "elfx": 0.5,
	}
	life = data.get("life", default_life.get(kind, 0.3))
	if kind == "elfx":
		life = {"lightning": 0.25, "wind": 0.3, "dark": 0.8, "flower": 0.9, "fire": 0.6}.get(data.get("el", ""), 0.5)
		data["seed"] = randf() * TAU
	if kind == "slash":
		life = 0.2 if data.get("big", false) else 0.16
	if kind == "text" and data.get("crit", false):
		life = 1.0
	max_life = life
	if data.has("z"):
		z_as_relative = false
		z_index = data["z"]   # 잔상은 주인공 바로 뒤에 그림 (효과 층의 "항상 앞" 규칙을 끔)
	# 피해 숫자: 옆으로 살짝 튀어 나가는 방향을 하나 정해 둠 (숫자끼리 겹치지 않게)
	if kind == "text":
		data["drift"] = randf_range(-14.0, 14.0)
	# 불꽃 튀기: 튀어 나갈 방향들을 미리 정함
	if kind == "spark":
		var rays := []
		var n := 8 if data.get("big", false) else 6
		for i in n:
			rays.append(Vector2.RIGHT.rotated(TAU * i / n + randf_range(-0.3, 0.3)) * randf_range(0.7, 1.2))
		data["rays"] = rays
	# v0.14 원소 입자 (elfx): 원소마다 모양·움직임이 다른 작은 조각들 (화면 좌표, 위 = -y)
	if kind == "elfx":
		_make_parts()
	# 번개는 지그재그 모양을 한 번만 만들어 둠 (화면 좌표로 바꿔서 → 공중에서 번쩍)
	if kind == "bolt":
		var jagged := []
		var pts: Array = []
		for p in data["points"]:
			pts.append(Vector2(p.x - p.y, (p.x + p.y) * 0.5) + Vector2(0, -6))   # 바닥 → 화면
		if data.get("sky", false):
			pts[0] = pts[pts.size() - 1] + Vector2(randf_range(-10, 10), -160)   # 하늘에서 내리꽂힘
		for i in range(pts.size() - 1):
			var a: Vector2 = pts[i]
			var b: Vector2 = pts[i + 1]
			jagged.append(a)
			var normal := (b - a).orthogonal().normalized()
			if (b - a).length() < 0.01:
				normal = Vector2.RIGHT
			for s in range(1, 4):
				jagged.append(a.lerp(b, s / 4.0) + normal * randf_range(-5, 5))
		jagged.append(pts[pts.size() - 1])
		data["jagged"] = PackedVector2Array(jagged)


# ---------- 원소 입자 ----------
# 조각 하나 = {p 위치, v 속도, s 크기, c 색, w 흔들림}
# 원소별 색은 38색 팔레트에서 골랐어요.
const EL_COLORS := {
	"fire": ["ff6a2a", "e8892e", "ffd070"],
	"lightning": ["ffe14d", "ffffff", "f2e060"],
	"water": ["3fa9ff", "a8d0e8", "5aa0d8"],
	"wind": ["8fd8c0", "b8e0cc", "e8f0e8"],
	"ice": ["bfe4ff", "ffffff", "a8d0e8"],
	"dark": ["9a7ad8", "4a3a5e", "e04050"],
	"earth": ["a07850", "6e5a40", "c8b090"],
	"flower": ["f0c0d0", "d87aa0", "fff0f4"],
}


func _make_parts() -> void:
	var el: String = data.get("el", "fire")
	var big: bool = data.get("big", false)
	var n: int = data.get("n", 10 if big else 6)
	var cols: Array = EL_COLORS.get(el, ["ffffff"])
	var parts := []
	var c := Vector2(0, -12)   # 몸 가운데 높이
	for i in n:
		var ang := randf() * TAU
		var d := Vector2.RIGHT.rotated(ang)
		var part := {"p": c + d * randf_range(0, 4), "v": Vector2.ZERO, "s": randf_range(1.0, 2.0),
			"c": Color(cols[i % cols.size()]), "w": randf() * TAU}
		match el:
			"fire":      # 불씨: 옆으로 조금 튀고 위로 떠오름
				part["v"] = Vector2(d.x * 30.0, -randf_range(30, 60))
			"lightning": # 흰 점: 아주 빠르게 사방으로 → 금방 사라짐
				part["v"] = d * randf_range(90, 140)
				part["s"] = 1.0
			"water":     # 물방울: 위로 튀었다가 떨어짐
				part["v"] = Vector2(d.x * 50.0, -randf_range(50, 90))
				part["s"] = randf_range(1.5, 2.5)
			"wind":      # 바람 선: 옆으로 휙
				part["v"] = Vector2(signf(d.x) * randf_range(120, 170), d.y * 20.0)
			"ice":       # 얼음 파편: 튀어 올랐다 무겁게 떨어짐
				part["v"] = Vector2(d.x * 60.0, -randf_range(40, 80))
				part["s"] = randf_range(2.0, 3.0)
			"dark":      # 어둠 연기: 천천히 위로 퍼짐
				part["v"] = Vector2(d.x * 12.0, -randf_range(10, 22))
				part["s"] = randf_range(2.5, 4.0)
			"earth":     # 돌 조각: 낮게 튀고 바로 떨어짐
				part["v"] = Vector2(d.x * 45.0, -randf_range(20, 50))
				part["s"] = randf_range(2.0, 3.0)
			"flower":    # 꽃잎: 천천히 흩날림
				part["v"] = Vector2(d.x * 25.0, -randf_range(10, 30))
				part["s"] = randf_range(1.5, 2.5)
		parts.append(part)
	data["parts"] = parts


func _step_parts(delta: float) -> void:
	var el: String = data.get("el", "fire")
	var grav: float = {"water": 260.0, "ice": 300.0, "earth": 380.0, "flower": 20.0, "fire": -10.0}.get(el, 0.0)
	var drag: float = {"wind": 3.0, "lightning": 6.0, "dark": 0.5}.get(el, 1.0)
	for part in data["parts"]:
		part["v"].y += grav * delta
		part["v"] *= maxf(1.0 - drag * delta, 0.0)
		if el == "flower":
			part["w"] += delta * 6.0
			part["v"].x += sin(part["w"]) * 40.0 * delta
		part["p"] += part["v"] * delta
		if el in ["ice", "earth", "water"] and part["p"].y > 2.0:   # 바닥(발밑)에 닿으면 멈춤
			part["p"].y = 2.0
			part["v"] = Vector2.ZERO


func _draw_parts(t: float) -> void:
	draw_set_transform_matrix(COUNTER)
	var el: String = data.get("el", "fire")
	var a := 1.0 - t
	if el == "lightning" and t < 0.35:   # 번개: 처음 한순간 지그재그 줄기 + 흰 번쩍
		var c := Vector2(0, -12)
		for k in 3:
			var d := Vector2.RIGHT.rotated(k * TAU / 3.0 + data.get("seed", 0.0))
			var pts := PackedVector2Array([c, c + d * 6 + d.orthogonal() * 3, c + d * 11 - d.orthogonal() * 3, c + d * 16])
			draw_polyline(pts, Color(1, 1, 0.8, 1.0 - t * 2.8), 1.0)
		draw_circle(c, 7.0 * (1.0 - t * 2.8), Color(1, 1, 1, 0.8))
	if el == "dark":   # 어둠: 붉은 별 하나
		draw_string(GameData.small_font, Vector2(-3, -22 - t * 8), "✦", HORIZONTAL_ALIGNMENT_LEFT, -1, 8, Color(Color("e04050"), a))
	if el == "earth" and t < 0.5:   # 땅: 발밑 흙먼지 고리
		draw_arc(Vector2(0, 2), 6.0 + t * 20.0, PI, TAU, 10, Color(Color("a07850"), 0.6 * (1.0 - t * 2.0)), 2.0)
	for part in data["parts"]:
		var col: Color = part["c"]
		var p: Vector2 = part["p"]
		var sz: float = part["s"]
		match el:
			"wind":
				var tail: Vector2 = part["v"] * 0.06
				draw_line(p - tail, p, Color(col, a * 0.9), 1.0)
			"ice":
				var r := sz * (1.0 - t * 0.5)
				draw_colored_polygon(PackedVector2Array([p + Vector2(0, -r), p + Vector2(r * 0.6, 0), p + Vector2(0, r), p + Vector2(-r * 0.6, 0)]), Color(col, a))
			"dark":
				draw_circle(p, sz * (1.0 + t), Color(col, a * 0.5))
			"flower":
				var o: Vector2 = Vector2(cos(float(part["w"])), 0.5) * sz
				draw_colored_polygon(PackedVector2Array([p - o, p + Vector2(0, -sz * 0.6), p + o, p + Vector2(0, sz * 0.6)]), Color(col, a))
			"earth":
				draw_rect(Rect2(p - Vector2(sz, sz) * 0.5, Vector2(sz, sz)), Color(col, a))
			_:
				draw_circle(p, sz * (1.0 - t * 0.4), Color(col, a))


func _process(delta: float) -> void:
	if kind == "elfx":
		_step_parts(delta)
	life -= delta
	if life <= 0.0:
		queue_free()
	queue_redraw()


func _draw() -> void:
	var t := 1.0 - life / max_life   # 0 → 1
	var col: Color = data.get("color", Color.WHITE)
	if kind == "elfx":
		_draw_parts(t)
		return
	match kind:
		"slash":
			# 칼 궤적: 두꺼운 초승달 띠가 휙 지나가고(앞부분이 먼저), 바깥에 흰 테두리
			var dir: Vector2 = data["dir"]
			var r: float = data["radius"]
			var big: bool = data.get("big", false)
			var sweep := 1.25 if big else 1.0
			var base := dir.angle()
			var from := base - sweep if not data.get("flip", false) else base + sweep
			var to := base + sweep if not data.get("flip", false) else base - sweep
			var head := minf(t * 2.2, 1.0)          # 궤적이 그어지는 정도
			var tail := maxf((t - 0.25) * 1.6, 0.0) # 뒤에서부터 사라지는 정도
			var a0 := lerpf(from, to, tail)
			var a1 := lerpf(from, to, head)
			var tint: Color = col
			var pts := PackedVector2Array()
			var inner := r * (0.45 if big else 0.55)
			var steps := 14
			for i in steps + 1:
				var ang := lerpf(a0, a1, i / float(steps))
				var thick := sin(PI * i / float(steps))      # 가운데가 제일 두꺼움
				pts.append(Vector2.RIGHT.rotated(ang) * (r + 2.0 * thick))
			for i in range(steps, -1, -1):
				var ang := lerpf(a0, a1, i / float(steps))
				var thick := sin(PI * i / float(steps))
				pts.append(Vector2.RIGHT.rotated(ang) * lerpf(r, inner, thick))
			if pts.size() >= 3 and absf(a1 - a0) > 0.05:
				draw_colored_polygon(pts, Color(tint, 0.55 * (1.0 - t)))
				var edge := PackedVector2Array()
				for i in steps + 1:
					edge.append(Vector2.RIGHT.rotated(lerpf(a0, a1, i / float(steps))) * (r + 1.0))
				# 역동감 1단계: 바깥 4px 살구빛 테두리 + 안쪽 2px 달 보라 선 (두꺼운 초승달)
				draw_polyline(edge, Color(Color("e8c2a0"), 1.0 - t), 4.0)
				var inner_edge := PackedVector2Array()
				for i in steps + 1:
					inner_edge.append(Vector2.RIGHT.rotated(lerpf(a0, a1, i / float(steps))) * (inner + 1.0))
				draw_polyline(inner_edge, Color(Color("6e5a86"), 0.9 * (1.0 - t)), 2.0)
			if big:
				draw_arc(Vector2.ZERO, r + 6.0, from, to, 16, Color(tint, 0.3 * (1.0 - t)), 1.0)
		"spin":
			# 회전 베기: 둥근 띠가 한 바퀴
			var r: float = data["radius"]
			var ang := t * TAU * 1.2
			for i in 3:
				draw_arc(Vector2.ZERO, r - i * 4.0, ang - 2.5, ang, 20, Color(col, (1.0 - t) * (0.8 - i * 0.25)), 4.0 - i)
			draw_arc(Vector2.ZERO, r + 2.0, 0, TAU, 32, Color(1, 1, 1, (1.0 - t) * 0.5), 1.0)
		"beam":
			# 햇살 줄기
			var dir: Vector2 = data["dir"]
			var ln: float = data["len"]
			draw_line(Vector2.ZERO, dir * ln, Color(col, (1.0 - t) * 0.5), 7.0)
			draw_line(Vector2.ZERO, dir * ln, Color(1, 1, 0.85, 1.0 - t), 2.0)
		"spark":
			# 맞은 자리 불꽃 튀기 (똑바로 세워 그림)
			draw_set_transform_matrix(COUNTER)
			var big: bool = data.get("big", false)
			var c := Vector2(0, -12)
			var reach := (14.0 if big else 10.0) * (0.4 + t)
			for ray in data["rays"]:
				var a: Vector2 = c + ray * reach * 0.4
				var b2: Vector2 = c + ray * reach
				draw_line(a, b2, Color(col, 1.0 - t), 2.0 if big else 1.0)
			draw_circle(c, (6.0 if big else 4.0) * (1.0 - t), Color(1, 1, 1, 1.0 - t))
			if big:
				draw_arc(c, 6.0 + t * 12.0, 0, TAU, 16, Color(col, 1.0 - t), 1.0)
		"thrust":
			# 대시 공격·창 찌르기: 앞으로 길게 뻗는 궤적
			var dir: Vector2 = data["dir"]
			var ln: float = data.get("len", 46.0)
			var c := Color(1, 1, 1, 1.0 - t)
			var grow := minf(t * 3.0, 1.0)
			draw_line(Vector2.ZERO, dir * ln * grow, c, 4.0)
			draw_line(dir.orthogonal() * 3.0, dir * (ln - 6.0) * grow, Color(0.7, 0.85, 1, (1.0 - t) * 0.6), 1.0)
			draw_line(-dir.orthogonal() * 3.0, dir * (ln - 6.0) * grow, Color(0.7, 0.85, 1, (1.0 - t) * 0.6), 1.0)
		"ring":
			var r: float = data["radius"] * (0.3 + 0.7 * t)
			col.a = 1.0 - t
			draw_arc(Vector2.ZERO, r, 0, TAU, 32, col, 2.0)
		"bolt":
			draw_set_transform_matrix(COUNTER)
			col.a = 1.0 - t * 0.7
			draw_polyline(data["jagged"], col, 2.0)
			draw_polyline(data["jagged"], Color(1, 1, 1, col.a), 1.0)
		"burst":
			col.a = (1.0 - t) * 0.8
			draw_circle(Vector2.ZERO, data["radius"] * (0.5 + 0.5 * t), col)
		"text":
			# 피해 숫자: 처음엔 크게 "팡" 튀어나왔다가 줄어들며 포물선으로 올라감
			var crit: bool = data.get("crit", false)
			var big: bool = data.get("big", false) or crit
			var pop := 1.0 + (1.2 if crit else 0.7) * maxf(1.0 - t * 6.0, 0.0)   # 처음 0.15초 동안 커졌다 줄어듦
			var lift: float = 18.0 + data.get("lift", 0.0) + t * 18.0 - t * t * 8.0
			var dx: float = data.get("drift", 0.0) * t
			var shake := Vector2(randf_range(-1, 1), 0) if crit and t < 0.2 else Vector2.ZERO
			draw_set_transform_matrix(COUNTER * Transform2D(0, Vector2(pop, pop), 0, Vector2(dx, -lift) + shake))
			var f: Font = GameData.font if big else GameData.small_font
			var size: int = 16 if crit else (12 if big else 10)
			var text: String = data["text"]
			var w := f.get_string_size(text, HORIZONTAL_ALIGNMENT_LEFT, -1, size).x
			col.a = 1.0 - pow(t, 3)
			# 검은 테두리 (네 방향) → 어떤 바닥 위에서도 잘 보임
			for o in [Vector2(-1, 0), Vector2(1, 0), Vector2(0, -1), Vector2(0, 1)]:
				draw_string(f, Vector2(-w / 2, 0) + o, text, HORIZONTAL_ALIGNMENT_LEFT, -1, size, Color(0, 0, 0, col.a))
			draw_string(f, Vector2(-w / 2, 0), text, HORIZONTAL_ALIGNMENT_LEFT, -1, size, col)
			if crit:
				draw_string(GameData.small_font, Vector2(-10, -14), "치명타", HORIZONTAL_ALIGNMENT_LEFT, -1, 10, Color(1, 0.95, 0.7, col.a))
		"after":
			# 잔상: 주인공 그림 모양을 달 보라 한 색으로 칠해 남기고 0.2초에 걸쳐 사라짐
			var tr := COUNTER
			if data.get("flip", false):
				tr = tr * Transform2D(0, Vector2(-1, 1), 0, Vector2.ZERO)
			var sq: Vector3 = data.get("sq", Vector3(1, 1, 0))
			tr = tr * Transform2D(0, Vector2(sq.x, sq.y), 0, Vector2(sq.z, 0))
			draw_set_transform_matrix(tr)
			var tex: Texture2D = data.get("sil", Player.sheets["dash"]["sil"])
			var fr: int = data.get("frame", 1)
			var ox: float = data.get("ox", 0.0)
			draw_texture_rect_region(tex, Rect2(-24 + ox, -44, 48, 48), Rect2(fr * 48, 0, 48, 48), Color(col, 0.45 * (1.0 - t)))
		"mdeath":
			# 몬스터가 쓰러지는 그림 (칸을 차례로 넘기고 마지막에 흐려짐)
			var tr2 := COUNTER
			if data.get("flip", false):
				tr2 = tr2 * Transform2D(0, Vector2(-1, 1), 0, Vector2.ZERO)
			draw_set_transform_matrix(tr2)
			var dtex: Texture2D = data["tex"]
			var cell: int = data.get("cell", 48)       # v0.11: 큰 몬스터(64칸)도 같은 효과로
			var feet: float = data.get("feet", 44.0)
			var n := int(dtex.get_width() / cell)
			var fr2 := mini(int(t * n), n - 1)
			draw_texture_rect_region(dtex, Rect2(-cell / 2.0, -feet, cell, cell), Rect2(fr2 * cell, 0, cell, cell), Color(1, 1, 1, 1.0 - maxf(t - 0.7, 0.0) / 0.3))
		"dust":
			# 달리기 흙먼지: 발밑에서 작은 타원이 커지며 사라짐 (바닥에 그리므로 저절로 납작한 타원)
			draw_circle(Vector2.ZERO, 1.5 + 3.5 * t, Color(col, 0.6 * (1.0 - t)))
		"spawn":
			var a := 0.4 + 0.4 * sin(t * 20.0)
			draw_arc(Vector2.ZERO, 10.0 * (1.0 - t) + 2, 0, TAU, 16, Color(1, 0.3, 0.4, a), 1.0)
			draw_circle(Vector2.ZERO, 3.0, Color(1, 0.3, 0.4, a * 0.5))
