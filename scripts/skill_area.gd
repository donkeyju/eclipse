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
var o := {}            # v0.11 "u" 모양의 설정값 (궁극기·씨앗·장판 공용)
var tick_i := 0
var wall_dir := Vector2.RIGHT
var wall_hp := 3


# ===== v0.11 공용 모양 "u" =====
# 설정값(opts) 하나로 여러 모양을 만듦
#   r: 반지름  delay: 터지기까지 시간(경고 원)  dmg: 터질 때 피해  els: 원소 목록 (첫째가 큰 피해, 나머지는 30%로 상태만)
#   dur: 터진 뒤 머무는 시간 (장판)  tick/tdmg: 장판 피해 간격·피해  pull: 가운데로 끌어당기는 힘
#   follow: 가장 가까운 적을 따라감(속도)  follow_player: 주인공을 따라감  heal / heal_burst: 주인공 회복
#   weak: 약화  stun: 기절  confuse: 싸움꽃  wave: 퍼지는 원 (knock 바깥으로, 음수면 안으로)
func setup_u(_main, pos: Vector2, opts: Dictionary) -> void:
	main = _main
	kind = "u"
	position = pos
	o = opts
	radius = opts.get("r", 30.0)
	delay = opts.get("delay", 0.0)
	if opts.get("wave", false):
		life = 0.6
	else:
		life = delay + maxf(opts.get("dur", 0.0), 0.3)
	max_life = life
	if not opts.has("dmg"):
		done = true   # 처음에 터지는 피해가 없는 장판


# 빙벽: 적 탄을 막는 얼음 벽 (5초)
func setup_wall(_main, pos: Vector2, dir: Vector2, hp: int) -> void:
	main = _main
	kind = "wall"
	position = pos
	wall_dir = dir.orthogonal()
	wall_hp = hp
	radius = 22.0
	life = 5.0
	max_life = 5.0
	add_to_group("ice_walls")


# 탄이 벽에 닿았나 (닿으면 벽이 깎임)
func blocks(p: Vector2) -> bool:
	var d := p - position
	if absf(d.dot(wall_dir)) < radius and absf(d.cross(wall_dir)) < 5.0:
		wall_hp -= 1
		if wall_hp <= 0:
			life = 0.0
		return true
	return false


func _hit_u(e, dmg: float, knock: Vector2) -> void:
	var els: Array = o.get("els", [])
	if els.is_empty():
		e.take_hit(dmg, "", knock)
		return
	for i in els.size():
		if not is_instance_valid(e) or e.hp <= 0.0:
			return
		e.take_hit(dmg if i == 0 else dmg * 0.3, els[i], knock if i == 0 else Vector2.ZERO, i == 0)
	if not is_instance_valid(e) or e.hp <= 0.0:
		return
	if o.get("weak", false):
		e.weak = maxf(e.weak, 4.0)
	if o.get("stun", 0.0) > 0.0:
		e.stun = maxf(e.stun, o["stun"])
	if o.get("confuse", 0.0) > 0.0 and not e.is_big():
		e.confused = maxf(e.confused, o["confuse"])


