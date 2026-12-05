# player.gd
# ---------------------------------------------------------------
# 주인공입니다. (지금은 검을 든 모습. 나중에 무기가 활·창 등으로 바뀔 수 있음)
#   - 이동: WASD / 방향키
#   - 공격: J 또는 마우스 왼쪽 (3타 콤보 베기)
#   - 대시: Space / Shift (대시 중 무적)
#   - 원소 스킬 1: Q (또는 마우스 오른쪽), 원소 스킬 2: E
#   - 조합 스킬: R (원소 2개를 가졌을 때만)
# 물리엔진 대신 "거리 계산"으로 충돌을 판단합니다. (초보자가 이해하기 쉬움)
# ---------------------------------------------------------------
class_name Player
extends Node2D

const RADIUS := 5.0          # 몸 크기(충돌 반지름)
const DASH_SPEED := 330.0
const DASH_TIME := 0.16
const DASH_COOLDOWN := 0.55

var main                      # main.gd (게임 관리자)를 가리킴
var max_hp := 100.0
var hp := 100.0
var speed := 95.0
var power := 1.0              # 공격력 배율 (보상으로 오름)
var facing := Vector2.RIGHT   # 마지막으로 움직인 방향
var aim := Vector2.RIGHT      # 공격/스킬을 쏘는 방향

var dash_time := 0.0
var dash_cd := 0.0
var dash_dir := Vector2.ZERO
var invuln := 0.0             # 무적 남은 시간
var attack_cd := 0.0
var attack_step := 0          # 콤보 몇 번째 타격인지 (0,1,2)
var combo_window := 0.0       # 이 시간 안에 다시 누르면 다음 타격으로 이어짐
var hurt_flash := 0.0
var walk_time := 0.0
var dead := false

# 원소 관련
var slots: Array = []         # 가진 원소 (최대 2개) 예: ["fire", "water"]
var levels := {}              # 원소별 레벨 예: {"fire": 2}
var skill_cd := {}            # 원소별 남은 쿨타임
var combo_cd := 0.0
var dash_attack_window := 0.0   # 대시 직후 이 시간 안에 공격하면 "대시 공격"


func reset_stats() -> void:
	max_hp = 100.0
	hp = max_hp
	power = 1.0
	slots.clear()
	levels.clear()
	skill_cd.clear()
	combo_cd = 0.0
	dead = false


func level_mult(el: String) -> float:
	# 레벨 1 = 100%, 레벨 2 = 130%, 레벨 3 = 160% ...
	return 1.0 + 0.3 * (levels.get(el, 1) - 1)


func has_combo() -> bool:
	return slots.size() >= 2


func _process(delta: float) -> void:
	if dead:
		return
	# --- 타이머 줄이기 ---
	dash_cd = max(dash_cd - delta, 0.0)
	invuln = max(invuln - delta, 0.0)
	attack_cd = max(attack_cd - delta, 0.0)
	combo_window = max(combo_window - delta, 0.0)
	hurt_flash = max(hurt_flash - delta, 0.0)
	combo_cd = max(combo_cd - delta, 0.0)
	dash_attack_window = max(dash_attack_window - delta, 0.0)
	for el in skill_cd.keys():
		skill_cd[el] = max(skill_cd[el] - delta, 0.0)

	# --- 이동 입력 ---
	var move_screen := Input.get_vector("move_left", "move_right", "move_up", "move_down")
	# 화면 기준 방향을 바닥 좌표 방향으로 바꿈 (위 키 = 화면 위쪽으로 걸어감)
	var move := Vector2.ZERO
	if move_screen.length() > 0.1:
		move = main.screen_dir_to_floor(move_screen).normalized() * min(move_screen.length(), 1.0)
	if move.length() > 0.1:
		facing = move.normalized()
		walk_time += delta
	# 조준: 마우스를 쓰면 마우스 쪽, 아니면 보고 있는 방향
	if GameData.mouse_aim:
		var to_mouse: Vector2 = main.world.get_local_mouse_position() - position
		if to_mouse.length() > 2.0:
			aim = to_mouse.normalized()
	else:
		aim = facing

	if dash_time > 0.0:
		dash_time -= delta
		position += dash_dir * DASH_SPEED * delta
		if dash_time <= 0.0:
			dash_attack_window = 0.15
		main.spawn_effect("after", position, {"flip": main.floor_dir_to_screen(dash_dir).x < 0})
	else:
		position += move * speed * delta

	# 경기장 밖으로 못 나가게
	position = main.clamp_to_arena(position, RADIUS + 2)

	# --- 행동 입력 ---
	if Input.is_action_just_pressed("dash") and dash_cd <= 0.0:
		dash_dir = move.normalized() if move.length() > 0.1 else facing
		dash_time = DASH_TIME
		dash_cd = DASH_COOLDOWN
		invuln = max(invuln, DASH_TIME + 0.05)
		attack_cd = 0.0   # 대시로 공격 후딜레이를 끊을 수 있음 (캔슬)
		Sfx.play("dash")
	if Input.is_action_just_pressed("attack") and (dash_time > 0.0 or dash_attack_window > 0.0):
		_dash_attack()
	elif Input.is_action_pressed("attack") and attack_cd <= 0.0:
		_melee_attack()
	if Input.is_action_just_pressed("skill_1") and slots.size() >= 1:
		cast_element(slots[0])
	if Input.is_action_just_pressed("skill_2") and slots.size() >= 2:
		cast_element(slots[1])
	if Input.is_action_just_pressed("combo"):
		cast_combo()

	z_index = int(position.x + position.y)   # 화면 아래쪽(바닥 x+y 가 큰 쪽)일수록 앞에 그림
	queue_redraw()


