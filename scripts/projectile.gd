# projectile.gd
# ---------------------------------------------------------------
# 날아가는 탄 하나. 주인공의 화염구와 적의 화살(탄)이 같이 씁니다.
# team 이 "player" 면 적을 맞히고, "enemy" 면 주인공을 맞힙니다.
# ---------------------------------------------------------------
class_name Projectile
extends Node2D

var main
var vel := Vector2.ZERO
var damage := 10.0
var radius := 3.0
var team := "enemy"
var element := ""
var explode_radius := 0.0   # 0보다 크면 맞을 때 범위 폭발
var life := 3.0
var trail_t := 0.0
var pierce := 0             # 꿰뚫을 수 있는 적 수 (0 = 첫 적에서 멈춤)
var hit_list := []
# v0.11 새 E 스킬용
var boomerang := false      # 바람 칼날: 갔다가 주인공에게 되돌아옴
var returning := false
var pull := false           # 저승 사슬: 맞은 적을 끌어옴
var patch := ""             # 서리 창: 멈춘 자리에 얼음 장판
var weaken := false         # 꽃씨 탄: 맞은 적 약화
var start_life := 0.0
var from_basic := false     # v0.14 활 평타 화살: 맞으면 평타 축복을 그대로 붙임 (player._on_basic_hit)
var arrow := false          # 화살 모양으로 그림
var knock_power := 80.0
var q_hit := false
var shard := false          # v0.16 주인공 E 탄: 멈춘 자리에 달 조각을 남김 (부메랑은 돌아오면 바로 회수)          # 활 Q 부채살: 맞은 적에 Q 강화 축복
# v0.12 2장 적 탄
var tex: Texture2D = null   # 달문장 얼음 창처럼 그림이 있는 탄
var land_zone := ""         # 멈춘 자리에 남길 적 장판 ("ice")
var ecolor := Color("c050ff")   # 적 탄 색 (뇌해태 번개 = 노랑)


func setup(_main, pos: Vector2, _vel: Vector2, dmg: float, _team: String, _element: String) -> void:
	main = _main
	position = pos
	vel = _vel
	damage = dmg
	team = _team
	element = _element


func _process(delta: float) -> void:
	if start_life <= 0.0:
		start_life = life
	# 바람 칼날: 절반쯤 날아가면 방향을 돌려 주인공에게 돌아옴 (돌아올 때 또 맞힘)
	if boomerang:
		if not returning and life < start_life * 0.5:
			returning = true
			hit_list.clear()
		if returning:
			var to_p: Vector2 = main.player.position - position
			vel = to_p.normalized() * vel.length()
			life = maxf(life, 0.1)
			if to_p.length() < 8.0:
				if shard:
					main.player.e_ammo = mini(main.player.e_ammo + 1, main.player.E_MAX)
				queue_free()
				return
	position += vel * delta
	life -= delta
	# 방 밖, 또는 벽·소품(엄폐물)에 닿으면 멈춤. 낭떠러지 위는 날아서 지나감
	if not boomerang and (life <= 0.0 or not main.ARENA.grow(-2).has_point(position) or main.room_map.char_at(main.room_map.cell_of(position)) in ["#", "t", "T", "d", "h", "f", "w", "s", "G", "M", "H", "x", "P", "g"]):
		_hit()
		return
	if team == "player":
		for b in get_tree().get_nodes_in_group("breakables"):
			if position.distance_to(b.position) < radius + b.radius:
				b.hit()
				_hit()
				return
		for e in get_tree().get_nodes_in_group("enemies"):
			if e in hit_list:
				continue
			if position.distance_to(e.position) < radius + e.radius:
				if from_basic:
					main.player._on_basic_hit(e, damage, element, vel.normalized() * knock_power)
					hit_list.append(e)
					if pierce > 0:
						pierce -= 1
						continue
					_hit()
					return
				if explode_radius <= 0.0:
					var kb: Vector2 = vel.normalized() * (160.0 if element == "water" else 80.0)
					if pull:
						kb = (main.player.position - e.position).normalized() * 320.0
						main.spawn_effect("bolt", Vector2.ZERO, {"points": [main.player.position, e.position], "color": GameData.ELEMENTS["dark"]["color"]})
					main.player.strike(e, damage, element, kb)
					if q_hit:
						main.player._on_q_hit(e)
					if weaken and is_instance_valid(e):
						e.weak = maxf(e.weak, 4.0)
				hit_list.append(e)
				if pierce > 0 and explode_radius <= 0.0:
					pierce -= 1
					continue
				_hit()
				return
	else:
		# 빙벽에 막힘
		for w in get_tree().get_nodes_in_group("ice_walls"):
			if w.blocks(position):
				main.spawn_effect("spark", position, {"color": GameData.ELEMENTS["ice"]["color"]})
				queue_free()
				return
		var p = main.player
		# 얼음 거울: 대시하는 순간 맞은 탄을 얼려 되돌림
		if not p.dead and p.dash_time > 0.0 and p.lv("ice_mirror") > 0 and position.distance_to(p.position) < radius + Player.RADIUS + 6.0:
			team = "player"
			element = "ice"
			vel = -vel * 1.6
			damage = 10.0 * p.lv("ice_mirror") * p.power
			life = 1.5
			main.spawn_effect("ring", position, {"radius": 8.0, "color": GameData.ELEMENTS["ice"]["color"]})
			return
		if not p.dead and position.distance_to(p.position) < radius + Player.RADIUS:
			p.take_damage(damage)
			_hit()
			return
	# 불꽃 꼬리
	if element == "fire":
		trail_t -= delta
		if trail_t <= 0.0:
			trail_t = 0.03
			main.spawn_effect("burst", position, {"radius": 3.0, "color": Color("ffb04a"), "life": 0.2})
	# v0.14: 주인공 투사체는 원소 꼬리 입자 (얼음 = 파편, 꽃 = 꽃잎 …)
	if team == "player" and element != "" and (element != "fire" or arrow):
		trail_t -= delta
		if trail_t <= 0.0:
			trail_t = 0.07
			main.spawn_effect("elfx", position, {"el": element, "n": 2})
	queue_redraw()


