extends Node2D

var region_max = 159.0

func _ready() -> void:
	Global.money_changed.connect(func ():
		$UI/Label.text = "$" + str(Global.money))
	
	Global.new_heat.connect(func (heat):
		Global.quick_tween($UI/Progress, "region:size:x", region_max / 10 * heat, 1.0))
		
	await get_tree().create_timer(2.0).timeout
	Global.increase_heat(3)

func _process(_delta: float) -> void:
	if Global.playingMainMusic and $AudioStreamPlayer2D.playing == false:
		$AudioStreamPlayer2D.stream_paused = false
	elif !Global.playingMainMusic:
		$AudioStreamPlayer2D.stream_paused = true
