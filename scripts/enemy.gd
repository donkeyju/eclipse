# enemy.gd
# ---------------------------------------------------------------
# 적 하나입니다. kind(종류)에 따라 행동이 달라집니다.
#   slime  : 주인공을 졸졸 쫓아와 몸통 박치기
#   archer : 거리를 두고 화살(탄)을 쏨
#   brute  : 잠깐 힘을 모았다가 돌진
#   boss   : 탄막 / 돌진 / 졸개 소환을 번갈아 사용
#
# ★ 원소 반응 (이 게임의 핵심 재미) ★
#   적에게 원소 상태가 남아 있을 때 "다른 원소"로 때리면 반응이 터집니다.
#   - 젖음 + 번개  → 감전 : 피해 2배 + 1초 기절
#   - 화상 + 물 / 젖음 + 불 → 증발 : 추가 피해 15
#   - 대전 + 불 / 화상 + 번개 → 과부하 : 주변 폭발 (다른 적도 피해)
# ---------------------------------------------------------------
class_name Enemy
extends Node2D

const STATS := {
	"slime":  {"hp": 30.0, "speed": 34.0, "radius": 9.0, "dmg": 10.0},
	"archer": {"hp": 24.0, "speed": 30.0, "radius": 9.0, "dmg": 8.0},
	"brute":  {"hp": 70.0, "speed": 26.0, "radius": 12.0, "dmg": 18.0},
	"boss":   {"hp": 900.0, "speed": 26.0, "radius": 20.0, "dmg": 22.0},
}

var main
var kind := "slime"
var hp := 30.0
var max_hp := 30.0
var speed := 40.0
var radius := 6.0
var contact_dmg := 10.0

var knock_vel := Vector2.ZERO   # 맞고 밀려나는 속도
var wall_slam_cd := 0.0          # 벽 쾅 연속 방지
var drop_h := 70.0               # 등장할 때 떨어지는 높이 (그리기만 위로 띄움)
var flash := 0.0
var ai_timer := 0.0
var ai_state := "move"
var charge_dir := Vector2.ZERO
var boss_pattern := 0

# 원소 상태 (남은 시간, 초)
var burn := 0.0       # 화상: 0.5초마다 피해
var wet := 0.0        # 젖음: 이동 속도 절반
var charged := 0.0    # 대전: 번개를 맞은 상태
var stun := 0.0       # 기절: 못 움직임
var burn_tick := 0.0
var stagger := 0.0    # 맞으면 잠깐 경직 (행동 멈춤)
var squash := 0.0     # 맞으면 납작해졌다 돌아오는 연출

# v0.10: 1스테이지 몬스터 그림 (48x48 칸 가로 한 줄, 발 줄 44, SW = 왼쪽 아래를 봄 / NW = 왼쪽 위)
const SPRITE_SET := {"slime": "s1_bakbeolle", "archer": "s1_seed_spitter", "brute": "s1_gulleobak"}
const ACTIONS := ["idle", "walk", "windup", "attack", "roll", "hit", "death"]
static var msheets := {}       # "slime/SW/walk" -> 그림
var anim_t := 0.0              # 동작 그림 넘기기용 시간
var attack_t := 0.0            # 공격 그림을 보여 줄 남은 시간 (쏘기·박치기 직후)
var moved := false             # 이번 프레임에 움직였는지 (걷기/서 있기 고르기)
var face_back := false         # 화면 위쪽을 보는 중이면 NW 그림
var face_flip := false         # 오른쪽을 보면 좌우 반전


static func _load_msheets() -> void:
	if not msheets.is_empty():
		return
	for kind in SPRITE_SET.keys():
		for dir in ["SW", "NW"]:
			for act in ACTIONS:
				var path := "res://art/sprites/monsters/%s/%s_%s.png" % [SPRITE_SET[kind], dir, act]
				if ResourceLoader.exists(path):
					msheets["%s/%s/%s" % [kind, dir, act]] = load(path)


func setup(_main, _kind: String, room: int) -> void:
	main = _main
	kind = _kind
	var s: Dictionary = STATS[kind]
	# 방이 깊어질수록 체력이 15%씩 늘어남
	max_hp = s["hp"] * (1.0 + 0.15 * (room - 1))
	hp = max_hp
	speed = s["speed"]
	radius = s["radius"]
	contact_dmg = s["dmg"]
	ai_timer = randf_range(0.5, 1.5)
	add_to_group("enemies")
	_load_msheets()


