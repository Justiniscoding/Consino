extends Node2D

var main_scene = preload("res://Scenes/game.tscn")

func _ready() -> void:
	await $Button.pressed
	get_tree().change_scene_to_packed(main_scene)
