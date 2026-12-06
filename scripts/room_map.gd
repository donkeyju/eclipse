# room_map.gd
# ---------------------------------------------------------------
# v0.5: 방 하나의 "지도"입니다. 글자로 그린 배치표(LAYOUTS)를 읽어서
#   - 바닥 타일(그림 파일)을 깔고
#   - 벽·소품(엄폐물), 항아리·상자, 함정 바닥, 게이트 자리를 만듭니다.
# 방은 칸(셀) 단위로 나뉩니다. 한 칸 = 바닥 좌표 24 x 24 = 화면에서 48 x 24 마름모.
#
# 배치표 글자 뜻
#   .  바닥        ,  돌길 바닥      ~  불씨 바닥(밟으면 피해)
#   #  돌담(벽)    (빈칸) 낭떠러지(못 지나감)
#   t  장승        T  불탄 장승      d  돌하르방      f  울타리
#   w  장작더미    s  짚더미         h  초가집
#   p  항아리(깨면 엽전)             c  보물상자(3번 때리면 엽전 많이)
#   G  게이트 자리 (방을 깨면 문이 생김)   S  주인공 시작 위치
#   (v0.10 마을용) H  불 꺼진 초가집   x  모닥불   P  큰 박   g  박 덩굴   *  풀·꽃·덩굴 (지나갈 수 있음)
# ---------------------------------------------------------------
class_name RoomMap
extends Node2D

const CELL := 24.0

const LAYOUTS := {
	"plaza": [
		"#####G###G###",
		"#.....,.....d",
		"#.s...,...t..",
		"#.....,......",
		"#..~~.,..p...",
		"#..~~.,......",
		"#,,,,,,,,,,,,",
		"#.....,..~~..",
		"#.t...,..~~..",
		"#.....,......",
		"#.p...,...w..",
		"#.....,.....c",
		"#.....S......",
	],
	"ell": [
		"####G####G###",
		"#....,,......",
		"#.t..,,...d..",
		"#....,,..~~..",
		"#.p..,,..~~..",
		"#....,,......",
		"#....,,.p....",
		"#.~..,,      ",
		"#.~..,,      ",
		"#....,,      ",
		"#.w..,,      ",
		"#.c..,,      ",
		"#....S.      ",
	],
	"lanes": [
		"#####G#G#####",
		"#............",
		"#.##.....##..",
		"#.#~.....~#..",
		"#...........p",
		"#....###.....",
		"#....#c#.....",
		"#............",
		"#..........t.",
		"#.~~.....~~..",
		"#.##..p..##..",
		"#............",
		"#.....S......",
	],
	"islands": [
		"#####G###G###",
		"#.....  .....",
		"#.d...  ..p..",
		"#.....  .....",
		"#..,,,,,,,...",
		"#..,  ~  ,...",
		"#  ,  ~  ,  .",
		"#..,  ~  ,...",
		"#..,,,,,,,...",
		"#.....  .....",
		"#.c...  ..t..",
		"#.....  .....",
		"#.....S......",
	],
	"totems": [
		"####G###G####",
		"#............",
		"#.t..T..t..T.",
		"#............",
		"#..~...~...~.",
		"#.T..t..T..t.",
		"#............",
		"#.p.~...~..p.",
		"#.t..T..t..T.",
		"#............",
		"#..w.....s...",
		"#.....c......",
		"#.....S......",
	],
	"boss": [
		"#######G#######",
		"#.............d",
		"#.t.........t..",
		"#..............",
		"#...~~...~~....",
		"#...~~...~~....",
		"#..............",
		"#,,,,,,,,,,,,,,",
		"#..............",
		"#...~~...~~....",
		"#...~~...~~....",
		"#..............",
		"#.t.........t..",
		"#..............",
		"#......S.......",
	],
	# v0.6 시작 마을 (프롤로그): 1~6 = 마을 사람 자리, G = 전투로 나가는 홍살문
	"village": [
		# v0.10: ㄷ자 마을길 (위 길 → 왼쪽 길 → 아래 길). S 집 앞에서 출발해 아래 길 → 왼쪽 → 위 길 끝 홍살문(G)
		# 곁길 끝마다 마을 사람 한 명씩: 1 삼승할망(제단) 2 무쇠 장인(대장간) 3 촌장 4 도깨비 상인(박 덩굴) 5 바람 아이(짚더미) 6 하르방
		"#################G##",
		"#.,,,,,,,,,,,,,,,,.w",
		"#H,,,,,,,,,,,,,,,,..",
		"#.,,..*H.,....,....*",
		"#.,,.....5..*.4.....",
		"#.,,....s.s..g.g..H.",
		"#.,,,,2x...g....*...",
		"#d,,.w........*.....",
		"#.,,.*...*..g..P.*..",
		"#6,,...*t1t..*....H.",
		"#.,,..g..,.*....g...",
		"#d,,.....,..........",
		"#.,,,,,,,,,,,,,,,,,s",
		"#.,,,,,,,,,,,,,,,S,.",
		"#H......*....,.*....",
		"#...*H....*H.3.w....",
	],
	"market": [
		"#####G###G###",
		"#............",
		"#.t.......t..",
		"#............",
		"#............",
		"#....,,,.....",
		"#....,M,.....",
		"#....,,,.....",
		"#............",
		"#.s.......w..",
		"#............",
		"#............",
		"#.....S......",
	],
}
# v0.9: 마고할미 방 (몬스터 없는 좁은 방, m = 마고할미가 서는 자리)
const MAGO_LAYOUT := [   # 가로·세로 칸 수가 같아야 함 (대각선 뒤집기 때문)
	"###G##G#",
	"#.......",
	"#.,,,,..",
	"#.,m,,..",
	"#.,,,,..",
	"#.......",
	"#...S...",
	"#.......",
]
const FIGHT_LAYOUTS := ["plaza", "ell", "lanes", "islands", "totems"]

