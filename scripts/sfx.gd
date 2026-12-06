# sfx.gd  (오토로드 이름: Sfx)
# ---------------------------------------------------------------
# 효과음을 "코드로 합성"해서 냅니다. 소리 파일이 없어도 됩니다.
# 소리 = 1초에 22050번 찍은 숫자(-1 ~ 1) 목록입니다.
#   - 노이즈(무작위 숫자) → "치익" 소리 (베기, 폭발)
#   - 사인파(부드러운 물결) → "삐-" 소리 (번개, 마법)
# 나중에 진짜 효과음(.wav/.ogg)을 구하면 play() 안에서 그 파일을 틀면 됩니다.
#
# 쓰는 법: 아무 스크립트에서  Sfx.play("hit")
# ---------------------------------------------------------------
extends Node

const RATE := 22050
var sounds := {}            # 이름 -> AudioStreamWAV
var players: Array = []     # 동시에 여러 소리를 내기 위한 재생기 8개
var next_player := 0
var volume_db := -6.0


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	for i in 8:
		var p := AudioStreamPlayer.new()
		add_child(p)
		players.append(p)
	# 소리 만들기: _make(길이초, 시작음높이, 끝음높이, 노이즈비율, 음량)
	sounds["swing"] = _make(0.08, 900, 300, 0.9, 0.35)
	sounds["hit"] = _make(0.09, 220, 80, 0.6, 0.8)
	sounds["heavy"] = _make(0.16, 160, 40, 0.7, 1.0)
	sounds["dash"] = _make(0.12, 400, 1200, 1.0, 0.25)
	sounds["fire"] = _make(0.18, 300, 120, 0.8, 0.5)
	sounds["zap"] = _make(0.15, 1400, 600, 0.3, 0.45)
	sounds["water"] = _make(0.22, 500, 200, 0.5, 0.45)
	sounds["boom"] = _make(0.35, 120, 30, 0.85, 1.0)
	sounds["hurt"] = _make(0.2, 300, 90, 0.3, 0.7)
	sounds["shoot"] = _make(0.07, 700, 500, 0.1, 0.25)
	sounds["kill"] = _make(0.14, 600, 1200, 0.2, 0.4)
	sounds["pick"] = _make(0.25, 500, 1000, 0.0, 0.4)
	# v0.14 원소별 타격 소리 (불 = 화륵, 번개 = 찌직, 물 = 철썩, 바람 = 휙, 얼음 = 쨍, 어둠 = 웅, 땅 = 쿵, 꽃 = 사락)
	sounds["hit_fire"] = _make(0.14, 260, 110, 0.85, 0.6)
	sounds["hit_lightning"] = _make(0.08, 1800, 900, 0.5, 0.55)
	sounds["hit_water"] = _make(0.16, 600, 180, 0.55, 0.55)
	sounds["hit_wind"] = _make(0.1, 600, 1500, 1.0, 0.35)
	sounds["hit_ice"] = _make(0.1, 2200, 1700, 0.2, 0.4)
	sounds["hit_dark"] = _make(0.22, 110, 60, 0.4, 0.7)
	sounds["hit_earth"] = _make(0.2, 140, 35, 0.75, 0.95)
	sounds["hit_flower"] = _make(0.12, 900, 1300, 0.9, 0.25)


func _make(length: float, f_start: float, f_end: float, noise: float, vol: float) -> AudioStreamWAV:
	var n := int(RATE * length)
	var data := PackedByteArray()
	data.resize(n * 2)            # 16비트 = 숫자 하나에 2바이트
	var phase := 0.0
	var last_noise := 0.0
	for i in n:
		var t := float(i) / n                       # 0 → 1 진행도
		var freq: float = lerp(f_start, f_end, t)  # 음높이가 점점 바뀜
		phase += freq / RATE
		var tone := 1.0 if fmod(phase, 1.0) < 0.5 else -1.0   # 네모파 (8비트 게임 느낌)
		last_noise = lerp(last_noise, randf_range(-1.0, 1.0), 0.5)
		var s: float = lerp(tone, last_noise, noise)
		var env := pow(1.0 - t, 2.0)                 # 점점 작아짐
		var v := int(clamp(s * env * vol, -1.0, 1.0) * 30000)
		data.encode_s16(i * 2, v)
	var wav := AudioStreamWAV.new()
	wav.format = AudioStreamWAV.FORMAT_16_BITS
	wav.mix_rate = RATE
	wav.stereo = false
	wav.data = data
	return wav


func play(name: String, pitch_random: float = 0.1) -> void:
	if not sounds.has(name):
		return
	var p: AudioStreamPlayer = players[next_player]
	next_player = (next_player + 1) % players.size()
	p.stream = sounds[name]
	p.pitch_scale = 1.0 + randf_range(-pitch_random, pitch_random)   # 같은 소리도 조금씩 다르게
	p.volume_db = volume_db
	p.play()
