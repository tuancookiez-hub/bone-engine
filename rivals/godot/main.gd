# The horde of ../../survivors in Godot with GDScript, rule for rule the same as ../../rival-bevy/src/bin/horde.rs: godot --path . -- FOES STEPS SHEET.png [IMAGE.png]
# Rules on packed arrays, the foes on all cores through the WorkerThreadPool, and one drawing call for each picture in _draw, which is quicker than a node for each.
extends Node2D

const WIDE := 1280.0
const HIGH := 720.0
const REACH := 24.0
const EDGE := 1150.0
const COLS := 100
const MOST_SPARKS := 12000
const MOST_NUMBERS := 400
const MOST_GEMS := 4000
const T := 6.28318
const COLOURS: Array[Color] = [Color(0.45, 0.80, 0.38), Color(0.85, 0.33, 0.36), Color(0.55, 0.42, 0.92), Color(0.96, 0.62, 0.22)]

var wanted := 0
var steps := 0
var image := ""
var sheet: Texture2D
var cells: Array[Rect2] = []
var nf := 0
var fx := PackedFloat32Array()
var fy := PackedFloat32Array()
var life := PackedFloat32Array()
var hurt := PackedFloat32Array()
var speed := PackedFloat32Array()
var kind := PackedInt32Array()
var px := PackedFloat32Array()
var py := PackedFloat32Array()
var items := PackedInt32Array()
var squares := PackedInt32Array()
var starts := PackedInt32Array()
var left := 0.0
var top := 0.0
# Bolts: x, y, dx, dy, life, left. Gems: x, y, worth. Sparks: x, y, dx, dy, life, kind. Numbers: x, y, life, n.
var bolts := PackedFloat32Array()
var gems := PackedFloat32Array()
var sparks := PackedFloat32Array()
var numbers := PackedFloat32Array()
var x := 0.0
var y := 0.0
var time := 0.0
var level := 40
var xp := 0
var kills := 0
var dice := 5
var reload := 0.0
var drawn := 0
var n := 0
var warm := 0
var last := 0
var worst := 0.0
var slow := 0
var rules := 0.0
var over := 0

func roll() -> float:
	dice = (dice * 1664525 + 1013904223) & 0xffffffff
	return (dice >> 8) / 16777216.0
func column(v: float, s: float) -> int:
	return clampi(int((v - s) / REACH), 0, COLS - 1) if v > s else 0
func blades() -> int:
	return mini(1 + level / 2, 14)
func blade(i: int) -> Vector2:
	var ring := 90.0 + (i % 2) * 60.0
	var a := time * 3.2 + i * T / blades()
	return Vector2(x + cos(a) * ring, y + sin(a) * ring)

func _ready() -> void:
	var a := OS.get_cmdline_user_args()
	wanted = int(a[0])
	steps = int(a[1])
	sheet = ImageTexture.create_from_image(Image.load_from_file(a[2]))
	if a.size() > 3: image = a[3]
	for i in 32: cells.append(Rect2((i % 16) * 64, (i / 16) * 64, 64, 64))
	for all in [fx, fy, life, hurt, speed, px, py]: all.resize(wanted + 1)
	for all in [kind, items, squares]: all.resize(wanted + 1)
	starts.resize(COLS * COLS + 1)
	Engine.max_fps = 0

func spawn() -> void:
	while nf < wanted:
		var a := roll() * T
		var far := 760.0 + roll() * (EDGE - 760.0)
		var k := mini(int(roll() * (1.0 + time / 25.0)), 3)
		fx[nf] = x + cos(a) * far
		fy[nf] = y + sin(a) * far
		life[nf] = 8.0 + k * 14.0 + time * 0.25
		hurt[nf] = 0.0
		speed[nf] = 46.0 + roll() * 40.0
		kind[nf] = k
		nf += 1

func build() -> void:
	left = x - COLS * REACH / 2.0
	top = y - COLS * REACH / 2.0
	starts.fill(0)
	px = fx.duplicate()
	py = fy.duplicate()
	for i in nf:
		var s := clampi(int((py[i] - top) / REACH), 0, COLS - 1) * COLS + clampi(int((px[i] - left) / REACH), 0, COLS - 1)
		squares[i] = s
		starts[s] += 1
	var sum := 0
	for s in COLS * COLS + 1:
		sum += starts[s]
		starts[s] = sum
	for i in range(nf - 1, -1, -1):
		var s := squares[i]
		starts[s] -= 1
		items[starts[s]] = i