func _process_u(delta: float) -> void:
	var col: Color = o.get("color", Color.WHITE)
	if o.get("wave", false):
		var cur_r := radius * (1.0 - life / max_life)
		for e in _enemies_inside(cur_r):
			if e in hit_list:
				continue
			hit_list.append(e)
			_hit_u(e, o.get("dmg", 0.0), (e.position - position).normalized() * o.get("knock", 0.0))
		return
	delay -= delta
	if delay > 0.0:
		return
	if not done:
		done = true
		var kd: Vector2 = o.get("kdir", Vector2.ZERO)
		for e in _enemies_inside(radius):
			var kb: Vector2 = kd * o.get("knock", 0.0) if kd != Vector2.ZERO else (e.position - position).normalized() * 100.0
			_hit_u(e, o.get("dmg", 0.0), kb)
		if o.get("heal_burst", 0.0) > 0.0:
			main.player.heal(o["heal_burst"])
		main.spawn_effect("burst", position, {"radius": radius, "color": col})
		if o.get("sky", false):
			main.spawn_effect("bolt", Vector2.ZERO, {"points": [position, position], "sky": true, "color": col.lightened(0.3)})
		if not o.get("quiet", false):
			main.shake(2.0)
			Sfx.play("boom" if not o.get("seed", false) else "hit", 0.0)
	if o.get("dur", 0.0) <= 0.0:
		return
	# 장판: 따라가기 / 끌어당기기 / 주기적 피해
	if o.get("follow_player", false):
		position = main.player.position
	elif o.get("follow", 0.0) > 0.0:
		var best = null
		for e in main.get_tree().get_nodes_in_group("enemies"):
			if best == null or e.position.distance_to(position) < best.position.distance_to(position):
				best = e
		if best != null:
			position = position.move_toward(best.position, o["follow"] * delta)
	if o.get("pull", 0.0) > 0.0:
		for e in _enemies_inside(radius + 20.0):
			if not e.is_big():
				e.position = e.position.move_toward(position, o["pull"] * delta)
	tick -= delta
	if tick <= 0.0:
		tick = o.get("tick", 0.5)
		var els: Array = o.get("els", [])
		for e in _enemies_inside(radius):
			var el: String = "" if els.is_empty() else els[tick_i % els.size()]
			e.take_hit(o.get("tdmg", 0.0), el, Vector2.ZERO, false)
			if is_instance_valid(e) and e.hp > 0.0:
				if o.get("weak", false):
					e.weak = maxf(e.weak, 2.0)
				if o.get("stun", 0.0) > 0.0:
					e.stun = maxf(e.stun, o["stun"])
		tick_i += 1
		if o.get("heal", 0.0) > 0.0:
			main.player.heal(o["heal"])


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
		"u":
			_process_u(delta)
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
		"wall":
			# 얼음 벽: 바닥에 얼음 덩어리 줄
			var a := minf(life, 0.5) * 2.0
			for i in 5:
				var p := wall_dir * (-radius + radius * 2.0 * i / 4.0)
				draw_rect(Rect2(p - Vector2(5, 5), Vector2(10, 10)), Color(0.75, 0.9, 1.0, 0.75 * a))
				draw_rect(Rect2(p - Vector2(3, 3), Vector2(6, 6)), Color(0.95, 1.0, 1.0, 0.9 * a))
		"u":
			var col: Color = o.get("color", Color.WHITE)
			if o.get("wave", false):
				draw_arc(Vector2.ZERO, radius * t, 0, TAU, 48, Color(col, 1.0 - t), 3.0)
				draw_circle(Vector2.ZERO, radius * t, Color(col, 0.12 * (1.0 - t)))
			elif delay > 0.0:
				if o.get("seed", false):
					# 씨앗: 작은 갈색 알 + 터질 때가 되면 깜빡임
					var blink := delay < 0.5 and int(delay * 12) % 2 == 0
					draw_circle(Vector2.ZERO, 3.0, Color("e8d090") if blink else Color("8a6a3a"))
					draw_arc(Vector2.ZERO, radius, 0, TAU, 20, Color(col, 0.25), 1.0)
				else:
					var a2 := 0.3 + 0.3 * sin(Time.get_ticks_msec() * 0.03)
					draw_arc(Vector2.ZERO, radius, 0, TAU, 24, Color(col, a2), 1.0)
			elif o.get("dur", 0.0) > 0.0:
				var a3: float = minf(life, 0.6) / 0.6
				draw_circle(Vector2.ZERO, radius, Color(col, 0.16 * a3))
				draw_arc(Vector2.ZERO, radius, 0, TAU, 32, Color(col, 0.5 * a3), 1.0)
				if o.get("swirl", false) or o.get("totem", false):
					var spin := Time.get_ticks_msec() * 0.006
					for i in 3:
						draw_arc(Vector2.ZERO, radius * (0.35 + 0.2 * i), spin + i, spin + i + 2.2, 12, Color(col.lightened(0.3), 0.6 * a3), 1.5)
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
