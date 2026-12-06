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
# v0.12 2장 천지왕의 궁전
var theme := "s1"             # "s1" = 1장(박 넝쿨 길) / "s2" = 2장(궁전) / "s3" = 3장(해 사냥)
var bolt_phase := {}          # 번개 칸 -> 칸마다 다른 시작 시각 (한꺼번에 안 떨어지게)
var wall_pieces: Array = []   # 2장 뒤쪽 벽 조각들 (뒤에서 앞 순서로 그림)
var open_cells: Array = []    # 열린 문 칸 (2장 문루 그림을 열린 문으로 바꿈)
const S2_PROPS := ["banner", "bell", "drum", "gate_closed", "gate_open", "haetae", "hanging_lantern", "incense",
	"railing_long", "railing_post", "railing_short", "steps2", "stone_lantern", "sun_moon_medallion", "tile_pile"]
const S3_PROPS := ["arrow_stand", "banner", "bones", "boulder", "brazier", "gate_closed", "gate_open", "jars", "obelisk",
	"rope_posts", "skull", "standing_stone", "steps2", "stump", "sun_boss_emblem", "sun_slab"]
# v0.15 4장 달 사냥 (얼어붙은 호수) 소품
const S4_PROPS := ["boat", "boat_frozen", "boat_sunk", "broken_posts", "dock_broken", "fence_piece", "frame_gate", "gate_closed", "gate_open",
	"ice_block_a", "ice_block_b", "ice_shards_big", "ice_slab", "jangseung_a", "jangseung_b", "jangseung_c", "jangseung_d", "moon_altar",
	"moon_boss_emblem", "reeds_l", "reeds_m", "reeds_xl", "rock", "snow_mound_a", "snow_mound_b", "stone_lantern", "well", "oar"]
