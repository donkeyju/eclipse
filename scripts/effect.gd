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
		"spin": 0.25, "beam": 0.25, "spark": 0.22, "dust": 0.25,
	}
	life = data.get("life", default_life.get(kind, 0.3))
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


func _process(delta: float) -> void:
	life -= delta
	if life <= 0.0:
		queue_free()
	queue_redraw()


func _draw() -> void:
	var t := 1.0 - life / max_life   # 0 → 1
	var col: Color = data.get("color", Color.WHITE)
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
