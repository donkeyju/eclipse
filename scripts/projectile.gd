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


func setup(_main, pos: Vector2, _vel: Vector2, dmg: float, _team: String, _element: String) -> void:
	main = _main
	position = pos
	vel = _vel
	damage = dmg
	team = _team
	element = _element


func _process(delta: float) -> void:
	position += vel * delta
	life -= delta
	# 방 밖, 또는 벽·소품(엄폐물)에 닿으면 멈춤. 낭떠러지 위는 날아서 지나감
	if life <= 0.0 or not main.ARENA.grow(-2).has_point(position) or main.room_map.char_at(main.room_map.cell_of(position)) in ["#", "t", "T", "d", "h", "f", "w", "s", "G", "M", "H", "x", "P", "g"]:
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
				if explode_radius <= 0.0:
					main.player.strike(e, damage, element, vel.normalized() * (160.0 if element == "water" else 80.0))
				hit_list.append(e)
				if pierce > 0 and explode_radius <= 0.0:
					pierce -= 1
					continue
				_hit()
				return
	else:
		var p = main.player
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
	queue_redraw()


func _hit() -> void:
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
	if team == "player" and element == "fire":
		draw_circle(lift, 4.0, Color("ff6a2a"))
		draw_circle(lift, 2.0, Color("fff0a0"))
	elif team == "player":
		# 월광 표창(흰 초승달) / 물살 화살(파란 물방울) — 날아가는 방향으로 길쭉하게
		var sd: Vector2 = main.floor_dir_to_screen(vel).normalized()
		var col := Color("bfe0ff") if element == "water" else Color("eef0ff")
		var core := Color("3fa9ff") if element == "water" else Color("9fb0ff")
		draw_line(lift - sd * 7.0, lift + sd * 4.0, Color(col, 0.35), 4.0)
		draw_line(lift - sd * 4.0, lift + sd * 4.0, core, 2.0)
		draw_circle(lift + sd * 3.0, 2.0, col)
	else:
		# 적 탄: 보라색 네모 (픽셀 느낌)
		draw_rect(Rect2(lift + Vector2(-2, -2), Vector2(4, 4)), Color("c050ff"))
		draw_rect(Rect2(lift + Vector2(-1, -1), Vector2(2, 2)), Color("ffd0ff"))