func _process(delta: float) -> void:
	var player = main.player
	# 등장: 위에서 떨어지듯 내려옴 (떨어지는 동안은 아무것도 안 함)
	if drop_h > 0.0:
		drop_h = max(drop_h - 280.0 * delta, 0.0)
		if drop_h == 0.0:
			main.spawn_effect("ring", position, {"radius": radius + 8.0, "color": Color("c06080")})
			main.shake(1.5)
		queue_redraw()
		return
	flash = max(flash - delta, 0.0)
	anim_t += delta
	attack_t = max(attack_t - delta, 0.0)
	ai_timer -= delta
	wet = max(wet - delta, 0.0)
	charged = max(charged - delta, 0.0)
	stun = max(stun - delta, 0.0)
	stagger = max(stagger - delta, 0.0)
	squash = max(squash - delta * 5.0, 0.0)

	# 화상 지속 피해
	if burn > 0.0:
		burn -= delta
		burn_tick += delta
		if burn_tick >= 0.5:
			burn_tick = 0.0
			take_hit(3.0, "", Vector2.ZERO, false)
			if hp <= 0.0:
				return

	var prev_pos := position
	# 불씨 바닥 위에 있으면 적도 불이 붙음
	if kind != "boss" and main.room_map.is_hazard(position) and burn <= 0.0:
		burn = 1.0
	# 넉백(밀려남)
	position += knock_vel * delta
	knock_vel = knock_vel.move_toward(Vector2.ZERO, 700.0 * delta)

	# 보스는 경직 안 됨 (돌진 중에도 안 멈춤)
	var staggered := stagger > 0.0 and kind != "boss" and ai_state != "charge"
	if stun <= 0.0 and not staggered and not player.dead:
		var slow := 0.5 if wet > 0.0 else 1.0
		match kind:
			"slime":
				_chase(player.position, speed * slow, delta)
			"archer":
				_archer_ai(player, slow, delta)
			"brute":
				_brute_ai(player, slow, delta)
			"boss":
				_boss_ai(player, slow, delta)

	# 적끼리 겹치지 않게 살짝 밀어내기
	for other in get_tree().get_nodes_in_group("enemies"):
		if other == self:
			continue
		var d: Vector2 = position - other.position
		var min_d: float = radius + other.radius
		if d.length() < min_d and d.length() > 0.01:
			position += d.normalized() * (min_d - d.length()) * 0.5

	position = main.clamp_to_arena(position, radius)
	var before_wall := position
	position = main.room_map.resolve(prev_pos, position, radius * 0.7)
	# 벽 쾅! 세게 밀려나다가 벽·소품에 부딪히면 추가 피해 + 큰 흔들림
	if knock_vel.length() > 150.0 and before_wall.distance_to(position) > 0.5 and wall_slam_cd <= 0.0:
		wall_slam_cd = 0.4
		var slam: float = 12.0 * main.player.power * minf(knock_vel.length() / 250.0, 1.6)
		knock_vel = -knock_vel * 0.25   # 살짝 튕겨 나옴
		stun = max(stun, 0.5)
		main.spawn_effect("burst", position, {"radius": 18.0, "color": Color("e8e0d0")})
		main.spawn_effect("text", position + Vector2(0, -6), {"text": "쾅!", "color": Color("ffe14d"), "big": true})
		main.shake(4.0)
		main.hitstop(0.07)
		main.zoom_punch(0.06)
		Sfx.play("heavy", 0.0)
		take_hit(slam, "", Vector2.ZERO, true)
		if hp <= 0.0:
			return
	wall_slam_cd = max(wall_slam_cd - delta, 0.0)
	z_index = int(position.x + position.y)
	moved = position.distance_to(prev_pos) > 0.05
	# 바라보는 방향: 돌진 중이면 돌진 방향, 아니면 주인공 쪽
	var look: Vector2 = charge_dir if ai_state in ["windup", "charge"] and charge_dir != Vector2.ZERO else player.position - position
	var sc: Vector2 = main.floor_dir_to_screen(look)
	face_flip = sc.x > 0
	face_back = sc.y < -0.15

	# 몸통 박치기 피해 (대시 중인 주인공은 몸을 통과 → 안 맞음)
	var to_me: Vector2 = position - player.position
	if to_me.length() < radius + Player.RADIUS and player.dash_time <= 0.0:
		player.take_damage(contact_dmg)
		attack_t = 0.3   # 박치기 그림
		# v0.9: 몸이 겹치지 않을 만큼만 자리를 옮김 (예전엔 매 프레임 밀어서 적이 칼 닿는 거리 밖으로 날아갔음)
		var away := to_me.normalized() if to_me.length() > 0.1 else Vector2.RIGHT.rotated(randf() * TAU)
		var want_pos: Vector2 = player.position + away * (radius + Player.RADIUS + 0.5)
		position = main.room_map.resolve(position, main.clamp_to_arena(want_pos, radius), radius * 0.7)

	queue_redraw()


