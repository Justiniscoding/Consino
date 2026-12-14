extends Interactable

@export var machine_scene: PackedScene
@export var text := "Open slot machine"

var ui_node: Node
var scene: Node

var machine_tween: Tween

func _ready() -> void:
	interaction_text = text
	super()

	ui_node = get_tree().current_scene.get_node("Machine UI")

	Global.close_game.connect(func():
		Global.change_money(Global.current_bet)
		Global.current_bet = 0
		exited()
		get_tree().current_scene.get_node("UI/Watch out").modulate.a = 1.0
		get_tree().current_scene.get_node("UI/Watch out").show())

func interaction() -> void:
	if ui_node.has_node(str(name)):
		scene = ui_node.get_node(str(name))
		scene.show()
	else:
		scene = machine_scene.instantiate()
		scene.name = name
		ui_node.add_child(scene)

	scene.position.y = 320

	ui_node.show()

	if machine_tween and machine_tween.is_running():
		machine_tween.kill()
	
	machine_tween = get_tree().create_tween()

	machine_tween.tween_property(ui_node.get_node("ColorRect"), "color:a", 0.7, 0.1)
	machine_tween.parallel().tween_property(get_tree().current_scene.get_node("UI/Top Bar"), "position:y", -33, 0.2)

	Global.quick_tween(scene, "position:y", 0, 0.2)
	Global.playing_game = true

	machine_tween.play()

func exited() -> void:
	if not scene:
		return
	
	Global.current_bet = 0

	if machine_tween and machine_tween.is_running():
		machine_tween.kill()
	
	machine_tween = get_tree().create_tween()

	Global.cheating = false

	machine_tween.tween_property(get_tree().current_scene.get_node("UI/Top Bar"), "position:y", 0, 0.4)
	# machine_tween.parallel().tween_property(scene, "position:y", 320.0, 0.4)
	machine_tween.tween_property(ui_node.get_node("ColorRect"), "color:a", 0.0, 0.5)

	Global.playing_game = false
	Global.quick_tween(scene, "position:y", 320.0, 0.2).finished.connect(func (): 
		# if "BlackJack" in scene.name:
		# 	scene.queue_free()
		# 	Global.playingMainMusic = true)
		if scene:
			scene.queue_free()
			Engine.time_scale = 1.0
			Global.playingMainMusic = true
			if get_tree().current_scene.get_node("UI/Watch out").visible:
				await get_tree().create_timer(1).timeout
				await Global.quick_tween(get_tree().current_scene.get_node("UI/Watch out"), "modulate:a", 0.0, 0.3).finished
				get_tree().current_scene.get_node("UI/Watch out").hide()
				get_tree().current_scene.get_node("UI/Watch out").modulate.a = 1.0)

	machine_tween.play()

func _physics_process(_delta: float) -> void:
	if Input.is_action_just_pressed("ui_cancel"):
		exited()
