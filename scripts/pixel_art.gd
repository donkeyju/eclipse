# pixel_art.gd
# ---------------------------------------------------------------
# 그림 파일 없이 "글자 지도"로 픽셀 캐릭터를 그리는 도우미입니다.
# 각 줄의 글자 하나 = 픽셀 한 칸, "." = 빈칸.
# 글자마다 어떤 색을 칠할지는 palette(팔레트)에 적습니다.
# 나중에 진짜 도트 그림(.png)으로 바꾸고 싶으면 이 부분만 교체하면 됩니다.
# ---------------------------------------------------------------
class_name PixelArt
extends RefCounted

# 주인공 (12 x 13)
const HERO := [
	"....hhhh....",
	"...hhhhhh...",
	"...hsssss...",
	"...ssesse...",
	"....ssss....",
	"..ccaaaacc..",
	".ccaaaaaacc.",
	".csaaaaaasc.",
	"..caabbaac..",
	"...aaaaaa...",
	"...aa..aa...",
	"...aa..aa...",
	"...dd..dd...",
]
const HERO_PAL := {
	"h": Color("e8e0c8"), "s": Color("f2c79b"), "e": Color("20141c"),
	"c": Color("8c2f39"), "a": Color("5b6e8c"), "b": Color("c9a24a"), "d": Color("3a2a22"),
}

# 슬라임 (10 x 8)
const SLIME := [
	"...gggg...",
	"..gggggg..",
	".gglggggg.",
	".ggeggegg.",
	"gggggggggg",
	"gggggggggg",
	"gddggggddg",
	".dddddddd.",
]
const SLIME_PAL := {"g": Color("6ccf5a"), "l": Color("c8ffb0"), "e": Color("102010"), "d": Color("3b8a3a")}

# 해골 궁수 (10 x 12)
const ARCHER := [
	"...pppp...",
	"..pppppp..",
	"..pwwwwp..",
	"..wkwwkw..",
	"...wwww...",
	"..pppppp.b",
	".pppppppb.",
	".wpppppbw.",
	"..pppppb..",
	"..pp..pp..",
	"..ww..ww..",
	"..ww..ww..",
]
const ARCHER_PAL := {"p": Color("6a3d8f"), "w": Color("e6e2d3"), "k": Color("ff4060"), "b": Color("a0703a")}

# 덩치 (14 x 14)
const BRUTE := [
	".....rrrr.....",
	"....rrrrrr....",
	"...rrkrrkrr...",
	"...rrrrrrrr...",
	"....rttttr....",
	"..mmmmmmmmmm..",
	".mmmmmmmmmmmm.",
	"mmmmmmmmmmmmmm",
	"mm.mmmmmmmm.mm",
	"rr.mmmmmmmm.rr",
	"...mmmmmmmm...",
	"...mmm..mmm...",
	"...mmm..mmm...",
	"...ddd..ddd...",
]
const BRUTE_PAL := {"r": Color("b5523b"), "k": Color("ffe066"), "t": Color("f0f0f0"), "m": Color("7a3b2e"), "d": Color("2a1a14")}

# 보스는 덩치 그림을 2배로 키우고 색만 바꿔서 씁니다.
const BOSS_PAL := {"r": Color("4b2a6b"), "k": Color("ff3355"), "t": Color("f0f0f0"), "m": Color("2a1b3d"), "d": Color("120a18")}


# canvas: 그림을 그릴 노드(보통 self)
# center: 그림의 가운데 위치 (노드 기준 좌표)
# px: 픽셀 한 칸 크기 (1이면 원래 크기, 2면 두 배)
# flip: 좌우 반전 (왼쪽을 볼 때)
# flash: 0보다 크면 하얗게 번쩍 (맞았을 때)
static func draw_sprite(canvas: CanvasItem, pattern: Array, palette: Dictionary,
		center: Vector2, px: float = 1.0, flip: bool = false, flash: float = 0.0,
		tint: Color = Color(1, 1, 1, 1)) -> void:
	var h := pattern.size()
	var w: int = pattern[0].length()
	var top_left := center - Vector2(w, h) * px * 0.5
	for y in h:
		var row: String = pattern[y]
		for x in w:
			var ch := row[x]
			if ch == "." or not palette.has(ch):
				continue
			var col: Color = palette[ch] * tint
			if flash > 0.0:
				col = col.lerp(Color.WHITE, clamp(flash, 0.0, 1.0))
			var draw_x := (w - 1 - x) if flip else x
			canvas.draw_rect(Rect2(top_left + Vector2(draw_x, y) * px, Vector2(px, px)), col)