var main
var grid: Array = []          # grid[y][x] = 글자 하나
var w := 13
var h := 13
var rect := Rect2()
var start_pos := Vector2.ZERO
var gate_cells: Array = []    # 게이트가 생길 칸들
var market_cell := Vector2i(-1, -1)
var gates_open := false
var gate_blocks: Array = []   # 게이트 자리를 막고 있던 돌담 (문이 열리면 치움)
var hazard_t := 0.0
var floor_pick := {}          # 칸 -> 바닥 그림 번호 (방마다 무작위)
static var tex := {}          # 그림 파일 모음 (한 번만 불러옴)


static func load_textures() -> void:
	if not tex.is_empty():
		return
	var base := "res://art/maps/prologue/"
	for i in 16:
		tex["floor%d" % i] = load(base + "floor/%02d.png" % i)          # 새(어두운) 바닥
		tex["floor%d" % (i + 16)] = load(base + "v1/floor/%02d.png" % i) # 처음 올린 바닥 (가끔 섞어 씀)
	for i in 9:
		tex["prop%d" % i] = load(base + "props/%02d.png" % i)
	for i in 6:
		tex["wall%d" % i] = load(base + "walls/%02d.png" % i)
		tex["fire%d" % i] = load(base + "hazard/%02d.png" % i)
	tex["house_calm"] = load("res://art/maps/village/house_calm.png")   # 불 꺼진 초가집 (불타는 집 그림에서 불만 지움)
	tex["gourd_big"] = load("res://art/maps/ch1/props/09.png")
	tex["gourd"] = load("res://art/maps/ch1/props/11.png")
	for i in 5:
		tex["deco%d" % i] = load("res://art/maps/ch1/props/%02d.png" % [6, 7, 8, 13, 12][i])
	tex["old_rubble0"] = load(base + "v1/walls/03.png")
	tex["old_rubble1"] = load(base + "v1/walls/07.png")