# ===== 기본 공격: 3타 콤보 베기 =====
func _melee_attack() -> void:
	if combo_window <= 0.0:
		attack_step = 0
	var damages := [10.0, 10.0, 18.0]
	var ranges := [26.0, 26.0, 32.0]
	var dmg: float = damages[attack_step] * power
	var reach: float = ranges[attack_step]
	var knock := 110.0 if attack_step < 2 else 240.0

	# 부채꼴(앞쪽 130도) 안의 적에게 피해
	var hit_any := false
	for e in get_tree().get_nodes_in_group("enemies"):
		var d: Vector2 = e.position - position
		if d.length() < reach + e.radius and abs(aim.angle_to(d)) < deg_to_rad(65):
			e.take_hit(dmg, "", d.normalized() * knock)
			hit_any = true
	Sfx.play("swing")
	if hit_any:
		# 맞혔을 때만 히트스톱 + 흔들림. 3타째는 더 세게
		main.hitstop(0.05 if attack_step < 2 else 0.1)
		main.shake(1.5 if attack_step < 2 else 3.5)
		Sfx.play("hit" if attack_step < 2 else "heavy")

	main.spawn_effect("slash", position, {"dir": aim, "radius": reach, "big": attack_step == 2})
	position += aim * 4.0   # 살짝 앞으로 내딛기
	attack_cd = 0.22 if attack_step < 2 else 0.45
	combo_window = 0.5
	attack_step = (attack_step + 1) % 3


# ===== 대시 공격: 대시 중(또는 직후)에 공격 → 앞으로 쭉 찌르며 돌진 =====
func _dash_attack() -> void:
	dash_time = 0.0
	dash_attack_window = 0.0
	var dir := dash_dir
	var start := position
	position = main.clamp_to_arena(position + dir * 22.0, RADIUS + 2)
	var hit_any := false
	for e in get_tree().get_nodes_in_group("enemies"):
		# 찌르기 선(start → 앞으로 40픽셀)에 가까운 적
		var to_e: Vector2 = e.position - start
		var along := to_e.dot(dir)
		var side := absf(to_e.cross(dir))
		if along > -4.0 and along < 44.0 and side < 10.0 + e.radius:
			e.take_hit(16.0 * power, "", dir * 300.0)
			hit_any = true
	main.spawn_effect("thrust", start, {"dir": dir})
	attack_cd = 0.3
	Sfx.play("swing", 0.0)
	if hit_any:
		main.hitstop(0.09)
		main.shake(3.0)
		Sfx.play("heavy")


# ===== 원소 스킬 =====
func cast_element(el: String) -> void:
	if skill_cd.get(el, 0.0) > 0.0:
		return
	skill_cd[el] = GameData.ELEMENTS[el]["cooldown"]
	var m := level_mult(el) * power
	match el:
		"fire":
			# 화염구: 날아가다 부딪히면 폭발
			var p := Projectile.new()
			p.setup(main, position + aim * 8.0, aim * 220.0, 14.0 * m, "player", "fire")
			p.explode_radius = 22.0 + 4.0 * (levels.get(el, 1) - 1)
			main.add_entity(p)
			Sfx.play("fire")
		"lightning":
			_chain_lightning(12.0 * m, 3 + levels.get(el, 1) - 1)
			Sfx.play("zap")
		"water":
			var r: float = 50.0 + 6.0 * (levels.get(el, 1) - 1)
			for e in get_tree().get_nodes_in_group("enemies"):
				var d: Vector2 = e.position - position
				if d.length() < r + e.radius:
					e.take_hit(8.0 * m, "water", d.normalized() * 160.0)
			main.spawn_effect("ring", position, {"radius": r, "color": GameData.ELEMENTS["water"]["color"]})
			Sfx.play("water")


