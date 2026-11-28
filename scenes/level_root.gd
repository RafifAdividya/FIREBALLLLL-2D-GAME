extends Node2D

# Basic settings
@onready var apple_sound: AudioStreamPlayer = $AppleSound
@onready var keys: Area2D = $Keys
@onready var fireball: CharacterBody2D = $Fireball
@onready var win_label: Label = $CanvasLayer/WinLabel

# Declare variable such as total_apple and collected_apples
var total_apples: int = 0
var collected_apples: int = 0

func _ready() -> void:
	# If player touch apple then total collected += 1
	for child in get_children():
		if child is Area2D and child.has_signal("collected"):
			total_apples += 1
			child.collected.connect(_on_apple_collected)
			
	print("Total apples found: ", total_apples)

func _on_apple_collected() -> void:
	# When the apple is collected then it play apple_sound
	apple_sound.play()
	collected_apples += 1
	print("Apples: ", collected_apples, "/", total_apples)
	
	if collected_apples >= total_apples:
		# When all of the apples are collected, then it will spawn the keys and activate fireball
		keys.activate_key()
		fireball.activate_fireball()

func trigger_win() -> void:
	# If the player touch the key then the win_label text is true
	win_label.visible = true
	get_tree().paused = true
