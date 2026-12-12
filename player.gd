extends CharacterBody2D

var run_speed: float = 400.0
var jump_velocity: float = -900.0
var gravity: float = 1800.0
var is_dead: bool = false

func _physics_process(delta: float) -> void:
	if is_dead:
		return
	
	# Gravity
	if not is_on_floor():
		velocity.y += gravity * delta
	
	# Jump
	if Input.is_action_just_pressed("jump") and is_on_floor():
		velocity.y = jump_velocity
		# Extra cranked jump particles or something
	
	# Run
	velocity.x = run_speed
	
	move_and_slide()
	
	# Check for obstacle hits
	for i in get_slide_collision_count():
		var collision = get_slide_collision(i)
		if collision.get_collider().is_in_group("obstacles"):
			get_parent().game_over_trigger()
			die()
			break

func set_run_speed(speed: float) -> void:
	run_speed = speed

func die() -> void:
	is_dead = true
	velocity = Vector2.ZERO
	# Visual death
	modulate = Color(1, 0.2, 0.2)
