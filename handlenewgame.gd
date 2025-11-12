extends CanvasLayer
@onready var logic =$".."
@onready var bettext= %betamount
var bet:=10
# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	bettext.text=str(bet)


# Called every frame. 'delta' is the elapsed time since the previous frame.	


func _on_up_pressed() -> void:
	bet+=10
	bettext.text=str(bet)


func _on_down_pressed() -> void:
	if bet>10:
		bet-=10
		bettext.text=str(bet)

func _on_start_pressed() -> void:
	
	logic.betting_phase("you",bet)
	$".".visible=false
	logic.newRound=true