func _chase(target: Vector2, spd: float, delta: float) -> void:
	position += (target - position).normalized() * spd * delta


func _archer_ai(player, slow: float, delta: float) -> void:
	var d: Vector2 = player.position - position
	if ai_state == "aim":
		# 쏘기 직전 0.4초 동안 멈춰서 번쩍임 (플레이어에게 신호)
		if ai_timer <= 0.0:
			_shoot(d.normalized(), 90.0)
			ai_state = "move"
			ai_timer = randf_range(1.8, 2.6)
		return
	# 너무 가까우면 멀어지고, 너무 멀면 다가감
	if d.length() < 70.0:
		position -= d.normalized() * speed * slow * delta
	elif d.length() > 120.0:
		position += d.normalized() * speed * slow * delta
	if ai_timer <= 0.0:
		ai_state = "aim"
		ai_timer = 0.4


func _brute_ai(player, slow: float, delta: float) -> void:
	var d: Vector2 = player.position - position
	match ai_state:
		"move":
			_chase(player.position, speed * slow, delta)
			if d.length() < 100.0 and ai_timer <= 0.0:
				ai_state = "windup"
				ai_timer = 0.6
				charge_dir = d.normalized()
		"windup":
			charge_dir = d.normalized()
			if ai_timer <= 0.0:
				ai_state = "charge"
				ai_timer = 0.45
		"charge":
			position += charge_dir * 210.0 * slow * delta   # v0.6: 더 빠르고 날카로운 돌진
			if ai_timer <= 0.0:
				ai_state = "move"
				ai_timer = 1.3


func _boss_ai(player, slow: float, delta: float) -> void:
	var d: Vector2 = player.position - position
	match ai_state:
		"move":
			_chase(player.position, speed * slow, delta)
			if ai_timer <= 0.0:
				boss_pattern = (boss_pattern + 1) % 3
				ai_state = "windup"
				ai_timer = 0.7
		"windup":
			charge_dir = d.normalized()
			if ai_timer <= 0.0:
				match boss_pattern:
					0:  # 사방으로 탄 12발
						for i in 12:
							_shoot(Vector2.RIGHT.rotated(TAU * i / 12.0 + randf() * 0.2), 70.0)
						ai_state = "move"
						ai_timer = 2.5
					1:  # 돌진
						ai_state = "charge"
						ai_timer = 0.7
					2:  # 슬라임 2마리 소환 (최대 6마리까지)
						if get_tree().get_nodes_in_group("enemies").size() < 7:
							main.spawn_enemy("slime", position + Vector2(-24, 10))
							main.spawn_enemy("slime", position + Vector2(24, 10))
						ai_state = "move"
						ai_timer = 2.5
		"charge":
			position += charge_dir * 140.0 * slow * delta
			if ai_timer <= 0.0:
				ai_state = "move"
				ai_timer = 2.0


func _shoot(dir: Vector2, spd: float) -> void:
	Sfx.play("shoot")
	attack_t = 0.3   # 쏘는 그림
	var p := Projectile.new()
	p.setup(main, position + dir * (radius + 2), dir * spd, 8.0 if kind != "boss" else 12.0, "enemy", "")
	main.add_entity(p)


