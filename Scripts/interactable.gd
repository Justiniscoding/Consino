extends Area2D
class_name Interactable

var label: Label

var interaction_text = "Press E to interact"

var text_tween: Tween

func show_interaction() -> void:
	Global.set_interaction(false)

	label.show()

	if text_tween and text_tween.is_running():
		text_tween.kill()

	text_tween = get_tree().create_tween()

	text_tween.tween_property(label, "modulate:a", 1.0, 0.15)

	set_process(true)
	entered()

func hide_interaction() -> void:
	set_process(false)

	if text_tween and text_tween.is_running():
		text_tween.kill()

	text_tween = get_tree().create_tween()

	text_tween.tween_property(label, "modulate:a", 0.0, 0.35)
	text_tween.tween_property(label, "visible", false, 0.0)

	text_tween.play()

func _ready() -> void:
	set_process(false)

	label = Label.new()
	label.text = interaction_text
	label.visible = false

	label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	label.add_theme_font_override("font", load("res://Art/main font.png"))
	label.set_anchors_preset(Control.LayoutPreset.PRESET_CENTER)

	label.add_theme_font_size_override("font_size", 8)

	label.modulate.a = 0

	var marker = get_node_or_null("Control")

	if marker:
		label.position = marker.position

	add_child(label)

	label.position -= label.size / 2.0

	body_entered.connect(func (body):
		if not Global.can_interact or not body is CharacterBody2D:
			return
		show_interaction())


	body_exited.connect(func (body):
		if not body is CharacterBody2D:
			return

		Global.set_interaction(true)
		exited_interaction()
		exited()
		hide_interaction())
	
	Global.interaction_ended.connect(func ():
		if has_overlapping_bodies() and Global.can_interact:
			for body in get_overlapping_bodies():
				if body is CharacterBody2D:
					show_interaction())

func interaction() -> void:
	pass

func entered() -> void:
	pass

func exited() -> void:
	pass

func exited_interaction() -> void:
	pass

func _process(_delta: float) -> void:
	if Input.is_action_just_pressed("interact"):
		interaction()
		hide_interaction()
