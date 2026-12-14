extends Node2D

signal interaction_ended
signal money_changed
signal close_game

var can_interact = true

var shown_dialog = false

var money = 500
var possibleMarkers
var playingMainMusic = true

var cheating = false
var playing_game = false

var heat = 0

var chasers = 0

var current_bet = 0

signal new_heat(amount: int)

func reset() -> void:
	heat = 0
	money = 500
	chasers = 0
	_ready()
	playingMainMusic = true
	cheating = false
	can_interact = true

func _ready() -> void:
	possibleMarkers = get_tree().get_nodes_in_group("npc_markers")

func increase_heat(amount) -> void:
	heat = min(11, heat + amount)
	emit_signal("new_heat", heat)

func change_money(gain: int) -> void:
	money += gain
	money_changed.emit()

func set_interaction(interaction: bool) -> void:
	can_interact = interaction

	if can_interact:
		interaction_ended.emit()

func quick_tween(object, property, value, speed) -> Tween:
	var tween = get_tree().create_tween()
	tween.tween_property(object, property, value, speed)
	tween.play()
	return tween