# 장마다 다른 "얇은 벽 판" 그림의 기준점 (그림 속 픽셀 좌표 = 바닥 경계선에 닿는 점)
#   col = "/" 벽 판의 왼쪽 아래 끝, row = "\" 벽 판의 오른쪽 아래 끝, apex = 안쪽 모서리 꼭짓점, pillar = 기둥 발
#   gate = 문(닫힘/열림) 그림의 왼쪽 아래 끝, gate_cells = 문 그림이 차지하는 칸 수, gate_at = 문 칸 g 에서 그 끝까지 (칸)
const THEME_ART := {
	"s2": {"col": Vector2(6, 84), "row": Vector2(51, 84), "corners": [10, 11], "apex": Vector2(30, 62), "pillar": 12,
		"pillar_base": Vector2(19, 81), "gate": Vector2(43, 83), "gate_before": 1, "gate_after": 1, "gate_at": 1.7, "medallion": "sun_moon_medallion",
		"door": Color("5a1a1a"), "door_h": 40.0},
	"s3": {"col": Vector2(3, 49), "row": Vector2(50, 48), "corners": [11, 12], "apex": Vector2(20, 31), "pillar": 8,
		"pillar_base": Vector2(17, 46), "gate": Vector2(4, 68), "gate_before": 1, "gate_after": 2, "gate_at": 3.0, "medallion": "sun_boss_emblem",
		"door": Color("3a2a26"), "door_h": 26.0},
	# 4장: 벽 판 한 장이 3칸 (run 3). 그림마다 크기가 달라서 기준점을 판마다 따로 적음 (col_v / row_v)
	"s4": {"run": 3, "col_v": [Vector2(8, 62), Vector2(4, 66), Vector2(6, 70), Vector2(10, 63)],
		"row_v": [Vector2(75, 58), Vector2(72, 63), Vector2(74, 60), Vector2(75, 60)],
		"col": Vector2(8, 62), "row": Vector2(75, 58), "corners": [10, 11], "apex": Vector2(24, 32), "pillar": 12,
		"pillar_base": Vector2(14, 62), "gate": Vector2(12, 75), "gate_before": 0, "gate_after": 1, "gate_at": 2.0, "medallion": "moon_boss_emblem",
		"door": Color("1a2230"), "door_h": 30.0},
}
var moon_spots: Array = []    # 4장 달빛 원 [위치, 반지름] (바닥 좌표). 이 밖은 어두움
var dark_layer: Node2D = null
var clouds: Array = []        # 3장 구름 그늘 [위치, 속도, 반지름] (바닥 좌표)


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
	# v0.12 2장 궁전 그림
	var b2 := "res://art/maps/ch2/"
	for i in 16:
		tex["s2floor%d" % i] = load(b2 + "floor/%02d.png" % i)
	for i in 14:
		tex["s2wall%d" % i] = load(b2 + "walls/%02d.png" % i)
	for i in 6:
		tex["s2haz%d" % i] = load(b2 + "hazard/%02d.png" % i)
	for n in S2_PROPS:
		tex["s2_" + n] = load(b2 + "props/%s.png" % n)
	# v0.13 3장 해 사냥 그림
	var b3 := "res://art/maps/ch3/"
	for i in 16:
		tex["s3floor%d" % i] = load(b3 + "floor/%02d.png" % i)
	for i in 14:
		tex["s3wall%d" % i] = load(b3 + "walls/%02d.png" % i)
	for i in 6:
		tex["s3haz%d" % i] = load(b3 + "hazard/%02d.png" % i)
	for n in S3_PROPS:
		tex["s3_" + n] = load(b3 + "props/%s.png" % n)
	# v0.15 4장 달 사냥 그림
	var b4 := "res://art/maps/ch4/"
	for i in 16:
		tex["s4floor%d" % i] = load(b4 + "floor/%02d.png" % i)
	for i in 14:
		tex["s4wall%d" % i] = load(b4 + "walls/%02d.png" % i)
	for i in 6:
		tex["s4haz%d" % i] = load(b4 + "hazard/%02d.png" % i)
	for n in S4_PROPS:
		tex["s4_" + n] = load(b4 + "props/%s.png" % n)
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
	bolt_phase.clear()
	open_cells.clear()
	theme = "s1"
	if layout_name != "village" and main.stage >= 2:
		theme = "s4" if main.stage >= 4 else ("s3" if main.stage >= 3 else "s2")
	clouds.clear()
	moon_spots.clear()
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
					gb.variant = "none" if theme != "s1" else "pillar"   # 2장은 벽 그림에 닫힌 문루가 그려져 있음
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
					if theme != "s1" and ch == "#" and (x == 0 or y == 0):
						floor_pick[Vector2i(x, y)] = 0
						continue   # 2장: 뒤쪽 벽은 칸 덩어리가 아니라 얇은 벽 판으로 따로 그림 (_build_s2_walls)
					var o := Obstacle.new()
					o.setup(main, ch, center)
					if theme != "s1":
						o.variant = _s2_prop(ch, rng) if theme == "s2" else (_s3_prop(ch, rng) if theme == "s3" else _s4_prop(ch, rng))
					elif ch == "#":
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
			if theme == "s4":
				# 4장 바닥: 먹색 얼음(0~5)이 대부분, 눈(8~11) 가끔, 얼음 금·물결 고리(6·7) 드물게
				var p4: int = rng.randi_range(0, 5)
				var r4 := rng.randf()
				if r4 < 0.14:
					p4 = rng.randi_range(8, 11)
				elif r4 < 0.24:
					p4 = rng.randi_range(6, 7)
				floor_pick[Vector2i(x, y)] = p4
				if grid[y][x] == "~":
					bolt_phase[Vector2i(x, y)] = rng.randf() * BOLT_CYCLE
				continue
			if theme == "s3":
				# 3장 바닥: 붉은 돌판(0~5)이 대부분, 재 더미(8~11) 가끔, 용암 금·해 무늬(6·7) 드물게
				var p3: int = rng.randi_range(0, 5)
				var r3 := rng.randf()
				if r3 < 0.03:
					p3 = rng.randi_range(10, 11)
				elif r3 < 0.17:
					p3 = rng.randi_range(6, 7)
				floor_pick[Vector2i(x, y)] = p3
				if grid[y][x] == "~":
					bolt_phase[Vector2i(x, y)] = rng.randf() * BOLT_CYCLE
				continue
			if theme == "s2":
				# 2장 바닥: 거의 민무늬 돌판(0·2·5)이 대부분, 물웅덩이·구름 무늬·금간 돌은 가끔
				var pool := [0, 0, 2, 2, 5, 5, 3, 9, 10]
				var p2: int = pool[rng.randi_range(0, pool.size() - 1)]
				if rng.randf() < 0.12:
					p2 = [1, 4, 7, 6, 8, 11][rng.randi_range(0, 5)]
				floor_pick[Vector2i(x, y)] = p2
				if grid[y][x] == "~":
					bolt_phase[Vector2i(x, y)] = rng.randf() * BOLT_CYCLE
				continue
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
	wall_pieces.clear()
	if theme != "s1":
		_build_s2_walls(rng)
		_spawn_bolts()
	if theme == "s3":
		# 구름 그늘 3~4개: 방 위를 천천히 흘러감 (이 안에 있으면 열기가 식음)
		for i in 3 + (1 if layout_name == "boss" else 0):
			clouds.append([Vector2(rng.randf() * rect.size.x, rng.randf() * rect.size.y),
				Vector2.RIGHT.rotated(rng.randf() * TAU) * rng.randf_range(7.0, 12.0), rng.randf_range(30.0, 40.0)])
	if theme == "s4":
		# 달빛 원 3~4개 (보스 방은 가운데에 큰 원 하나 더). 원 밖은 어두움
		for i in 3 + rng.randi_range(0, 1):
			moon_spots.append([Vector2(rng.randf_range(0.2, 0.8) * w * CELL, rng.randf_range(0.2, 0.8) * h * CELL), rng.randf_range(38.0, 52.0)])
		moon_spots.append([start_pos, 40.0])   # 들어온 자리는 밝게
		if layout_name == "boss":
			moon_spots.append([Vector2(w, h) * CELL * 0.5, 70.0])
	_update_dark_layer()
	queue_redraw()


