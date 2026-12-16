extends Node2D

var region_max = 159.0

var played_heat = false

func _ready() -> void:
	$CanvasLayer.show()
	Engine.time_scale = 0.0
	set_process(false)
	Global.money_changed.connect(func ():
		$UI/Label.text = "$" + str(Global.money))
	
	Global.new_heat.connect(func (heat):
		$"UI/Heat".text = str(heat)
		await Global.quick_tween($UI/Progress, "region_rect:size:x", region_max / 10 * heat, 1.0).finished
		if heat == 11:
			$UI/AnimatedSprite2D.play()
			await $UI/AnimatedSprite2D.animation_finished
			$UI/AnimatedSprite2D.play("loop"))
	await $CanvasLayer/Button.pressed
	Engine.time_scale = 1.0
	$CanvasLayer.queue_free()

	if not Global.shown_dialog:
		DialogManager.load_dialog(["Ahh a new casino to plunder.", "Looks like I need to go to the", "different games and make some money." , "Hehe, and maybe I will cheat along.", "the way.", "I should use WASD to navigate", "E to interact with everything", "like people and games", "and SPACE to cheat in blackjack.", "Ive got all the tools for the job", "lets just not get caught by security.", "If that does happen, my heat", "level will go up and if it", "hits eleven, Ive gotta be on my toes.", "Lets do this"], load("res://Art/cose up marcellus.png"))
		await DialogManager.dialog_finished
		Global.shown_dialog = true

	set_process(true)

func _process(_delta: float) -> void:
	if Global.playingMainMusic:
		if (Global.heat == 0 or Global.chasers == 0) and Global.heat != 11:
			$HeatSong.stream_paused = true
			if $AudioStreamPlayer2D.stream_paused:
				$AudioStreamPlayer2D.stream_paused = false
		else:
			if $HeatSong.stream_paused:
				$HeatSong.stream_paused = false
			elif not played_heat:
				played_heat = true
				$HeatSong.play()
			$AudioStreamPlayer2D.stream_paused = true
	else:
		$AudioStreamPlayer2D.stream_paused = true
		$HeatSong.stream_paused = true
	
	if Global.money >= 100000:
		$Win.play()
		set_process(false)
		DialogManager.load_dialog(["WOW, 10,000 bucks in my pocket!", "I think its time to go to the next casino."], load("res://Art/cose up marcellus.png"))
		await DialogManager.dialog_finished

		get_tree().scene_changed.connect(Global.reset, CONNECT_ONE_SHOT)
		get_tree().reload_current_scene()
	elif Global.money <= 0 and Global.can_interact:
		$Lose.play()
		set_process(false)
		DialogManager.load_dialog(["Ohh what am I doing", "I am cheating and I still lose to this casino", "I should pack my bags and get a job."], load("res://Art/cose up marcellus.png"))
		await DialogManager.dialog_finished

		get_tree().scene_changed.connect(Global.reset, CONNECT_ONE_SHOT)
		get_tree().reload_current_scene()
