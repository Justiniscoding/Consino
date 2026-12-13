extends Node2D

var first_roll = 0
var bet = 0

var roll1 = 0
var roll2 = 0

func _ready() -> void:
	$Lower.pressed.connect(func ():
		$Higher.hide()
		$Label.hide()
		$Lower.hide()
		bet = 1
		roll())
	$Higher.pressed.connect(func ():
		$Higher.hide()
		$Label.hide()
		$Lower.hide()
		bet = 2
		roll())
	$Roll.pressed.connect(roll)
	$Die1.roll.connect(func (result: int):
		roll1 = result
		if roll2 != 0:
			roll_done())
	$Die2.roll.connect(func (result: int):
		roll2 = result
		if roll1 != 0:
			roll_done())

func roll() -> void:
	roll1 = 0
	roll2 = 0

	$Die1.start_roll()
	$Die2.start_roll()

	$Roll.hide()
	$Equation.hide()

	if bet == 0:
		Global.change_money(-10)


func roll_done():
	$Sum.show()
	$Higher.show()
	$Lower.show()
	$Label.show()
	$Equation.show()

	var sum = roll1 + roll2

	$Sum.text = str(sum)

	if first_roll != 0:
		if first_roll > sum and bet == 1 or first_roll < sum and bet == 2:
			Global.change_money(20)
		first_roll = 0
		$Higher.hide()
		$Lower.hide()
		$Label.hide()
		await get_tree().create_timer(3.0).timeout
		$Sum.hide()
		$Equation.hide()
		$Roll.show()
		bet = 0
	else:
		first_roll = sum
