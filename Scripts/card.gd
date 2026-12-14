extends Node2D

enum CardSuit {
	DIAMONDS,
	HEARTS,
	CLUBS,
	SPADES
}

@export var card_number := 13
@export var suit := CardSuit.CLUBS
@export var face_down := false

var grayscale_material = preload("res://Grayscale.tres")

const MOVE_SPEED = 250

signal move_finished

var target_position: Vector2
var target_rotation: float
var grayscale := false

func flip() -> void:
	face_down = !face_down

	var to_hide = $Face if face_down else $Pattern
	var to_show = $Pattern if face_down else $Face

	var tween = get_tree().create_tween()

	to_show.show()

	tween.tween_property(to_hide, "scale:x", 0.0, 0.1)
	tween.tween_property(to_show, "scale:x", 1.0, 0.1)

	tween.play()

	await tween.finished

	to_hide.hide()

func toggle_grayscale() -> void:
	grayscale = not grayscale

	if grayscale:
		$Face.material = grayscale_material
	else:
		$Face.material = null

func _ready() -> void:
	$Face.frame = suit * 14 + card_number - 1
	$Pattern.frame = 13

	set_process(false)

	if face_down:
		$Face.scale.x = 0
		$Face.hide()
	else:
		$Pattern.scale.x = 0
		$Pattern.hide()

func _to_string() -> String:
	var number_str

	if card_number == 13:
		number_str = "King"
	elif card_number == 12:
		number_str = "Queen"
	elif card_number == 11:
		number_str = "Jack"
	elif card_number >= 2:
		number_str = str(card_number)
	else:
		number_str = "Ace"
	
	var suit_str

	match suit:
		0:
			suit_str = "Diamonds"
		1:
			suit_str = "Hearts"
		2:
			suit_str = "Clubs"
		3: 
			suit_str = "Spades"

	return number_str + " of " + suit_str


func move_to(target: Vector2, rot: float) -> void:
	target_position = target
	target_rotation = rot
	set_process(true)

func _process(delta: float) -> void:
	position = position.move_toward(target_position, MOVE_SPEED * delta)
	rotation_degrees = move_toward(rotation_degrees, target_rotation, MOVE_SPEED * delta)

	if position.is_equal_approx(target_position):
		move_finished.emit()
		set_process(false)
