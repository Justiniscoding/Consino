extends CanvasLayer

const TEXT_DELAY = 35 / 1000.0

var dialog_array = []

var text_timer = 0
var line_index = 0 
var char_index = 0
var showing_text = false

var tween: Tween

func _ready() -> void:
	set_process(false)

func load_dialog(dialog, image: CompressedTexture2D) -> void:
	if showing_text == true or is_processing() or visible:
		return

	show()
	dialog_array = dialog
	$Outline/Character.texture = image
	$Dialog.text = ""

	text_timer = 0
	line_index = 0
	char_index = 0

	if tween and tween.is_running():
		tween.kill()

	tween = get_tree().create_tween()
	tween.tween_property($Background, "position:x", 0.0, 0.5)
	tween.parallel().tween_property($Outline, "position:y", 0, 0.5)

	tween.play()

	await tween.finished

	showing_text = true
	set_process(true)

func close() -> void:
	if get_tree() == null:
		return

	showing_text = false
	set_process(false)

	$Dialog.text = ""
	$"Press Enter".hide()

	text_timer = 0
	line_index = 0
	char_index = 0

	if tween and tween.is_running():
		tween.kill()

	tween = get_tree().create_tween()
	tween.tween_property($Background, "position:x", 320, 0.35)
	tween.parallel().tween_property($Outline, "position:y", 64, 0.35)

	tween.play()

	await tween.finished

	$Background.position.x = -320

	hide()

	DialogManager.hid_dialog()

func _process(delta: float) -> void:
	if Input.is_action_just_pressed("ui_accept"):
		if len(dialog_array[line_index]) == char_index:
			$"Press Enter".hide()
			line_index += 1
			char_index = 0

			$Dialog.text = ""

			if line_index != dialog_array.size():
				showing_text = true
			else:
				close()
				set_process(false)
		else:
			$Dialog.text = dialog_array[line_index]
			char_index = len(dialog_array[line_index])
			$"Press Enter".show()
			showing_text = false

	if text_timer <= 0 and showing_text:
		text_timer = TEXT_DELAY

		if len(dialog_array[line_index]) == char_index:
			showing_text = false
			$"Press Enter".show()
			return
			
		$Dialog.text += dialog_array[line_index][char_index]

		char_index += 1
	
	text_timer -= delta
