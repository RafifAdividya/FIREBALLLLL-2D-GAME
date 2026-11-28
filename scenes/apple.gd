extends Area2D

signal collected

func _on_body_entered(body: Node2D) -> void:
	if body is CharacterBody2D: # Detects the Player script
		collected.emit()
		queue_free() # Deletes the apple after being picked up
