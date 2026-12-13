extends Node2D

signal dialog_finished

var showing_dialog = false

func get_dialog() -> Node:
	return get_tree().current_scene.get_node("Dialog")

func load_dialog(dialog, image: CompressedTexture2D) -> void:
	showing_dialog = true
	get_dialog().load_dialog(dialog, image)

func hid_dialog() -> void:
	showing_dialog = false
	dialog_finished.emit()

func close_dialog() -> void:
	get_dialog().close()
