# enemy_zone.gd
# ---------------------------------------------------------------
# v0.12 적이 바닥에 남기는 위험 지역 하나 (2장)
#   fire  : 해문장 불칼이 지나간 불길 (안에 있으면 아픔)
#   ice   : 달문장 얼음 창이 떨어진 얼음 바닥 (안에 있으면 느려짐)
#   spark : 구름말이 달려간 자리에 남는 전기 줄
#   wave  : 천둥북 고수의 동그란 충격파 (점점 커짐, 대시 무적으로 통과)
#   beam  : 볕살 거울의 광선 (한순간, 긴 줄)            (v0.13 3장)
#   burst : 예고 원 → 펑 (두 번째 해의 햇살 기둥, 삼족오 내리꽂기)
# 바닥에 그려지므로 캐릭터보다 뒤에 보입니다.
# ---------------------------------------------------------------
class_name EnemyZone
extends Node2D

var main
var kind := "fire"
var r := 16.0          # 반지름 (wave 는 최대 반지름)
var life := 3.0        # 유지 시간
var delay := 0.0       # 예고 시간 (이 동안은 안 아픔)
var dmg := 8.0
var b := Vector2.ZERO  # spark: 줄의 다른 끝 (상대 좌표)
var t := 0.0
var hit_done := false


func setup(_main, _kind: String, pos: Vector2, opts: Dictionary) -> void:
	main = _main
	kind = _kind
	position = pos
	r = opts.get("r", r)
	life = opts.get("life", life)
	delay = opts.get("delay", delay)
	dmg = opts.get("dmg", dmg)
	b = opts.get("b", b)
	z_index = int(pos.x + pos.y) - 60


func _wave_r() -> float:
	return lerpf(8.0, r, clampf((t - delay) / life, 0.0, 1.0))


func _process(delta: float) -> void:
	t += delta
	if t >= delay + life:
		queue_free()
		return
	queue_redraw()
	var p = main.player
	if t < delay or p.dead:
		return
	var rel: Vector2 = p.position - position
	match kind:
		"fire":
			if rel.length() < r and p.dash_time <= 0.0:
				p.take_damage(dmg)
		"ice":
			if rel.length() < r:
				p.zone_slow = 0.1
		"spark":
			var q := Geometry2D.get_closest_point_to_segment(rel, Vector2.ZERO, b)
			if rel.distance_to(q) < 7.0 and p.dash_time <= 0.0:
				p.take_damage(dmg)
		"wave":
			if not hit_done and absf(rel.length() - _wave_r()) < 7.0 and p.dash_time <= 0.0 and p.invuln <= 0.0:
				hit_done = true
				p.take_damage(dmg)
		"beam":
			var qb := Geometry2D.get_closest_point_to_segment(rel, Vector2.ZERO, b)
			if not hit_done and rel.distance_to(qb) < 7.0 and p.dash_time <= 0.0:
				hit_done = true
				p.take_damage(dmg)
		"burst":
			if not hit_done:
				hit_done = true
				main.spawn_effect("burst", position, {"radius": r, "color": Color("ffb04a")})
				main.shake(2.5)
				if rel.length() < r + 6.0 and p.dash_time <= 0.0:
					p.take_damage(dmg)


func _draw() -> void:
	var fade := clampf((delay + life - t) / 0.4, 0.0, 1.0)   # 사라지기 직전 흐려짐
	if t < delay:
		# 예고: 빨간 테두리
		draw_arc(Vector2.ZERO, r, 0, TAU, 28, Color(1, 0.25, 0.2, 0.5), 1.5)
		return
	match kind:
		"fire":
			var fl := 0.8 + 0.2 * sin(t * 12.0 + position.x)
			draw_circle(Vector2.ZERO, r, Color(0.85, 0.3, 0.1, 0.32 * fade))
			draw_circle(Vector2.ZERO, r * 0.6 * fl, Color(1.0, 0.6, 0.2, 0.35 * fade))
			draw_arc(Vector2.ZERO, r, 0, TAU, 24, Color(1.0, 0.5, 0.2, 0.6 * fade), 1.0)
		"ice":
			draw_circle(Vector2.ZERO, r, Color(0.66, 0.82, 0.91, 0.30 * fade))
			draw_arc(Vector2.ZERO, r, 0, TAU, 24, Color(0.85, 0.95, 1.0, 0.6 * fade), 1.0)
			for i in 3:
				var a := Vector2.RIGHT.rotated(i * 2.1 + 0.4) * r * 0.5
				draw_line(a - Vector2(3, 0), a + Vector2(3, 0), Color(1, 1, 1, 0.5 * fade), 1.0)
		"spark":
			# 지글지글 번개 줄 (매번 조금씩 흔들림)
			var pts := PackedVector2Array()
			var n := maxi(int(b.length() / 8.0), 2)
			var side := b.orthogonal().normalized()
			for i in n + 1:
				var j := 0.0 if i == 0 or i == n else randf_range(-3.0, 3.0)
				pts.append(b * (float(i) / n) + side * j)
			draw_polyline(pts, Color(0.95, 0.88, 0.38, 0.35 * fade), 5.0)
			draw_polyline(pts, Color(1.0, 0.96, 0.7, 0.9 * fade), 1.5)
		"beam":
			var bw := 1.0 - clampf((t - delay) / life, 0.0, 1.0)
			draw_line(Vector2.ZERO, b, Color(1.0, 0.55, 0.2, 0.5 * bw), 7.0)
			draw_line(Vector2.ZERO, b, Color(1.0, 0.92, 0.6, bw), 2.5)
		"burst":
			draw_circle(Vector2.ZERO, r, Color(1.0, 0.6, 0.25, 0.4 * fade))
		"wave":
			var wr := _wave_r()
			draw_arc(Vector2.ZERO, wr, 0, TAU, 40, Color(0.95, 0.88, 0.38, 0.85), 3.0)
			draw_arc(Vector2.ZERO, wr - 4.0, 0, TAU, 40, Color(0.95, 0.88, 0.38, 0.25), 3.0)