# Each thread writes into arrays of its own: packed arrays may not be written to from several threads at once.
var parts: Array[Array] = []
var gate := Mutex.new()
func step_part(part: int) -> void:
	var step := 1.0 / 60.0
	var from := part * 512
	var to := mini(from + 512, nf)
	var new_x := PackedFloat32Array()
	var new_y := PackedFloat32Array()
	var new_hurt := PackedFloat32Array()
	new_x.resize(to - from)
	new_y.resize(to - from)
	new_hurt.resize(to - from)
	for i in range(from, to):
		var at_x := fx[i]
		var at_y := fy[i]
		var col := clampi(int((at_x - left) / REACH), 0, COLS - 1)
		var row0 := clampi(int((at_y - top) / REACH), 0, COLS - 1)
		var ax := 0.0
		var ay := 0.0
		var seen := 0
		for line in range(maxi(row0, 1), mini(row0 + 2, COLS) + 1):
			var first := (line - 1) * COLS
			for k in range(starts[first + maxi(col - 1, 0)], starts[first + mini(col + 2, COLS)]):
				var o := items[k]
				if o == i: continue
				var dx := at_x - px[o]
				var dy := at_y - py[o]
				var d := dx * dx + dy * dy
				if d >= REACH * REACH: continue
				if d < 0.01:
					ax += 1.0 if i > o else -1.0
					continue
				var far := sqrt(d)
				var push := (REACH - far) / far
				ax += dx * push
				ay += dy * push
				seen += 1
				if seen >= 24: break
		var gx := x - at_x
		var gy := y - at_y
		var long := maxf(sqrt(gx * gx + gy * gy), 1.0)
		var to_x := at_x + gx / long * speed[i] * step + clampf(ax * 0.22, -5.0, 5.0)
		var to_y := at_y + gy / long * speed[i] * step + clampf(ay * 0.22, -5.0, 5.0)
		if to_x < x - EDGE: to_x += EDGE * 2.0
		if to_x > x + EDGE: to_x -= EDGE * 2.0
		if to_y < y - EDGE: to_y += EDGE * 2.0
		if to_y > y + EDGE: to_y -= EDGE * 2.0
		new_x[i - from] = to_x
		new_y[i - from] = to_y
		new_hurt[i - from] = maxf(hurt[i] - step * 6.0, 0.0)
	gate.lock()
	parts[part] = [new_x, new_y, new_hurt]
	gate.unlock()

func strike(at_x: float, at_y: float, reach: float, power: float, most: int) -> int:
	var hit := 0
	var col := column(at_x, left)
	var row0 := column(at_y, top)
	for line in range(maxi(row0, 1), mini(row0 + 2, COLS) + 1):
		var first := (line - 1) * COLS
		for k in range(starts[first + maxi(col - 1, 0)], starts[first + mini(col + 2, COLS)]):
			if hit >= most: return hit
			var i := items[k]
			var dx := fx[i] - at_x
			var dy := fy[i] - at_y
			if life[i] <= 0.0 or dx * dx + dy * dy > reach * reach: continue
			life[i] -= power
			hurt[i] = 1.0
			hit += 1
			if numbers.size() < MOST_NUMBERS * 4: numbers.append_array([fx[i], fy[i] - 14.0, 0.6, floorf(power)])
	return hit