# 4장 소품: 얼어붙은 호숫가 (배·장승·갈대·얼음 덩어리 …)
func _s4_prop(ch: String, rng: RandomNumberGenerator) -> String:
	var opts: Array = {"#": ["ice_block_a", "ice_block_b", "rock", "snow_mound_a", "jangseung_b", "reeds_l", "ice_shards_big"],
		"t": ["jangseung_a", "jangseung_c", "jangseung_d", "stone_lantern"], "T": ["reeds_xl", "frame_gate", "stone_lantern"],
		"d": ["boat_sunk", "dock_broken"], "f": ["fence_piece", "broken_posts"], "w": ["well"], "s": ["snow_mound_b", "ice_slab"],
		"h": ["ice_block_a", "rock"]}.get(ch, ["ice_block_a"])
	return "s4_" + opts[rng.randi_range(0, opts.size() - 1)]


# 4장: 이 바닥 위치가 미끄러운 얼음인가? (눈 칸 8~11은 안 미끄러움)
func is_ice(p: Vector2) -> bool:
	if theme != "s4":
		return false
	var pk: int = floor_pick.get(cell_of(p), 0)
	return pk < 8 or pk > 11


# 4장 어둠: 달빛 원 밖을 어둡게 덮는 층 (캐릭터 위에 그려야 해서 따로 노드)
func _update_dark_layer() -> void:
	if dark_layer == null:
		dark_layer = DarkLayer.new()
		dark_layer.map = self
		add_child(dark_layer)
	dark_layer.visible = theme == "s4"
	dark_layer.queue_redraw()


# 2장 소품: 배치표 글자마다 어울리는 궁전 소품 (모두 지나갈 수 없음)
func _s2_prop(ch: String, rng: RandomNumberGenerator) -> String:
	var opts: Array = {"#": ["stone_lantern", "tile_pile", "railing_post", "stone_lantern"], "t": ["stone_lantern", "stone_lantern", "haetae"],
		"T": ["bell", "banner"], "d": ["haetae"], "f": ["railing_short"], "w": ["drum"], "s": ["incense"], "h": ["drum"]}.get(ch, ["stone_lantern"])
	return "s2_" + opts[rng.randi_range(0, opts.size() - 1)]


func _s3_prop(ch: String, rng: RandomNumberGenerator) -> String:
	var opts: Array = {"#": ["standing_stone", "jars", "stump", "standing_stone", "sun_slab"], "t": ["obelisk", "standing_stone"],
		"T": ["banner", "rope_posts"], "d": ["sun_slab"], "f": ["rope_posts"], "w": ["brazier"], "s": ["bones", "skull"], "h": ["stump"]}.get(ch, ["standing_stone"])
	return "s3_" + opts[rng.randi_range(0, opts.size() - 1)]


