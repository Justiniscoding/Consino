extends Node2D

var slot_index = 1
var is_spinning = false

var spin_time = 0

var rand_time = 0.5 - randf()

var shake_tween: Tween

var cheating = false

func setGlow(amount: float) -> void:
	var current = $CanvasLayer/ColorRect.material.get_shader_parameter("intensity")
	var tween = create_tween()
	tween.tween_method(
		func(v): $CanvasLayer/ColorRect.material.set_shader_parameter("intensity", v),
		current, amount, 0.4)

func _ready() -> void:
	Global.playingMainMusic = false
	$Pull.connect("pressed", pull)

	$CanvasLayer/ColorRect.material.set_shader_parameter("intensity", 0.0)

	$Cheat.was_pressed.connect(func ():
		setGlow(0.2)
		$Cheat.hide()
		Global.cheating = true
		cheating = true
		Global.quick_tween($AudioStreamPlayer2D, "pitch_scale", 0.5, 1.5)
		Engine.time_scale = 0.5)
	
	$Stop.pressed.connect(func ():
		get_node("Slots/Slot" + str(slot_index)).get_child(0).stop()
		setGlow(0.3 + 0.15 * slot_index)
		slot_index += 1
		if slot_index == 4:
			calculate_win()
			slot_index = 1
			$Stop.hide()
			is_spinning = false
			setGlow(0.2))

func calculate_win() -> void:
	var icons = []

	for i in range(3):
		icons.push_back($Slots.get_child(i).get_child(0).get_icon())
	
	var multiplier = 0
	
	if icons[0] == icons[1] and icons[0] == icons[2]: # three of same
		if icons[0] == 1: # 7
			multiplier = 100
		elif icons[0] == 0: # bar
			multiplier = 50
		else:
			multiplier = 10
	elif icons[0] == 4 and icons[1] == 4 or icons[0] == 4 and icons[2] == 4 or icons[1] == 4 and icons[2] == 4: # two cherries
		multiplier = 5
	elif icons[0] == 4 or icons[1] == 4 or icons[2] == 4: # one cherry
		multiplier = 2
	
	if multiplier == 0:
		if shake_tween and shake_tween.is_running():
			shake_tween.kill()

		shake_tween = get_tree().create_tween()

		shake_tween.tween_await(get_tree().create_timer(0.15).timeout)

		shake_tween.tween_property(self, "position:x", randf_range(5, 10), 0.05)
		shake_tween.tween_property(self, "position:x", -randf_range(5, 10), 0.10)
		shake_tween.tween_property(self, "position:x", 0.0, 0.05)

		shake_tween.play()
		$SlotWin2.play()

	if multiplier != 0:
		$SlotWin.play()
	Global.change_money(10 * multiplier)

func pull() -> void:
	if not is_spinning and visible and not $AnimatedSprite2D.is_playing():
		$AnimatedSprite2D.play("pull_down")

		await $AnimatedSprite2D.animation_finished

		$AnimatedSprite2D.play("pull_up")

		Global.change_money(-10)

		for i in range($Slots.get_child_count()):
			$Slots.get_child(i).get_child(0).start(200 + 75 * i)

		is_spinning = true

func _process(delta: float) -> void:
	if Input.is_action_just_pressed("space"):
		pull()
	
	if is_spinning:
		spin_time += delta

		if cheating:
			$Stop.show()
			$Stop.position.x = 96 + 49 * (slot_index - 1)

		for i in range(3):
			if spin_time > 1.5 + i * 0.5 + rand_time and not cheating:
				get_node("Slots/Slot" + str(i + 1)).get_child(0).stop()

				if i == 2:
					calculate_win()
					rand_time = 0.5 - randf()
					is_spinning = false
					slot_index = 1
					spin_time = 0
