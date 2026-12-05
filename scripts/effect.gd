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


func setup(_kind: String, pos: Vector2, _data: Dictionary) -> void:
	kind = _kind
	position = pos
	data = _data
	var default_life := {
		"slash": 0.15, "ring": 0.3, "bolt": 0.18, "burst": 0.25,
		"text": 0.7, "after": 0.2, "spawn": 0.6, "thrust": 0.15,
	}
	life = data.get("life", default_life.get(kind, 0.3))
	max_life = life
	# 번개는 지그재그 모양을 한 번만 만들어 둠
	if kind == "bolt":
		var jagged := []
		var pts: Array = data["points"]
		for i in range(pts.size() - 1):
			var a: Vector2 = pts[i]
			var b: Vector2 = pts[i + 1]
			jagged.append(a)
			var normal := (b - a).orthogonal().normalized()
			for s in range(1, 4):
				jagged.append(a.lerp(b, s / 4.0) + normal * randf_range(-5, 5))
		jagged.append(pts[pts.size() - 1])
		data["jagged"] = PackedVector2Array(jagged)


func _process(delta: float) -> void:
	life -= delta
	if kind == "text":
		position.y -= 18.0 * delta
	if life <= 0.0:
		queue_free()
	queue_redraw()


func _draw() -> void:
	var t := 1.0 - life / max_life   # 0 → 1
	var col: Color = data.get("color", Color.WHITE)
	match kind:
		"slash":
			var dir: Vector2 = data["dir"]
			var r: float = data["radius"]
			var big: bool = data.get("big", false)
			var c := Color(1, 1, 1, 1.0 - t)
			var base := dir.angle()
			draw_arc(Vector2.ZERO, r, base - 1.1, base + 1.1, 12, c, 3.0 if big else 2.0)
			draw_arc(Vector2.ZERO, r - 4, base - 0.9, base + 0.9, 10, Color(0.7, 0.85, 1, (1.0 - t) * 0.6), 1.0)
		"thrust":
			# 대시 공격: 앞으로 길게 뻗는 찌르기 궤적
			var dir: Vector2 = data["dir"]
			var c := Color(1, 1, 1, 1.0 - t)
			draw_line(Vector2.ZERO, dir * 46.0, c, 3.0)
			draw_line(dir.orthogonal() * 3.0, dir * 40.0, Color(0.7, 0.85, 1, (1.0 - t) * 0.6), 1.0)
			draw_line(-dir.orthogonal() * 3.0, dir * 40.0, Color(0.7, 0.85, 1, (1.0 - t) * 0.6), 1.0)
		"ring":
			var r: float = data["radius"] * (0.3 + 0.7 * t)
			col.a = 1.0 - t
			draw_arc(Vector2.ZERO, r, 0, TAU, 32, col, 2.0)
		"bolt":
			col.a = 1.0 - t * 0.7
			draw_polyline(data["jagged"], col, 2.0)
			draw_polyline(data["jagged"], Color(1, 1, 1, col.a), 1.0)
		"burst":
			col.a = (1.0 - t) * 0.8
			draw_circle(Vector2.ZERO, data["radius"] * (0.5 + 0.5 * t), col)
		"text":
			var f: Font = GameData.font if data.get("big", false) else GameData.small_font
			var size: int = 12 if data.get("big", false) else 10
			var text: String = data["text"]
			var w := f.get_string_size(text, HORIZONTAL_ALIGNMENT_LEFT, -1, size).x
			col.a = 1.0 - t * t
			draw_string(f, Vector2(-w / 2 + 1, 1), text, HORIZONTAL_ALIGNMENT_LEFT, -1, size, Color(0, 0, 0, col.a))
			draw_string(f, Vector2(-w / 2, 0), text, HORIZONTAL_ALIGNMENT_LEFT, -1, size, col)
		"after":
			PixelArt.draw_sprite(self, PixelArt.HERO, PixelArt.HERO_PAL, Vector2(0, -1), 1.0, data.get("flip", false), 0.0, Color(0.6, 0.8, 1.0, 0.5 * (1.0 - t)))
		"spawn":
			var a := 0.4 + 0.4 * sin(t * 20.0)
			draw_arc(Vector2.ZERO, 10.0 * (1.0 - t) + 2, 0, TAU, 16, Color(1, 0.3, 0.4, a), 1.0)
			draw_circle(Vector2.ZERO, 3.0, Color(1, 0.3, 0.4, a * 0.5))