# 이 바닥 위치가 구름 그늘 안인지 (3장)
func in_shade(p: Vector2) -> bool:
	for c in clouds:
		if p.distance_to(c[0]) < c[2]:
			return true
	return false


func _scr(fx: float, fy: float) -> Vector2:
	return Vector2(fx - fy, (fx + fy) * 0.5)   # 바닥 좌표 → 화면 좌표 (main.to_screen 과 같음)


# ===== 2장 뒤쪽 벽 =====
# 궁전 벽 그림은 칸을 꽉 채우는 덩어리가 아니라 칸 경계선을 따라 서는 "얇은 벽 판"이에요.
# 그래서 벽 칸(x=0 줄, y=0 줄)과 바닥 칸 사이 경계선에 판을 2칸씩 이어 붙입니다.
#   왼쪽 위 벽 (x=0 줄)  = 화면에서 "/" 모양 → 벽 그림 0~3
#   오른쪽 위 벽 (y=0 줄) = 화면에서 "\" 모양 → 벽 그림 4~7
#   두 벽이 만나는 안쪽 모서리 = 10~11, 판이 끊기는 곳 = 붉은 기둥 12
# 문(G) 자리: 주변에 여유가 있으면 문루(지붕 달린 문) 그림, 문끼리 붙어 있으면 기둥 두 개 + 문짝
func _build_s2_walls(rng: RandomNumberGenerator) -> void:
	var A: Dictionary = THEME_ART[theme]
	var wk := theme + "wall%d"
	var col_a: Vector2 = A["col"]
	var row_a: Vector2 = A["row"]
	var corners: Array = A["corners"]
	_add_piece(wk % corners[rng.randi_range(0, 1)], _scr(CELL, CELL) - A["apex"], _scr(CELL, CELL).y - 1.0)
	var gw: float = tex[theme + "_gate_closed"].get_width()
	var run: int = A.get("run", 2)   # 벽 판 한 장이 몇 칸인지 (2·3장 = 2, 4장 = 3)
	var gb: int = A["gate_before"]
	var ga: int = A["gate_after"]
	for side in ["col", "row"]:
		var n := h if side == "col" else w
		var cell_at := func(i: int) -> Vector2i: return Vector2i(0, i) if side == "col" else Vector2i(i, 0)
		var line := func(i: float) -> Vector2: return _scr(CELL, i * CELL) if side == "col" else _scr(i * CELL, CELL)
		var gates := []
		for i in n:
			if char_at(cell_at.call(i)) == "G":
				gates.append(i)
		var taken := {}
		for g in gates:
			var crowded: bool = gates.any(func(o): return o != g and absi(o - g) <= gb + ga + 1) or g < 2 + gb or g > n - 1 - ga
			if crowded:
				taken[g] = true
				_add_door(cell_at.call(g), line.call(float(g)), line.call(g + 1.0))
				_add_pillar(line.call(float(g)))
				_add_pillar(line.call(g + 1.0))
			else:
				for k in range(g - gb, g + ga + 1):
					taken[k] = true
				var q: Vector2 = line.call(g + A["gate_at"])
				var ga_px: Vector2 = A["gate"]
				var anchor := ga_px if side == "col" else Vector2(gw - 1.0 - ga_px.x, ga_px.y)
				var key := "house:%d:%d" % [cell_at.call(g).x, cell_at.call(g).y]
				wall_pieces.append({"key": key, "pos": q - anchor, "flip": side == "row", "sort": q.y + 26.0, "cell": cell_at.call(g)})
				_add_pillar(line.call(float(g - gb)))
				_add_pillar(line.call(float(g + ga + 1)))
		var i := 2
		while i < n:
			if taken.has(i) or char_at(cell_at.call(i)) != "#":
				i += 1
				continue
			# 이어서 비어 있는 벽 칸 수 (최대 run 칸)
			var free := 1
			while free < run and i + free < n and not taken.has(i + free) and char_at(cell_at.call(i + free)) == "#":
				free += 1
			var r := rng.randf()
			var v := 0 if r < 0.45 else (1 if r < 0.65 else (2 if r < 0.85 else 3))
			var ca: Vector2 = A["col_v"][v] if A.has("col_v") else col_a
			var ra: Vector2 = A["row_v"][v] if A.has("row_v") else row_a
			if side == "row":
				v += 4
			if free == run:
				var p: Vector2 = line.call(float(i + run))
				_add_piece(wk % v, p - (ca if side == "col" else ra), p.y)
				i += run
			else:
				# 칸이 모자라면 판의 일부만 그리고, 잘린 곳은 기둥으로 가림
				var p1: Vector2 = line.call(float(i + free))
				var t: Texture2D = tex[wk % v]
				var cut := 24.0 * free + 1.0
				if side == "col":
					wall_pieces.append({"key": wk % v, "pos": p1 - ca, "region": Rect2(0, 0, ca.x + cut, t.get_height()), "sort": p1.y})
				else:
					var x0 := maxf(ra.x - cut, 0.0)
					wall_pieces.append({"key": wk % v, "pos": p1 - ra + Vector2(x0, 0), "region": Rect2(x0, 0, t.get_width() - x0, t.get_height()), "sort": p1.y})
				_add_pillar(line.call(float(i)))
				i += free
	wall_pieces.sort_custom(func(a, b): return a["sort"] < b["sort"])


