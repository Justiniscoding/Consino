extends Node2D

var region_max = 159.0

func _ready() -> void:
	Global.money_changed.connect(func ():
		$UI/Label.text = "$" + str(Global.money))
	
	Global.new_heat.connect(func (heat):
		$"UI/Heat".text = str(heat)
		await Global.quick_tween($UI/Progress, "region_rect:size:x", region_max / 10 * heat, 1.0).finished
		if heat == 11:
			$UI/AnimatedSprite2D.play()
			await $UI/AnimatedSprite2D.animation_finished
			$UI/AnimatedSprite2D.play("loop"))
		
	await get_tree().create_timer(2.0).timeout
	# Global.increase_heat(11)

func _process(_delta: float) -> void:
	if Global.playingMainMusic and ($AudioStreamPlayer2D.playing == false and $HeatSong.playing == false):
		if Global.heat == 0:
			$AudioStreamPlayer2D.stream_paused = false
		else:
			if $HeatSong.stream_paused:
				$HeatSong.stream_paused = false
			else:
				$HeatSong.play()
			$AudioStreamPlayer2D.stream_paused = true
	elif !Global.playingMainMusic:
		$AudioStreamPlayer2D.stream_paused = true
