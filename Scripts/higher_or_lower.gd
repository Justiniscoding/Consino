extends Node2D

var first_roll = 0
var bet = 0

func _ready() -> void:
	$Lower.pressed.connect(func ():
		if bet == 0:
			bet = 1
			Global.change_money(-10)
			roll())
	$Higher.pressed.connect(func ():
		if bet == 0:
			bet = 2
			Global.change_money(-10)
			roll())
	$Roll.pressed.connect(roll)

func roll() -> void:
	$Die1.start_roll()
	$Die2.start_roll()

	# $Die1.text = str(randi_range(1, 6))
	# $Die2.text = str(randi_range(1, 6))
	#
	# var roll_sum = int($Die1.text) + int($Die2.text)
	#
	# $Label.text = "+                =     " + str(roll_sum)
	#
	# if first_roll == 0:
	# 	first_roll = roll_sum
	#
	# if bet != 0:
	# 	var won = (first_roll < roll_sum and bet == 2) or (first_roll > roll_sum and bet == 1)
	#
	# 	if won:
	# 		Global.change_money(20)
	#
	# 	bet = 0
	# 	first_roll = roll_sum