func _hit() -> void:
	if shard:
		shard = false
		main.player.drop_shard(position)
	if land_zone != "":
		var z := EnemyZone.new()
		z.setup(main, land_zone, position, {"r": 24.0, "life": 4.0})
		main.add_entity(z)
	if patch == "ice":
		var a := SkillArea.new()
		a.setup_u(main, position, {"r": 22.0, "dur": 3.0, "tick": 0.6, "tdmg": 3.0 * main.player.power, "els": ["ice"], "color": GameData.ELEMENTS["ice"]["color"]})
		main.add_effect_node(a)
	if explode_radius > 0.0:
		# 범위 폭발: 반경 안의 모든 적에게 피해
		for e in get_tree().get_nodes_in_group("enemies"):
			var d: Vector2 = e.position - position
			if d.length() < explode_radius + e.radius:
				e.take_hit(damage, element, d.normalized() * 100.0)
		var col: Color = GameData.ELEMENTS[element]["color"] if element != "" else Color.WHITE
		main.spawn_effect("burst", position, {"radius": explode_radius, "color": col})
	queue_free()


func _draw() -> void:
	draw_circle(Vector2.ZERO, 2.5, Color(0, 0, 0, 0.3))   # 바닥 그림자
	draw_set_transform_matrix(main.counter)               # 탄은 공중에 떠 있게 똑바로
	var lift := Vector2(0, -7)
	if arrow:
		# 화살: 가는 선 (원소가 있으면 원소 색). 굵은 화살은 두껍게
		var sa: Vector2 = main.floor_dir_to_screen(vel).normalized()
		var acol: Color = Color("eef0ff") if element == "" else GameData.ELEMENTS[element]["color"].lightened(0.2)
		var w := 2.0 if radius >= 5.0 else 1.0
		draw_line(lift - sa * 7.0, lift + sa * 4.0, acol, w)
		draw_line(lift + sa * 4.0, lift + sa * 1.5 + sa.orthogonal() * 2.0, acol, 1.0)
		draw_line(lift + sa * 4.0, lift + sa * 1.5 - sa.orthogonal() * 2.0, acol, 1.0)
		draw_line(lift - sa * 7.0, lift - sa * 9.0 + sa.orthogonal() * 2.0, Color("a07850"), 1.0)
		draw_line(lift - sa * 7.0, lift - sa * 9.0 - sa.orthogonal() * 2.0, Color("a07850"), 1.0)
	elif team == "player" and element == "fire":
		draw_circle(lift, 4.0, Color("ff6a2a"))
		draw_circle(lift, 2.0, Color("fff0a0"))
	elif team == "player":
		# 월광 표창(흰 초승달) / 물살 화살(파란 물방울) — 날아가는 방향으로 길쭉하게
		var sd: Vector2 = main.floor_dir_to_screen(vel).normalized()
		var col := Color("bfe0ff") if element == "water" else Color("eef0ff")
		var core := Color("3fa9ff") if element == "water" else Color("9fb0ff")
		if element != "" and element != "water":
			core = GameData.ELEMENTS[element]["color"]
			col = core.lightened(0.4)
		if boomerang:
			sd = sd.rotated(Time.get_ticks_msec() * 0.03)   # 바람 칼날은 빙글빙글
		draw_line(lift - sd * 7.0, lift + sd * 4.0, Color(col, 0.35), 4.0)
		draw_line(lift - sd * 4.0, lift + sd * 4.0, core, 2.0)
		draw_circle(lift + sd * 3.0, 2.0, col)
	elif tex != null:
		# 그림이 있는 적 탄 (날아가는 방향으로 돌림)
		var sd2: Vector2 = main.floor_dir_to_screen(vel).normalized()
		draw_set_transform_matrix(main.counter * Transform2D(sd2.angle(), lift))
		draw_texture(tex, -tex.get_size() * 0.5)
	else:
		# 적 탄: 보라색 네모 (픽셀 느낌)
		draw_rect(Rect2(lift + Vector2(-2, -2), Vector2(4, 4)), ecolor)
		draw_rect(Rect2(lift + Vector2(-1, -1), Vector2(2, 2)), ecolor.lightened(0.7))
