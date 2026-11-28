extends Area2D

# Basic settings
@onready var animated_sprite: AnimatedSprite2D = $AnimatedSprite2D
@onready var collision_shape: CollisionShape2D = $CollisionShape2D

func _ready() -> void:
	# Start hidden and not interactable
	visible = false
	collision_shape.disabled = true

func activate_key() -> void:
	# Reveal the key, enable its collision, and play the animation
	visible = true
	collision_shape.set_deferred("disabled", false)
	animated_sprite.play("rotating") 

func _on_body_entered(body: Node2D) -> void:
	# If the player touch the key then it will signals trigger_win()
	if body is CharacterBody2D:
		get_parent().trigger_win()
