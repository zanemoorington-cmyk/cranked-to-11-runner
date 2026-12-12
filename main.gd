extends Node2D

# Cranked to 11 - Endless Runner
# Theme: SPEED cranked past the limit!
# Made for MFG Gambler's Jam. No generative AI used in final assets - pure code.

var player: CharacterBody2D
var camera: Camera2D
var score: float = 0.0
var crank_level: float = 1.0
var game_over: bool = false
var base_speed: float = 400.0
var spawn_timer: float = 0.0
var obstacles: Array[Node2D] = []
var particles: GPUParticles2D

var ui_label: Label
var crank_label: Label
var overlay: ColorRect

func _ready() -> void:
	# Background that shifts hue
	var bg = ColorRect.new()
	bg.color = Color(0.1, 0.05, 0.2)
	bg.size = Vector2(4000, 2000)
	bg.position = Vector2(-1000, -500)
	add_child(bg)
	
	# Create player
	player = CharacterBody2D.new()
	player.position = Vector2(200, 530)
	player.add_to_group("player")
	
	var collision = CollisionShape2D.new()
	var shape = RectangleShape2D.new()
	shape.size = Vector2(40, 60)
	collision.shape = shape
	player.add_child(collision)
	
	# Visual for player - neon triangle-ish via Polygon2D
	var poly = Polygon2D.new()
	poly.polygon = PackedVector2Array([Vector2(-20, 30), Vector2(20, 30), Vector2(0, -30)])
	poly.color = Color(0.2, 1.0, 0.8)
	player.add_child(poly)
	
	# Trail particles
	particles = GPUParticles2D.new()
	particles.amount = 80
	particles.lifetime = 0.4
	particles.explosiveness = 0.1
	particles.emitting = true
	var process_mat = ParticleProcessMaterial.new()
	process_mat.direction = Vector3(-1, 0, 0)
	process_mat.spread = 20
	process_mat.initial_velocity_min = 50
	process_mat.initial_velocity_max = 150
	process_mat.scale_min = 0.3
	process_mat.scale_max = 1.0
	process_mat.color = Color(0.2, 1.0, 0.8, 0.8)
	particles.process_material = process_mat
	player.add_child(particles)
	
	add_child(player)
	player.set_script(load("res://player.gd"))
	
	# Camera
	camera = Camera2D.new()
	camera.position_smoothing_enabled = true
	camera.position_smoothing_speed = 8.0
	add_child(camera)
	
	# Ground (long strip that we recycle conceptually)
	var ground = StaticBody2D.new()
	var ground_col = CollisionShape2D.new()
	var ground_shape = RectangleShape2D.new()
	ground_shape.size = Vector2(10000, 40)
	ground_col.shape = ground_shape
	ground_col.position = Vector2(5000, 580)
	ground.add_child(ground_col)
	var ground_vis = ColorRect.new()
	ground_vis.size = Vector2(10000, 40)
	ground_vis.position = Vector2(0, 560)
	ground_vis.color = Color(0.3, 0.3, 0.4)
	ground.add_child(ground_vis)
	add_child(ground)
	
	# UI
	var canvas = CanvasLayer.new()
	add_child(canvas)
	
	ui_label = Label.new()
	ui_label.position = Vector2(40, 30)
	ui_label.add_theme_font_size_override("font_size", 48)
	ui_label.add_theme_color_override("font_color", Color.WHITE)
	ui_label.text = "SCORE: 0"
	canvas.add_child(ui_label)
	
	crank_label = Label.new()
	crank_label.position = Vector2(40, 100)
	crank_label.add_theme_font_size_override("font_size", 36)
	crank_label.add_theme_color_override("font_color", Color(1.0, 0.3, 0.3))
	crank_label.text = "CRANK: 1.0"
	canvas.add_child(crank_label)
	
	overlay = ColorRect.new()
	overlay.color = Color(1, 0, 0, 0)
	overlay.size = Vector2(1280, 720)
	overlay.mouse_filter = Control.MOUSE_FILTER_IGNORE
	canvas.add_child(overlay)
	
	# Instructions
	var instr = Label.new()
	instr.position = Vector2(40, 650)
	instr.add_theme_font_size_override("font_size", 24)
	instr.text = "SPACE to JUMP | Survive the CRANK!"
	canvas.add_child(instr)

func _process(delta: float) -> void:
	if game_over:
		return
	
	# Increase crank over time - CRANKED TO 11!
	crank_level += delta * 0.15
	if crank_level > 20.0:
		crank_level = 20.0  # Cap so it doesn't break, but way past 11
	
	var current_speed = base_speed * crank_level
	
	# Move player
	if player.has_method("set_run_speed"):
		player.set_run_speed(current_speed)
	
	# Camera follow
	camera.position = player.position + Vector2(300, -100)
	
	# Screen shake based on crank
	if crank_level > 5.0:
		var shake = (crank_level - 5.0) * 2.0
		camera.offset = Vector2(randf_range(-shake, shake), randf_range(-shake, shake))
	else:
		camera.offset = Vector2.ZERO
	
	# Spawn obstacles more frequently as crank increases
	spawn_timer -= delta
	var spawn_interval = max(0.3, 1.8 - crank_level * 0.08)
	if spawn_timer <= 0.0:
		spawn_obstacle()
		spawn_timer = spawn_interval
	
	# Score
	score += current_speed * delta * 0.05
	ui_label.text = "SCORE: %d" % int(score)
	crank_label.text = "CRANK: %.1f" % crank_level
	
	# Visual crank effects - color flash
	if crank_level > 8.0:
		var flash = sin(Time.get_ticks_msec() * 0.02) * 0.3
		overlay.color = Color(1.0, 0.2, 0.0, abs(flash) * (crank_level / 20.0))
	
	# Clean up old obstacles
	for obs in obstacles.duplicate():
		if obs.position.x < player.position.x - 800:
			obbs.queue_free()
			obbs.erase(obs)

func spawn_obstacle() -> void:
	var obs = StaticBody2D.new()
	obbs.add_to_group("obstacles")
	
	var height = randf_range(40, 120 + crank_level * 5)
	var width = randf_range(30, 60)
	
	var col = CollisionShape2D.new()
	var shape = RectangleShape2D.new()
	shape.size = Vector2(width, height)
	col.shape = shape
	col.position = Vector2(0, -height / 2.0)
	obbs.add_child(col)
	
	var vis = ColorRect.new()
	vis.size = Vector2(width, height)
	vis.position = Vector2(-width / 2.0, -height)
	vis.color = Color(1.0, 0.2 + randf() * 0.5, 0.1).lerp(Color.RED, clamp(crank_level / 15.0, 0, 1))
	obbs.add_child(vis)
	
	# Position ahead, bottom aligned to ground
	obbs.position = Vector2(player.position.x + randf_range(700, 1200), 560)
	add_child(obs)
	obbs.append(obs)

func game_over_trigger() -> void:
	if game_over:
		return
	game_over = true
	ui_label.text = "CRANKED TOO HARD!\nFinal Score: %d\nPress R to restart" % int(score)
	crank_label.text = "GAME OVER"
	overlay.color = Color(0.5, 0, 0, 0.6)
	# Stop player
	if player.has_method("die"):
		player.die()

func _input(event: InputEvent) -> void:
	if game_over and event is InputEventKey and event.pressed and event.keycode == KEY_R:
		get_tree().reload_current_scene()