func live(step: float, dx: float, dy: float) -> void:
	time += step
	var far := maxf(sqrt(dx * dx + dy * dy), 1.0)
	x += dx / far * 170.0 * step
	y += dy / far * 170.0 * step
	spawn()
	build()
	var count_parts := (nf + 511) / 512
	parts.resize(count_parts)
	WorkerThreadPool.wait_for_group_task_completion(WorkerThreadPool.add_group_task(step_part, count_parts, -1, true))
	var all_x := PackedFloat32Array()
	var all_y := PackedFloat32Array()
	var all_hurt := PackedFloat32Array()
	for p in parts:
		all_x.append_array(p[0])
		all_y.append_array(p[1])
		all_hurt.append_array(p[2])
	for all in [all_x, all_y, all_hurt]: all.resize(wanted + 1)
	fx = all_x
	fy = all_y
	hurt = all_hurt
	reload -= step
	if reload <= 0.0:
		reload = 0.5 / (1.0 + level * 0.12)
		var count := mini(3 + level, 72)
		var turn := roll() * T
		for i in count:
			var a := turn + i * T / count
			bolts.append_array([x, y, cos(a) * 420.0, sin(a) * 420.0, 1.6, 2 + level / 5])
	var power := 10.0 + level * 2.0
	var kept := 0
	for i in range(0, bolts.size(), 6):
		var bx := bolts[i] + bolts[i + 2] * step
		var by := bolts[i + 1] + bolts[i + 3] * step
		var alive := bolts[i + 4] - step
		var may := int(bolts[i + 5])
		var hit := strike(bx, by, 18.0, power, 1)
		if hit >= may: continue
		if alive > 0.0:
			bolts[kept] = bx
			bolts[kept + 1] = by
			bolts[kept + 2] = bolts[i + 2]
			bolts[kept + 3] = bolts[i + 3]
			bolts[kept + 4] = alive
			bolts[kept + 5] = may - hit
			kept += 6
	bolts.resize(kept)
	for i in blades():
		var at := blade(i)
		strike(at.x, at.y, 24.0, power * 0.5, 12)
	kept = 0
	for i in nf:
		if life[i] > 0.0:
			if kept != i:
				fx[kept] = fx[i]
				fy[kept] = fy[i]
				life[kept] = life[i]
				hurt[kept] = hurt[i]
				speed[kept] = speed[i]
				kind[kept] = kind[i]
			kept += 1
			continue
		kills += 1
		if gems.size() < MOST_GEMS * 3: gems.append_array([fx[i], fy[i], 1 + kind[i]])
		else: gems[kills % MOST_GEMS * 3 + 2] += 1 + kind[i]
		for k in 6:
			if sparks.size() >= MOST_SPARKS * 6: break
			var a := roll() * T
			var v := 60.0 + roll() * 170.0
			sparks.append_array([fx[i], fy[i], cos(a) * v, sin(a) * v, 1.0, kind[i]])
	nf = kept
	kept = 0
	for i in range(0, gems.size(), 3):
		var gx := x - gems[i]
		var gy := y - gems[i + 1]
		var d := gx * gx + gy * gy
		if d < 324.0:
			xp += int(gems[i + 2])
			continue
		var k := 420.0 * step / sqrt(d) if d < 16900.0 else 0.0
		gems[kept] = gems[i] + gx * k
		gems[kept + 1] = gems[i + 1] + gy * k
		gems[kept + 2] = gems[i + 2]
		kept += 3
	gems.resize(kept)
	while xp >= 5 + level * level * 3:
		xp -= 5 + level * level * 3
		level += 1
	kept = 0
	for i in range(0, sparks.size(), 6):
		var alive := sparks[i + 4] - step * 2.4
		if alive <= 0.0: continue
		sparks[kept] = sparks[i] + sparks[i + 2] * step
		sparks[kept + 1] = sparks[i + 1] + sparks[i + 3] * step
		sparks[kept + 2] = sparks[i + 2]
		sparks[kept + 3] = sparks[i + 3]
		sparks[kept + 4] = alive
		sparks[kept + 5] = sparks[i + 5]
		kept += 6
	sparks.resize(kept)
	kept = 0
	for i in range(0, numbers.size(), 4):
		var alive := numbers[i + 2] - step
		if alive <= 0.0: continue
		numbers[kept] = numbers[i]
		numbers[kept + 1] = numbers[i + 1] - 40.0 * step
		numbers[kept + 2] = alive
		numbers[kept + 3] = numbers[i + 3]
		kept += 4
	numbers.resize(kept)

func put(what: int, at_x: float, at_y: float, w: float, h: float, c: Color) -> void:
	draw_texture_rect_region(sheet, Rect2(at_x - w / 2.0, at_y - h / 2.0, w, h), cells[what], c)
	drawn += 1
func digits(v: int, at_x: float, at_y: float, size: float, c: Color) -> void:
	var s := str(v)
	var l := at_x - (s.length() - 1) * size * 0.36
	for i in s.length(): put(16 + s.unicode_at(i) - 48, l + i * size * 0.72, at_y, size, size, c)