func _chain_lightning(dmg: float, jumps: int) -> void:
	var points := [position]
	var hit := []
	var from := position
	var search := 150.0
	for i in jumps:
		var best = null
		var best_d := search
		for e in get_tree().get_nodes_in_group("enemies"):
			if e in hit:
				continue
			var dist: float = from.distance_to(e.position)
			if dist < best_d:
				best_d = dist
				best = e
		if best == null:
			break
		hit.append(best)
		points.append(best.position)
		from = best.position
		search = 90.0   # 두 번째부터는 가까운 적에게만 튕김
	if hit.is_empty():
		points.append(position + aim * 60.0)   # 적이 없으면 허공에 번쩍
	for e in hit:
		e.take_hit(dmg, "lightning", Vector2.ZERO)
	main.spawn_effect("bolt", Vector2.ZERO, {"points": points, "color": GameData.ELEMENTS["lightning"]["color"]})


# ===== 조합 스킬 (R) =====
func cast_combo() -> void:
	if not has_combo():
		main.hud.show_message("원소를 2개 모으면 조합 스킬이 열려요!")
		return
	if combo_cd > 0.0:
		return
	combo_cd = GameData.COMBO_COOLDOWN
	var key := GameData.combo_key(slots[0], slots[1])
	var m := (level_mult(slots[0]) + level_mult(slots[1])) * 0.5 * power
	main.hud.show_message(GameData.COMBOS[key]["name"] + "!", GameData.COMBOS[key]["color"])
	main.shake(4.0)
	main.hitstop(0.08)
	Sfx.play("boom")
	match key:
		"fire+lightning":
			# 플라즈마 폭풍: 적 위치(없으면 주변 아무데나)에 불벼락 6번
			var enemies := get_tree().get_nodes_in_group("enemies")
			for i in 6:
				var target: Vector2
				if enemies.size() > 0:
					target = enemies[i % enemies.size()].position + Vector2(randf_range(-6, 6), randf_range(-6, 6))
				else:
					target = position + aim * 50.0 + Vector2(randf_range(-40, 40), randf_range(-30, 30))
				var a := SkillArea.new()
				a.setup_strike(main, target, 34.0, 30.0 * m, 0.25 + i * 0.12)
				main.add_effect_node(a)
		"fire+water":
			var a := SkillArea.new()
			a.setup_cloud(main, main.clamp_to_arena(position + aim * 50.0, 0), 58.0, 6.0 * m, 4.0, 25.0 * m)
			main.add_effect_node(a)
		"lightning+water":
			var a := SkillArea.new()
			a.setup_tide(main, position, 150.0, 28.0 * m)
			main.add_effect_node(a)


# ===== 피해 받기 =====
func take_damage(amount: float) -> void:
	if invuln > 0.0 or dead:
		return
	hp -= amount
	invuln = 0.7
	hurt_flash = 0.25
	main.shake(4.0)
	main.hitstop(0.08)
	Sfx.play("hurt", 0.0)
	main.spawn_effect("text", position, {"text": str(int(amount)), "color": Color("ff5050")})
	if hp <= 0.0:
		hp = 0.0
		dead = true
		main.on_player_dead()


func heal(amount: float) -> void:
	hp = min(hp + amount, max_hp)


# ===== 그리기 =====
func _draw() -> void:
	# 그림자 (바닥에 그림 → 자동으로 납작한 타원)
	draw_circle(Vector2.ZERO, 5.0, Color(0, 0, 0, 0.35))
	# 여기부터는 똑바로 선 그림 (아이소메트릭 비틀림을 되돌림)
	draw_set_transform_matrix(main.counter)
	# 무적일 때 깜빡임
	if invuln > 0.0 and dash_time <= 0.0 and int(invuln * 20) % 2 == 0:
		return
	var screen_facing: Vector2 = main.floor_dir_to_screen(facing)
	var screen_aim: Vector2 = main.floor_dir_to_screen(aim).normalized()
	var bob := Vector2(0, -1) if int(walk_time * 8) % 2 == 0 else Vector2.ZERO
	PixelArt.draw_sprite(self, PixelArt.HERO, PixelArt.HERO_PAL, Vector2(0, -7) + bob, 1.0, screen_facing.x < 0, hurt_flash * 4.0)
	# 칼 (조준 방향으로)
	var hand := screen_aim * 6.0 + Vector2(0, -5)
	draw_line(hand, hand + screen_aim * 8.0, Color("dfe8f5"), 1.0)
	# 원소를 가졌으면 발밑에 작은 원소 점 표시
	for i in slots.size():
		var col: Color = GameData.ELEMENTS[slots[i]]["color"]
		draw_rect(Rect2(Vector2(-4 + i * 6, 2), Vector2(2, 2)), col)
