extends Node2D

func _ready() -> void:
	Global.money_changed.connect(func ():
		$UI/Label.text = "$" + str(Global.money))
		
func _process(delta: float) -> void:
	if Global.playingMainMusic and $AudioStreamPlayer2D.playing == false:
		$AudioStreamPlayer2D.stream_paused = false
	elif !Global.playingMainMusic:
		$AudioStreamPlayer2D.stream_paused = true
