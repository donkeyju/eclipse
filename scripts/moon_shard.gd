# moon_shard.gd
# ---------------------------------------------------------------
# v0.16 달 조각: E 를 쏘면 맞은 자리(적·벽)에 떨어지는 조각.
# 주인공이 그 위를 지나가면 주워서 E 를 한 발 다시 쓸 수 있음.
# "달 조각 자동 복귀" 보조 능력치(물살 화살·바람 칼날·서리 창·저승 사슬)가 있으면
# 정해진 시간 뒤 저절로 주인공에게 날아옴.
# 방을 깨면 남은 조각은 모두 돌아옴.
# ---------------------------------------------------------------
class_name MoonShard
extends Node2D

var main
var t := 0.0
var return_time := 0.0     # 0 이면 자동 복귀 없음
var flying := false        # 주인공에게 날아가는 중
const PICK_R := 16.0


func setup(_main, pos: Vector2, ret: float) -> void:
	main = _main
	return_time = ret
	# 벽 안이나 낭떠러지에 떨어졌으면 가장 가까운 걸을 수 있는 자리로 옮김
	if main.room_map.blocked(pos, 4.0):
		pos = main.room_map._nearest_free(pos, 4.0)
	position = pos
	add_to_group("moon_shards")


func _process(delta: float) -> void:
	t += delta
	var p = main.player
	if not is_instance_valid(p):
		return
	if return_time > 0.0 and t >= return_time:
		flying = true
	if flying:
		var to_p: Vector2 = p.position - position
		position += to_p.normalized() * minf(to_p.length(), 320.0 * delta)
	if position.distance_to(p.position) < PICK_R:
		pick_up()
		return
	z_index = int(position.x + position.y) - 2
	queue_redraw()


func pick_up() -> void:
	var p = main.player
	p.e_ammo = mini(p.e_ammo + 1, p.E_MAX)
	main.spawn_effect("ring", position, {"radius": 10.0, "color": Color("e8e4c0")})
	Sfx.play("pick", 0.05)
	queue_free()


func _draw() -> void:
	# 바닥의 달빛 (바닥 좌표로 그려서 납작한 타원)
	var pulse := 0.6 + 0.4 * sin(t * 5.0)
	draw_circle(Vector2.ZERO, 9.0, Color(0.75, 0.8, 1.0, 0.12 * pulse))
	# 똑바로 선 초승달 조각
	draw_set_transform_matrix(main.counter)
	var c := Vector2(0, -6 - 2.0 * sin(t * 3.0))
	draw_circle(c, 4.0, Color("e8e4c0"))
	draw_circle(c + Vector2(1.8, -1.0), 3.4, Color(0.12, 0.1, 0.18, 1.0))
	# 자동 복귀까지 남은 시간 (작은 호)
	if return_time > 0.0 and not flying:
		draw_arc(c, 7.0, -PI / 2, -PI / 2 + TAU * clampf(t / return_time, 0.0, 1.0), 16, Color(0.8, 0.85, 1.0, 0.5), 1.0)