# ===== 맞았을 때 =====
# element: "fire"/"lightning"/"water" 또는 "" (원소 없음)
func take_hit(dmg: float, element: String, knock: Vector2, show_text: bool = true, crit: bool = false) -> void:
	if hp <= 0.0:
		return
	var reaction := ""
	if element != "":
		var result := _apply_element(element, dmg)
		dmg = result[0]
		reaction = result[1]
	hp -= dmg
	flash = 0.12
	if knock.length() > 0.0:
		stagger = 0.18
		squash = 1.0
	knock_vel += knock * (0.25 if kind == "boss" else 1.0)
	if show_text:
		var col: Color = Color.WHITE if element == "" else GameData.ELEMENTS[element]["color"]
		if crit:
			main.spawn_effect("text", position, {"text": str(int(dmg)) + "!", "color": Color("ffd23a"), "crit": true})
		else:
			main.spawn_effect("text", position, {"text": str(int(dmg)), "color": col, "big": dmg >= 15.0})
		# 맞은 자리에 불꽃 튀기 (원소 색)
		main.spawn_effect("spark", position, {"color": col if not crit else Color("ffd23a"), "big": crit or dmg >= 15.0})
	else:
		main.spawn_effect("text", position, {"text": str(int(dmg)), "color": Color("ff9b3d"), "small": true})
	if reaction != "":
		main.spawn_effect("text", position, {"lift": 12.0, "text": reaction + "!", "color": Color("ffffff"), "big": true})
	if hp <= 0.0:
		die()


# 원소 반응 계산. [바뀐 피해량, 반응 이름] 을 돌려줍니다.
func _apply_element(el: String, dmg: float) -> Array:
	var reaction := ""
	match el:
		"fire":
			if wet > 0.0:
				reaction = "증발"
				dmg += 15.0
				wet = 0.0
			elif charged > 0.0:
				reaction = "과부하"
				charged = 0.0
				main.overload_explosion(position, self)
			else:
				burn = 3.0
		"lightning":
			if wet > 0.0:
				reaction = "감전"
				dmg *= 2.0
				stun = 1.0
				wet = 0.0
			elif burn > 0.0:
				reaction = "과부하"
				burn = 0.0
				main.overload_explosion(position, self)
			else:
				charged = 3.0
		"water":
			if burn > 0.0:
				reaction = "증발"
				dmg += 15.0
				burn = 0.0
			else:
				wet = 3.0
	return [dmg, reaction]


func die() -> void:
	remove_from_group("enemies")
	main.spawn_effect("burst", position, {"radius": radius + 6, "color": Color("ffffff")})
	main.spawn_effect("spark", position, {"color": Color("ffffff"), "big": true})
	# 엽전 떨어뜨림 (보스는 많이)
	if kind == "boss":
		main.drop_coins(position, 25)
	elif randf() < 0.45:
		main.drop_coins(position, randi_range(1, 2))
	# 불씨 터짐 강화: 쓰러진 자리에서 폭발
	var hk: int = main.player.lv("heat_kill")
	if hk > 0:
		main.spawn_effect("burst", position, {"radius": 26.0, "color": Color("ff7a2a")})
		for e in get_tree().get_nodes_in_group("enemies"):
			if e != self and e.position.distance_to(position) < 26.0 + e.radius:
				e.call_deferred("take_hit", 10.0 * hk * main.player.power, "", (e.position - position).normalized() * 140.0)
	# 쓰러지는 그림을 효과로 남김 (그림이 있는 몬스터만)
	var dt = msheets.get("%s/%s/death" % [kind, "NW" if face_back else "SW"])
	if dt != null:
		main.spawn_effect("mdeath", position, {"tex": dt, "flip": face_flip, "life": 0.45})
	main.on_enemy_killed(self)
	queue_free()


# 지금 상태에 맞는 동작 이름
func _action() -> String:
	if flash > 0.0 or stagger > 0.0:
		return "hit"
	if kind == "brute" and ai_state == "charge":
		return "roll"
	if ai_state == "windup" or ai_state == "aim":
		return "windup"
	if attack_t > 0.0:
		return "attack"
	return "walk" if moved else "idle"


