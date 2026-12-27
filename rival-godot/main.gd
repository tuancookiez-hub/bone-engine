extends Node2D
# The same moving pictures as ../bench: godot --path . -- COUNT SECONDS WAY [IMAGE.png]
# WAY "nodes": a Sprite2D for each, as most games are made. "multi": one MultiMesh for all, Godot's way for very many.

const WIDE := 1280.0
const HIGH := 720.0
const SIZE := 24.0

var count := 1000
var seconds := 4.0
var way := "nodes"
var image := ""
var places := PackedVector2Array()
var speeds := PackedVector2Array()
var sprites: Array[Sprite2D] = []
var multi: MultiMesh
var dice := 7
var start := 0
var warm := 0
var frames := 0
var done := false

func roll() -> float:
	dice = (dice * 1664525 + 1013904223) & 0xffffffff
	return float(dice >> 8) / 16777216.0

func bead() -> ImageTexture:
	var i := Image.create(64, 64, false, Image.FORMAT_RGBA8)
	for y in 64:
		for x in 64:
			var d := Vector2(x - 31.5, y - 31.5)
			var light := 0.72 + 0.28 * clampf(1.0 - (d + Vector2(9, 10)).length() / 26.0, 0.0, 1.0)
			i.set_pixel(x, y, Color(light, light, light, clampf(30.5 - d.length(), 0.0, 1.0)))
	return ImageTexture.create_from_image(i)

func _ready() -> void:
	var a := OS.get_cmdline_user_args()
	if a.size() > 0: count = int(a[0])
	if a.size() > 1: seconds = float(a[1])
	if a.size() > 2: way = a[2]
	if a.size() > 3: image = a[3]
	var picture := bead()
	if way == "multi":
		multi = MultiMesh.new()
		multi.use_colors = true
		var quad := QuadMesh.new()
		# Up is down in a mesh.
		quad.size = Vector2(SIZE, -SIZE)
		multi.mesh = quad
		multi.instance_count = count
		var one := MultiMeshInstance2D.new()
		one.multimesh = multi
		one.texture = picture
		add_child(one)
	for i in count:
		var x := roll()
		var y := roll()
		var dx := roll()
		var dy := roll()
		places.append(Vector2(x * WIDE, y * HIGH))
		speeds.append(Vector2((dx - 0.5) * 400.0, (dy - 0.5) * 400.0))
		var r := roll()
		var g := roll()
		var b := roll()
		var colour := Color(0.35 + 0.65 * r, 0.35 + 0.65 * g, 0.35 + 0.65 * b)
		if way == "multi":
			multi.set_instance_color(i, colour)
		else:
			var s := Sprite2D.new()
			s.texture = picture
			s.scale = Vector2(SIZE / 64.0, SIZE / 64.0)
			s.modulate = colour
			add_child(s)
			sprites.append(s)
	start = Time.get_ticks_usec()

func _process(_delta: float) -> void:
	if done: return
	for i in count:
		var p := places[i] + speeds[i] / 60.0
		var d := speeds[i]
		if (p.x < 0.0 and d.x < 0.0) or (p.x > WIDE and d.x > 0.0): d.x = -d.x
		if (p.y < 0.0 and d.y < 0.0) or (p.y > HIGH and d.y > 0.0): d.y = -d.y
		places[i] = p
		speeds[i] = d
		if way == "multi": multi.set_instance_transform_2d(i, Transform2D(0.0, p))
		else: sprites[i].position = p
	var now := Time.get_ticks_usec()
	frames += 1
	if warm == 0:
		if now - start > 1500000:
			warm = now
			frames = 0
	elif now - warm >= seconds * 1000000.0:
		done = true
		var rate := frames / ((now - warm) / 1000000.0)
		print("godot-%s|%d|%.1f|%.3f|-|%s" % [way, count, rate, 1000.0 / rate, RenderingServer.get_video_adapter_name()])
		if image != "":
			await RenderingServer.frame_post_draw
			get_viewport().get_texture().get_image().save_png(image)
		get_tree().quit()