func _add_piece(key: String, pos: Vector2, sort: float) -> void:
	wall_pieces.append({"key": key, "pos": pos, "sort": sort})


func _add_pillar(q: Vector2) -> void:
	var A: Dictionary = THEME_ART[theme]
	wall_pieces.append({"key": theme + "wall%d" % A["pillar"], "pos": q - A["pillar_base"], "sort": q.y + 0.5})


func _add_door(c: Vector2i, a: Vector2, b: Vector2) -> void:
	wall_pieces.append({"key": "door", "a": a, "b": b, "sort": maxf(a.y, b.y) - 0.2, "cell": c})


# 번개가 내리꽂히는 순간(3·4번 그림)은 캐릭터와 앞뒤를 맞춰야 해서 칸마다 따로 그리는 노드를 둠
func _spawn_bolts() -> void:
	for c in bolt_phase.keys():
		var b := BoltCell.new()
		b.setup(main, self, c)
		main.add_entity(b)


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
	if theme != "s1":
		return char_at(cell_of(p)) == "~" and bolt_frame(cell_of(p)) == 3
	return char_at(cell_of(p)) == "~" and fire_on()


# v0.12 2장 번개 칸: 조용함 → 바닥 무늬가 빛남(예고 2단계) → 낙뢰(3번, 이때만 아픔) → 불꽃 → 그을음
const BOLT_FRAMES := [[0, 1.9], [1, 0.6], [2, 0.5], [3, 0.25], [4, 0.3], [5, 0.65]]
const BOLT_CYCLE := 4.2


func bolt_frame(c: Vector2i) -> int:
	var tt := fmod(hazard_t + bolt_phase.get(c, 0.0), BOLT_CYCLE)
	for f in BOLT_FRAMES:
		if tt < f[1]:
			return f[0]
		tt -= f[1]
	return 0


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
	for cl in clouds:   # 구름 그늘이 흘러가다 방 끝에서 튕겨 돌아옴
		cl[0] += cl[1] * delta
		if cl[0].x < 0.0 or cl[0].x > rect.size.x:
			cl[1].x = -cl[1].x
		if cl[0].y < 0.0 or cl[0].y > rect.size.y:
			cl[1].y = -cl[1].y
	queue_redraw()   # 불씨 바닥이 일렁이도록


func _draw() -> void:
	# 바닥 타일을 화면 좌표로 그림 (counter 로 아이소메트릭 비틀림을 되돌림)
	draw_set_transform_matrix(main.counter)
	if theme != "s1":
		_draw_s2()
		return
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


