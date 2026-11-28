extends CharacterBody2D

# Basic settings and node references
@export var speed: float = 700.0
@export var player_target: Node2D
@onready var animated_sprite: AnimatedSprite2D = $AnimatedSprite2D
@onready var collision_shape: CollisionShape2D = $CollisionShape2D
@onready var death_sound: AudioStreamPlayer = $DeathSound 
@onready var death_label: Label = $"../CanvasLayer2/DeathLabel"

# Declare variables
var is_active: bool = false
var is_dying: bool = false # Makes sure the death timer only runs once
var move_direction: Vector2 = Vector2.ZERO
var bounce_timer: float = 0.0

func _ready() -> void:
	# Hide the fireball, turn off its hitbox, and hide the death label when the game starts
	visible = false
	if collision_shape:
		collision_shape.disabled = true
	if death_label:
		death_label.visible = false
	is_active = false
	is_dying = false

func activate_fireball() -> void:
	# Show the fireball, turn on its hitbox, and start moving
	visible = true
	if collision_shape:
		collision_shape.set_deferred("disabled", false)
	is_active = true
	is_dying = false
	if animated_sprite:
		animated_sprite.play("default")
	_pick_random_direction()

func _pick_random_direction() -> void:
	# Pick a completely random angle to fly toward
	var random_angle = randf() * TAU
	move_direction = Vector2(cos(random_angle), sin(random_angle)).normalized()

func _physics_process(delta: float) -> void:
	# Do nothing if the fireball is asleep or the player just died
	if not is_active or is_dying:
		return
		
	# Every 2 seconds, adjust course roughly toward the player
	bounce_timer += delta
	if bounce_timer > 2.0:
		bounce_timer = 0.0
		if player_target == null:
			player_target = get_tree().get_first_node_in_group("Player")
		
		if player_target:
			var to_player = (player_target.global_position - global_position).normalized()
			var random_offset = Vector2(randf_range(-0.8, 0.8), randf_range(-0.8, 0.8))
			move_direction = (to_player + random_offset).normalized()

	# Move the fireball and slide against walls
	velocity = move_direction * speed
	var collision = move_and_slide()

	# Bounce in a new random direction if we hit a wall
	if collision:
		_pick_random_direction()

	# Flip the sprite left or right depending on where it's flying
	if animated_sprite:
		if move_direction.x < 0:
			animated_sprite.flip_h = true
		else:
			animated_sprite.flip_h = false

	# Player touch detection 
func _on_hitbox_body_entered(body: Node2D) -> void:
	if is_active and not is_dying and body.is_in_group("Player"):
		trigger_player_death()

func trigger_player_death() -> void:
	# Stop if the death happen
	if is_dying:
		return
	is_dying = true
	
	# Freeze the fireball in place
	speed = 0.0 
	velocity = Vector2.ZERO
	
	# Show the death label text on the screen
	if death_label:
		death_label.visible = true
	
	# Play the death sound effect 
	if death_sound:
		death_sound.play()
	
	# Wait for 1 second so the sound and text display fully, then restart the level
	await get_tree().create_timer(2.0).timeout
	get_tree().reload_current_scene()