func build(_main, layout_name: String, seed_value: int) -> void:
	main = _main
	load_textures()
	var rows: Array = MAGO_LAYOUT if layout_name == "mago" else LAYOUTS[layout_name]
	h = rows.size()
	w = rows[0].length()
	grid.clear()
	gate_cells.clear()
	gate_blocks.clear()
	gates_open = false
	floor_pick.clear()
	var rng := RandomNumberGenerator.new()
	rng.seed = seed_value
	# 가끔 좌우(대각선) 뒤집기 → 같은 배치도 다르게 보임
	var mirror := not layout_name in ["boss", "village"] and rng.randf() < 0.5
	for y in h:
		var row := []
		for x in w:
			var ch: String = rows[x][y] if mirror else rows[y][x]
			row.append(ch)
		grid.append(row)
	rect = Rect2(0, 0, w * CELL, h * CELL)
	for y in h:
		for x in w:
			var ch: String = grid[y][x]
			var center := cell_center(Vector2i(x, y))
			match ch:
				"S":
					start_pos = center
					grid[y][x] = "."
				"G":
					gate_cells.append(Vector2i(x, y))
					var gb := Obstacle.new()     # 문이 열리기 전에는 그냥 돌담
					gb.setup(main, "#", center)
					gb.variant = "pillar"
					main.add_entity(gb)
					gate_blocks.append(gb)
				"m":
					market_cell = Vector2i(x, y)   # 마고할미 자리 (main 이 할머니를 세움)
				"M":
					market_cell = Vector2i(x, y)
					var stall := Obstacle.new()
					stall.setup(main, "M", center)
					main.add_entity(stall)
				"*":
					var deco := Obstacle.new()   # 지나갈 수 있는 풀·꽃 장식
					deco.setup(main, "*", center)
					deco.variant = "deco%d" % rng.randi_range(0, 4)
					main.add_entity(deco)
					grid[y][x] = "."
				"#", "t", "T", "d", "f", "w", "s", "h", "H", "x", "P", "g":
					var o := Obstacle.new()
					o.setup(main, ch, center)
					if ch == "#":
						# 방 테두리 = 높은 돌담 기둥 / 방 안쪽 = 낮은 무너진 담 (엄폐물이 캐릭터를 가리지 않게)
						var edge := x == 0 or y == 0 or x == w - 1 or y == h - 1
						o.variant = "pillar" if edge else ["rubble", "old_rubble0", "old_rubble1"][rng.randi_range(0, 2)]
					main.add_entity(o)
				"1", "2", "3", "4", "5", "6":
					var npc := Npc.new()
					npc.setup(main, ch, center)
					main.add_entity(npc)
				"p", "c":
					var b := Breakable.new()
					b.setup(main, "pot" if ch == "p" else "chest", center)
					main.add_entity(b)
					grid[y][x] = "."
			# 바닥 그림 고르기: 흙 5종 / 돌 4종 / 재·금간 흙 가끔
			var pick: int = [0, 1, 2, 4, 5][rng.randi_range(0, 4)]
			if grid[y][x] == ",":
				pick = 6 + rng.randi_range(0, 3)
			elif grid[y][x] == "~":
				pick = 10 + rng.randi_range(0, 1)
			elif rng.randf() < 0.12:
				pick = [3, 12, 13][rng.randi_range(0, 2)]
			# 처음 올린 바닥 그림도 가끔 섞기 (같은 번호 = 같은 종류라 자연스럽게 섞임)
			if grid[y][x] != "~" and rng.randf() < 0.15:
				pick += 16
			floor_pick[Vector2i(x, y)] = pick
	queue_redraw()


func cell_center(c: Vector2i) -> Vector2:
	return Vector2((c.x + 0.5) * CELL, (c.y + 0.5) * CELL)


func cell_of(p: Vector2) -> Vector2i:
	return Vector2i(int(floor(p.x / CELL)), int(floor(p.y / CELL)))


func char_at(c: Vector2i) -> String:
	if c.x < 0 or c.y < 0 or c.x >= w or c.y >= h:
		return " "
	return grid[c.y][c.x]


# 이 칸을 지나갈 수 없나? (벽, 소품, 낭떠러지, 게이트 자리)
# fly = true 이면 낭떠러지(빈칸)는 지나갈 수 있음 (대시로 건너뛰기). 벽·소품은 그래도 막힘
func blocked_cell(c: Vector2i, fly := false) -> bool:
	var ch := char_at(c)
	if fly and ch == " " and c.x >= 0 and c.y >= 0 and c.x < w and c.y < h:
		return false
	if ch == "G":
		return not gates_open   # 문이 열리면 지나갈 수 있음
	return ch in ["#", " ", "t", "T", "d", "f", "w", "s", "h", "H", "x", "P", "g", "M", "m", "1", "2", "3", "4", "5", "6"]


# 원(위치 + 반지름)이 막힌 칸에 걸리나?
func blocked(p: Vector2, r: float, fly := false) -> bool:
	for off in [Vector2(r, 0), Vector2(-r, 0), Vector2(0, r), Vector2(0, -r), Vector2.ZERO]:
		if blocked_cell(cell_of(p + off), fly):
			return true
	return false


# 발밑이 낭떠러지인가? (방 안의 빈칸)
func is_gap(p: Vector2) -> bool:
	var c := cell_of(p)
	return c.x >= 0 and c.y >= 0 and c.x < w and c.y < h and grid[c.y][c.x] == " "


# 빠르게 멀리 움직일 때: 4픽셀씩 나눠서 움직여 벽을 뚫고 지나가지 않게 함
func sweep(old: Vector2, new: Vector2, r: float, fly := false) -> Vector2:
	var dist := old.distance_to(new)
	var steps := maxi(1, int(ceil(dist / 4.0)))
	var pos := old
	for i in steps:
		var nxt := old.lerp(new, float(i + 1) / steps)
		var got := resolve(pos, nxt, r, fly)
		if got.distance_to(nxt) > 0.5:
			return got   # 벽에 막힘 → 거기서 멈춤
		pos = got
	return pos