func _draw() -> void:
	drawn = 0
	var ox := WIDE / 2.0 - x
	var oy := HIGH / 2.0 - y
	var first_x := floori(-ox / 80.0)
	var first_y := floori(-oy / 80.0)
	for row in 11:
		for col in 18:
			if (first_x + col + first_y + row) & 1: put(8, ox + (first_x + col + 0.5) * 80.0, oy + (first_y + row + 0.5) * 80.0, 80.0, 80.0, Color(0.085, 0.10, 0.105))
	for i in range(0, gems.size(), 3):
		var at_x := gems[i] + ox
		var at_y := gems[i + 1] + oy
		if at_x > -20.0 and at_y > -20.0 and at_x < WIDE + 20.0 and at_y < HIGH + 20.0: put(6, at_x, at_y, 16.0, 16.0, Color(1.0, 0.45, 0.6) if gems[i + 2] > 3.0 else Color(0.35, 0.85, 1.0))
	var beat := time * 9.0
	for k in starts[COLS * COLS]:
		var i := items[k]
		if i >= nf: continue
		var at_x := fx[i] + ox
		var at_y := fy[i] + oy
		if at_x < -30.0 or at_y < -30.0 or at_x > WIDE + 30.0 or at_y > HIGH + 30.0: continue
		var hop := sin(beat + i)
		var big := 26.0 + kind[i] * 3.0
		var c := 1.0 - hurt[i] * 0.55
		var w := big * (1.0 + hop * 0.05)
		var h := big * (1.0 - hop * 0.07)
		draw_texture_rect_region(sheet, Rect2(at_x - w / 2.0, at_y - h / 2.0, w, h), cells[kind[i]], Color(1.0, c, c))
		drawn += 1
	put(7, WIDE / 2.0, HIGH / 2.0, 130.0, 130.0, Color(1.0, 0.85, 0.5, 0.35))
	for i in blades():
		var at := blade(i)
		draw_set_transform(Vector2(at.x + ox, at.y + oy), time * 14.0)
		put(9, 0.0, 0.0, 38.0, 38.0, Color(0.85, 0.95, 1.0))
	draw_set_transform(Vector2.ZERO)
	for i in range(0, bolts.size(), 6): put(5, bolts[i] + ox, bolts[i + 1] + oy, 20.0, 20.0, Color(1.0, 0.86, 0.35))
	put(4, WIDE / 2.0, HIGH / 2.0, 36.0, 36.0, Color.WHITE)
	for i in range(0, sparks.size(), 6):
		var c := COLOURS[int(sparks[i + 5])]
		var size := 5.0 + 11.0 * sparks[i + 4]
		c.a = sparks[i + 4]
		draw_texture_rect_region(sheet, Rect2(sparks[i] + ox - size / 2.0, sparks[i + 1] + oy - size / 2.0, size, size), cells[7], c)
		drawn += 1
	for i in range(0, numbers.size(), 4): digits(int(numbers[i + 3]), numbers[i] + ox, numbers[i + 1] + oy, 15.0, Color(1.0, 1.0, 0.85, minf(numbers[i + 2] * 3.0, 1.0)))
	digits(level, WIDE - 40.0, 36.0, 32.0, Color(0.35, 0.85, 1.0))
	digits(kills, WIDE / 2.0, 40.0, 38.0, Color.WHITE)
	digits(nf, 70.0, 36.0, 26.0, Color(1.0, 0.55, 0.5))

func _process(_step: float) -> void:
	if over > 0:
		over += 1
		if over == 4 and image != "": get_viewport().get_texture().get_image().save_png(image)
		if over > 5: get_tree().quit()
		return
	var now := Time.get_ticks_usec()
	if n == steps:
		warm = now
		worst = 0.0
		slow = 0
		rules = 0.0
	elif n > 0:
		var took := (now - last) / 1000.0
		worst = maxf(worst, took)
		if took > 16.666667: slow += 1
	last = now
	if n == steps * 2:
		var spent := (now - warm) / 1000.0 / steps
		printerr("godot|%d|%.1f|%.2f rules|%.1f worst|%d of %d too slow|%d kills, %d drawn|%s, %s, debug %s" % [wanted, 1000.0 / spent, rules / steps, worst, slow, steps, kills, drawn, Engine.get_version_info().string, RenderingServer.get_video_adapter_name(), OS.is_debug_build()])
		over = 1
		return
	n += 1
	live(1.0 / 60.0, cos(time * 0.6), sin(time * 0.6))
	rules += (Time.get_ticks_usec() - now) / 1000.0
	queue_redraw()
