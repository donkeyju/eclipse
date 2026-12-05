# skill_area.gd
# ---------------------------------------------------------------
# 조합 스킬이 만드는 "범위 공격" 하나입니다. 세 가지 모양이 있습니다.
#   strike : 잠깐 경고 표시 후 그 자리에 불벼락 (플라즈마 폭풍)
#   cloud  : 몇 초 동안 머무는 증기 구름, 안에 있는 적이 계속 피해 (증기 폭발)
#   tide   : 주인공에서 바깥으로 퍼지는 전기 파도 (뇌전 해일)
# ---------------------------------------------------------------
class_name SkillArea
extends Node2D

var main
var kind := "strike"
var radius := 30.0
var damage := 10.0
var delay := 0.0       # strike: 떨어지기까지 남은 시간
var life := 1.0
var max_life := 1.0
var tick := 0.0
var tick_damage := 0.0
var hit_list := []     # tide: 이미 맞은 적 (한 번만 맞게)
var done := false


func setup_strike(_main, pos: Vector2, r: float, dmg: float, _delay: float) -> void:
	main = _main
	kind = "strike"
	position = pos
	radius = r
	damage = dmg
	delay = _delay
	life = _delay + 0.35
	max_life = life


func setup_cloud(_main, pos: Vector2, r: float, dmg_per_tick: float, duration: float, first_burst: float) -> void:
	main = _main
	kind = "cloud"
	position = pos
	radius = r
	tick_damage = dmg_per_tick
	life = duration
	max_life = duration
	# 처음 펑! 하고 한 번 크게
	for e in _enemies_inside(r):
		e.take_hit(first_burst, "", (e.position - pos).normalized() * 120.0)
		e.burn = 3.0
		e.wet = 3.0
	main.spawn_effect("burst", pos, {"radius": r, "color": Color("ffffff")})


# 불꽃 걸음: 대시 지나간 자리에 작은 불길 (적에게 화상)
func setup_embers(_main, pos: Vector2, r: float, dmg_per_tick: float, duration: float) -> void:
	main = _main
	kind = "embers"
	position = pos
	radius = r
	tick_damage = dmg_per_tick
	life = duration
	max_life = duration


func setup_tide(_main, pos: Vector2, max_r: float, dmg: float) -> void:
	main = _main
	kind = "tide"
	position = pos
	radius = max_r
	damage = dmg
	life = 0.6
	max_life = 0.6


func _enemies_inside(r: float) -> Array:
	var list := []
	# main.get_tree() 를 씀: 이 노드가 아직 화면(트리)에 붙기 전에 불려도 안전하게
	for e in main.get_tree().get_nodes_in_group("enemies"):
		if position.distance_to(e.position) < r + e.radius:
			list.append(e)
	return list


func _process(delta: float) -> void:
	life -= delta
	match kind:
		"strike":
			delay -= delta
			if delay <= 0.0 and not done:
				done = true
				for e in _enemies_inside(radius):
					# 불과 번개를 동시에 → 과부하 반응이 잘 터짐
					e.take_hit(damage, "fire", (e.position - position).normalized() * 140.0)
					if is_instance_valid(e) and e.hp > 0.0:
						e.take_hit(damage * 0.3, "lightning", Vector2.ZERO)
				main.spawn_effect("burst", position, {"radius": radius, "color": Color("ff9b3d")})
				main.spawn_effect("bolt", Vector2.ZERO, {"points": [position, position], "sky": true, "color": Color("fff3a0")})
				main.shake(3.0)
				Sfx.play("boom")
		"cloud":
			tick -= delta
			if tick <= 0.0:
				tick = 0.35
				for e in _enemies_inside(radius):
					e.take_hit(tick_damage, "", Vector2.ZERO, false)
					if is_instance_valid(e) and e.hp > 0.0:
						e.wet = max(e.wet, 1.0)   # 증기 속에서는 계속 느려짐
		"embers":
			tick -= delta
			if tick <= 0.0:
				tick = 0.4
				for e in _enemies_inside(radius):
					e.take_hit(tick_damage, "fire", Vector2.ZERO, false)
		"tide":
			var cur_r := radius * (1.0 - life / max_life)
			for e in _enemies_inside(cur_r):
				if e in hit_list:
					continue
				hit_list.append(e)
				e.wet = 3.0   # 먼저 적시고
				e.take_hit(damage, "lightning", (e.position - position).normalized() * 180.0)   # 번개 → 감전!
	if life <= 0.0:
		queue_free()
	queue_redraw()


func _draw() -> void:
	var t := 1.0 - life / max_life   # 0 → 1 로 진행
	match kind:
		"strike":
			if not done:
				# 경고 원 (깜빡임)
				var a := 0.3 + 0.3 * sin(Time.get_ticks_msec() * 0.03)
				draw_arc(Vector2.ZERO, radius, 0, TAU, 24, Color(1, 0.4, 0.2, a), 1.0)
				draw_circle(Vector2.ZERO, radius * (1.0 - delay / max(max_life - 0.35, 0.01)), Color(1, 0.4, 0.2, 0.15))
		"cloud":
			var a: float = 0.45 * minf(life, 1.0)
			for i in 7:
				var ang := TAU * i / 7.0 + Time.get_ticks_msec() * 0.001
				var p := Vector2(cos(ang), sin(ang) * 0.6) * radius * 0.55
				draw_circle(p, radius * 0.45, Color(0.9, 0.93, 0.97, a * 0.5))
			draw_circle(Vector2.ZERO, radius * 0.5, Color(1, 1, 1, a * 0.6))
		"embers":
			var a: float = minf(life, 0.5) * 2.0
			var fl := sin(Time.get_ticks_msec() * 0.02 + position.x) * 1.5
			draw_circle(Vector2.ZERO, radius, Color(1, 0.45, 0.15, 0.25 * a))
			draw_circle(Vector2.ZERO, radius * 0.5 + fl * 0.3, Color(1, 0.8, 0.3, 0.4 * a))
		"tide":
			var r := radius * t
			draw_arc(Vector2.ZERO, r, 0, TAU, 48, Color(0.5, 0.95, 1.0, 1.0 - t), 3.0)
			draw_arc(Vector2.ZERO, r * 0.85, 0, TAU, 48, Color(1.0, 0.9, 0.3, (1.0 - t) * 0.8), 1.0)