# 불씨 바닥은 3.5초마다 한 번씩 불길이 치솟아요. 불길이 높을 때(3, 4번 그림)만 피해를 줍니다.
const FIRE_FRAMES := [[0, 0.7], [1, 0.5], [2, 0.5], [3, 0.3], [4, 0.8], [3, 0.3], [5, 0.4]]   # [그림 번호, 보여줄 시간]


func fire_frame() -> int:
	var total := 0.0
	for f in FIRE_FRAMES:
		total += f[1]
	var tt := fmod(hazard_t, total)
	for f in FIRE_FRAMES:
		if tt < f[1]:
			return f[0]
		tt -= f[1]
	return 0


func fire_on() -> bool:
	var f := fire_frame()
	return f == 3 or f == 4


func is_hazard(p: Vector2) -> bool:
	return char_at(cell_of(p)) == "~" and fire_on()


# 움직이려는 곳이 막혔으면 벽을 따라 미끄러지게 (x만, y만 따로 시도)
func resolve(old: Vector2, new: Vector2, r: float, fly := false) -> Vector2:
	if not blocked(new, r, fly):
		return new
	var try_x := Vector2(new.x, old.y)
	if not blocked(try_x, r, fly):
		return try_x
	var try_y := Vector2(old.x, new.y)
	if not blocked(try_y, r, fly):
		return try_y
	if blocked(old, r, fly):
		return _nearest_free(old, r)
	return old


func _nearest_free(p: Vector2, r: float) -> Vector2:
	for dist in range(4, 80, 4):
		for i in 8:
			var q := p + Vector2.RIGHT.rotated(TAU * i / 8.0) * dist
			if not blocked(q, r):
				return q
	return start_pos


# 적이 나타날 수 있는 빈 칸 하나 (주인공과 적당히 떨어진 곳)
func random_free_spot(away_from: Vector2, min_d: float, max_d: float) -> Vector2:
	var best := start_pos
	for tries in 60:
		var c := Vector2i(randi_range(1, w - 1), randi_range(1, h - 1))
		if blocked_cell(c) or char_at(c) == "~":
			continue
		var p := cell_center(c)
		var d := p.distance_to(away_from)
		best = p
		if d >= min_d and d <= max_d:
			return p
	return best


func _process(delta: float) -> void:
	hazard_t += delta
	queue_redraw()   # 불씨 바닥이 일렁이도록


func _draw() -> void:
	# 바닥 타일을 화면 좌표로 그림 (counter 로 아이소메트릭 비틀림을 되돌림)
	draw_set_transform_matrix(main.counter)
	var ff := fire_frame()
	for y in h:
		for x in w:
			var ch: String = grid[y][x]
			if ch == " ":
				continue
			var top: Vector2 = main.to_screen(Vector2(x * CELL, y * CELL))   # 마름모 맨 위 꼭짓점
			if ch == "~":
				# 불씨 바닥: 불길 애니메이션 (그림 아래쪽을 칸 아래 꼭짓점에 맞춤)
				var fire: Texture2D = tex["fire%d" % ff]
				draw_texture(fire, top + Vector2(-24, 24 - fire.get_height()))
				continue
			var t: Texture2D = tex["floor%d" % floor_pick.get(Vector2i(x, y), 0)]
			draw_texture(t, top + Vector2(-24, 0))
			# v0.10: 돌길(,)은 살짝 밝게 덧칠 → 길이 한눈에 보이게
			if ch == ",":
				draw_colored_polygon(PackedVector2Array([top, top + Vector2(24, 12), top + Vector2(0, 24), top + Vector2(-24, 12)]), Color(0.86, 0.76, 0.6, 0.13))
	# 낭떠러지 쪽 앞 가장자리에 어두운 턱 (바닥이 떠 있는 느낌)
	for y in h:
		for x in w:
			if grid[y][x] == " ":
				continue
			var top: Vector2 = main.to_screen(Vector2(x * CELL, y * CELL))
			if char_at(Vector2i(x, y + 1)) == " " or y == h - 1:
				draw_colored_polygon(PackedVector2Array([top + Vector2(-24, 12), top + Vector2(0, 24), top + Vector2(0, 30), top + Vector2(-24, 18)]), Color("120c10"))
			if char_at(Vector2i(x + 1, y)) == " " or x == w - 1:
				draw_colored_polygon(PackedVector2Array([top + Vector2(0, 24), top + Vector2(24, 12), top + Vector2(24, 18), top + Vector2(0, 30)]), Color("1c1418"))