# ===== 2장 궁전 그리기 =====
func _draw_s2() -> void:
	for y in h:
		for x in w:
			var c := Vector2i(x, y)
			var ch: String = grid[y][x]
			if ch == " ":
				continue
			if ch == "#" and (x == 0 or y == 0):
				continue   # 벽 칸 바닥은 벽 판 뒤라 안 그림
			var top := _scr(x * CELL, y * CELL)
			if ch == "~":
				var bf := bolt_frame(c)
				var ht: Texture2D = tex[theme + "haz%d" % (0 if bf == 3 or bf == 4 else bf)]
				draw_texture(ht, top + Vector2(-24, 24 - ht.get_height()))
				continue
			# 앞쪽 가장자리(낭떠러지 쪽)는 돌 턱이 있는 가장자리 타일
			var se := x == w - 1 or char_at(Vector2i(x + 1, y)) == " "
			var sw := y == h - 1 or char_at(Vector2i(x, y + 1)) == " "
			if se and sw:
				draw_texture(tex[theme + "floor14"], top + Vector2(-24, 0))
			elif se or sw:
				var et: Texture2D = tex[theme + "floor%d" % (12 + (x + y) % 2)]
				if sw:
					# 반대쪽 가장자리는 좌우로 뒤집어 씀
					draw_set_transform_matrix(main.counter * Transform2D(Vector2(-1, 0), Vector2(0, 1), Vector2(2.0 * top.x, 0)))
					draw_texture(et, top + Vector2(-24, 0))
					draw_set_transform_matrix(main.counter)
				else:
					draw_texture(et, top + Vector2(-24, 0))
			else:
				draw_texture(tex[theme + "floor%d" % floor_pick.get(c, 0)], top + Vector2(-24, 0))
	# 보스 방 가운데 해·달 문양 (바닥에 새김)
	if main.room >= main.MAX_ROOMS:
		var md: Texture2D = tex[theme + "_" + THEME_ART[theme]["medallion"]]
		var cpos := _scr(w * CELL * 0.5, h * CELL * 0.5)
		draw_texture(md, cpos - md.get_size() * 0.5)
	# 3장 구름 그늘 (바닥 좌표로 그려서 자동으로 납작한 타원이 됨)
	if theme == "s3":
		draw_set_transform_matrix(Transform2D.IDENTITY)
		for cl in clouds:
			draw_circle(cl[0], cl[2], Color(0.05, 0.03, 0.06, 0.38))
			draw_circle(cl[0], cl[2] * 0.75, Color(0.05, 0.03, 0.06, 0.15))
		draw_set_transform_matrix(main.counter)
	# 뒤쪽 벽 (뒤에서 앞 순서)
	for pc in wall_pieces:
		var key: String = pc["key"]
		if key == "door":
			var a: Vector2 = pc["a"]
			var b: Vector2 = pc["b"]
			var opened: bool = pc["cell"] in open_cells
			var face := PackedVector2Array([a, b, b - Vector2(0, 40), a - Vector2(0, 40)])
			var dh: float = THEME_ART[theme]["door_h"]
			face = PackedVector2Array([a, b, b - Vector2(0, dh), a - Vector2(0, dh)])
			draw_colored_polygon(face, Color("1a1420") if opened else THEME_ART[theme]["door"])
			if not opened:
				var mid := (a + b) * 0.5
				draw_line(mid, mid - Vector2(0, dh), Color("2a0e10"), 1.0)
				draw_circle(mid - Vector2(3, 20), 1.0, Color("b0844a"))
				draw_circle(mid - Vector2(-3, 20), 1.0, Color("b0844a"))
			draw_polyline(face + PackedVector2Array([a]), Color("0d0a10"), 1.0)
			continue
		if key.begins_with("house:"):
			var gt: Texture2D = tex[theme + ("_gate_open" if pc["cell"] in open_cells else "_gate_closed")]
			if pc.get("flip", false):
				draw_set_transform_matrix(main.counter * Transform2D(Vector2(-1, 0), Vector2(0, 1), pc["pos"] + Vector2(gt.get_width(), 0)))
				draw_texture(gt, Vector2.ZERO)
				draw_set_transform_matrix(main.counter)
			else:
				draw_texture(gt, pc["pos"])
			continue
		var t: Texture2D = tex[key]
		if pc.has("region"):
			var rg: Rect2 = pc["region"]
			draw_texture_rect_region(t, Rect2(pc["pos"], rg.size), rg)
		else:
			draw_texture(t, pc["pos"])