# 새 그림으로 몬스터 그리기 (발 = 칸 안의 (24, 44))
func _draw_sheet(shake: Vector2, f: float, tint: Color) -> void:
	var dir := "NW" if face_back else "SW"
	var act := _action()
	var tex = msheets.get("%s/%s/%s" % [kind, dir, act])
	if tex == null:
		tex = msheets.get("%s/%s/idle" % [kind, dir])
	var frames := int(tex.get_width() / 48)
	var fps := 12.0 if act == "roll" else (6.0 if act == "windup" else 8.0)
	var fr := int(anim_t * fps) % frames
	if act == "attack":
		fr = mini(int((0.3 - attack_t) / 0.1), frames - 1)
	if face_flip:
		draw_set_transform_matrix(main.counter * Transform2D(0.0, Vector2(1.0 + squash * 0.3, 1.0 - squash * 0.3), 0.0, Vector2(0, radius * 0.9 * squash * 0.3)) * Transform2D(0, Vector2(-1, 1), 0, Vector2.ZERO))
	var c := Color(tint.r * (1.0 + f), tint.g * (1.0 + f), tint.b * (1.0 + f))
	draw_texture_rect_region(tex, Rect2(Vector2(-24, -44 - drop_h) + shake, Vector2(48, 48)), Rect2(fr * 48, 0, 48, 48), c)


func _draw() -> void:
	# 그림자 (바닥)
	draw_circle(Vector2.ZERO, radius * 0.9, Color(0, 0, 0, 0.35))
	# 맞으면 옆으로 납작 → 원래대로. counter 로 똑바로 세우고 크기도 바꿈
	var sq := squash * 0.3
	var up: Transform2D = main.counter
	var px := 2.0   # v0.4: 주인공이 48픽셀이 되어 적 임시 그림도 2배로 키움 (나중에 새 그림으로 교체)
	# 돌진 예고: 바닥에 빨간 돌진 경로를 그림 (점점 진해짐)
	if ai_state == "windup" and (kind == "brute" or (kind == "boss" and boss_pattern == 1)):
		var a := clampf(1.0 - ai_timer / 0.7, 0.2, 1.0)
		var length := 120.0 if kind == "brute" else 130.0
		var side := charge_dir.orthogonal() * radius * 0.8
		draw_colored_polygon(PackedVector2Array([side, charge_dir * length + side, charge_dir * length - side, -side]), Color(1, 0.2, 0.2, 0.25 * a))
	var base := Vector2(0, -radius * 1.1 - drop_h)   # 그림 가운데를 발밑보다 위로 (+ 떨어지는 높이)
	var squash_t := Transform2D(0.0, Vector2(1.0 + sq, 1.0 - sq), 0.0, Vector2(0, radius * 0.9 * sq))
	draw_set_transform_matrix(up * squash_t)
	var flip: bool = main.floor_dir_to_screen(main.player.position - position).x < 0
	var shake := Vector2.ZERO
	if ai_state == "windup" or ai_state == "aim":
		shake = Vector2(randf_range(-1, 1), 0)   # 공격 직전 부들부들
	var tint := Color(1, 1, 1)
	if wet > 0.0:
		tint = Color(0.6, 0.8, 1.3)
	var f := flash * 8.0
	if (ai_state == "windup" or ai_state == "aim") and int(ai_timer * 15) % 2 == 0:
		f = 0.6
	if SPRITE_SET.has(kind):
		_draw_sheet(shake, f, tint)
	else:
		# 보스는 아직 새 그림이 없어서 예전 임시 그림
		PixelArt.draw_sprite(self, PixelArt.BRUTE, PixelArt.BOSS_PAL, base * 1.6 + shake, px * 2.0, flip, f, tint)
	draw_set_transform_matrix(up)
	var top := -radius * (4.0 if kind == "boss" else 2.4) - 4.0   # 머리 위 높이
	# 원소 상태 아이콘 (머리 위 작은 점)
	var icons := []
	if burn > 0.0: icons.append(GameData.ELEMENTS["fire"]["color"])
	if charged > 0.0: icons.append(GameData.ELEMENTS["lightning"]["color"])
	if wet > 0.0: icons.append(GameData.ELEMENTS["water"]["color"])
	for i in icons.size():
		draw_rect(Rect2(Vector2(-icons.size() * 2 + i * 4, top - 4), Vector2(3, 3)), icons[i])
	if stun > 0.0:
		draw_string(GameData.small_font, Vector2(-5, top - 6), "★", HORIZONTAL_ALIGNMENT_LEFT, -1, 10, Color("ffe14d"))
	# 작은 체력바 (보스는 화면 위에 큰 바)
	if kind != "boss" and hp < max_hp:
		draw_rect(Rect2(-radius, 4, radius * 2, 2), Color("301018"))
		draw_rect(Rect2(-radius, 4, radius * 2 * hp / max_hp, 2), Color("e04050"))
