extends Node2D
var Standard_deck:=[
	"D1", "D2", "D3", "D4", "D5", "D6", "D7", "D8", "D9", "D10", "D11", "D12", "D13",
	"C1", "C2", "C3", "C4", "C5", "C6", "C7", "C8", "C9", "C10", "C11", "C12", "C13",
	"H1", "H2", "H3", "H4", "H5", "H6", "H7", "H8", "H9", "H10", "H11", "H12", "H13",
	"S1", "S2", "S3", "S4", "S5", "S6", "S7", "S8", "S9", "S10", "S11", "S12", "S13"
]
var deck:=[]
"""
var deck:=[
	"D1", "D2", "D3", "D4", "D5", "D6", "D7", "D8", "D9", "D10", "D11", "D12", "D13",
	"C1", "C2", "C3", "C4", "C5", "C6", "C7", "C8", "C9", "C10", "C11", "C12", "C13",
	"H1", "H2", "H3", "H4", "H5", "H6", "H7", "H8", "H9", "H10", "H11", "H12", "H13",
	"S1", "S2", "S3", "S4", "S5", "S6", "S7", "S8", "S9", "S10", "S11", "S12", "S13"
]
"""

var removed_cards:=[]
var players:={
	"dealer":{
		"money":100,
		"bet":0,
		"hand":[],
		"cardSum":0,
		"human":false,
		"stand":false,
		"busted":false,
	},
	"you":{
		"money":100,
		"bet":20,
		"hand":[],
		"cardSum":0,
		"human":true,
		"stand":false,
		"busted":false,
	}
}
@export var newRound=false
var action=false
# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	randomize() # Replace with function body.
	playing_deck(2)
	print(deck)
	$Button.disabled=true
# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	if newRound:
		shuffle_deck(deck,6)
		$dealer/cover.visible=true
		$dealer/cover.position = Vector2(50, 0)
		dealing_phase()
		%myhand.text="Card sum: "+str(players["you"]["cardSum"])
		%bet.text="$"+str(players["you"]["bet"])
		%money.text="$"+str(players["you"]["money"])
		newRound=false
	if action:
		if all_stand():
			%hit.disabled=true
			%stand.disabled=true
			$dealer/cover.visible=false
			if !all_busted():
				dealer_turn()
			payout_phase()
			%dealerhand.text="Card sum: "+str(players["dealer"]["cardSum"])
			%winner.text=(payout_phase())
			%money.text="$"+str(players["you"]["money"])
			%bet.text="$"+str(players["you"]["bet"])
			$Button.disabled=false
		action=false
		%myhand.text="Card sum: "+str(players["you"]["cardSum"])

func _on_hit_pressed() -> void:
	action=true
	player_phase("you")

func _on_stand_pressed() -> void:
	action=true
	players["you"]["stand"]=true


func _on_button_pressed() -> void:
	reset_round()
	$newround.visible=true
	%hit.disabled=false
	%stand.disabled=false
	%winner.text=""
	%myhand.text="Card sum: ?"
	%dealerhand.text="Card sum: ?"
	$Button.disabled=true
func betting_phase(player:String, amount:int):
	players[player]["bet"]=amount
	players[player]["money"]-=amount
	
func dealing_phase():
	for player_key in players.keys():
		if players[player_key]['bet']>0 or player_key=="dealer":
			players[player_key]['hand'].append(draw_cards())
			players[player_key]['hand'].append(draw_cards())
			sum_of_hand(player_key)

func player_phase(player:String):
	#hit
	if !players[player]["busted"] or !players[player]["stand"]:
		players[player]['hand'].append(draw_cards())
		sum_of_hand(player)
		
	#stand or busted 
	#double 
	#split
func dealer_turn():
	#reveal their card
	while players["dealer"]['cardSum']<17:
		players["dealer"]['hand'].append(draw_cards())
		sum_of_hand("dealer")
	if players["dealer"]['cardSum']>21:
		players["dealer"]["busted"]=true
	else:
		players["dealer"]['stand']=true
		
func payout_phase():
	var winner:=""
	for player_key in players.keys():
		if player_key!="dealer":
			if  players[player_key]["busted"]:
				players[player_key]["bet"]=0
				winner="you busted"
			elif players[player_key]['cardSum']>players["dealer"]['cardSum'] :
				players[player_key]["money"]+=players[player_key]["bet"]*2
				players[player_key]["bet"]=0
				winner="you Win"
			elif players[player_key]['cardSum']<players["dealer"]['cardSum'] and !players["dealer"]['busted']:
				players[player_key]["bet"]=0	
				winner="dealer Win"
			else:
				players[player_key]["money"]+=players[player_key]["bet"]*2
				players[player_key]["bet"]=0
				winner="dealer Busted you win"
	return winner
				
func reset_round():
	for player_key in players.keys():
		players[player_key]["hand"]=[]
		players[player_key]["bet"]=0
		players[player_key]["busted"]=false
		players[player_key]["stand"]=false


#helper funcs

func sum_array(array:Array):
	var sum=0
	for i in array:
		sum+=i
	return sum

func sum_of_hand(player:String):
	var cardlist:=[]
	var cards=players[player]["hand"]
	for card in cards:
		var rank= int (card.substr(1,card.length()-1))
		if rank >=10:
			rank=10
		elif rank==1:
			rank=11
		cardlist.append(rank)
	if 11 in cardlist:
		for ace_index in range(cardlist.size()):
			if cardlist[ace_index]==11 and sum_array(cardlist)>21:
				cardlist[ace_index]=1
		
	players[player]["cardSum"]= sum_array(cardlist)
	if sum_array(cardlist)>21:
		players[player]["busted"]=true
		players[player]["stand"]=true
	return sum_array(cardlist)
	
func draw_cards():
	#var card_index= randi() % deck.size()
	#var card =deck[card_index]
	#deck.remove_at(card_index)
	var card =deck[0]
	removed_cards.append(deck[0])
	deck.remove_at(0)
	return card 

func all_stand():
	
	var all_stand = true
	for player_key in players.keys():
		if (!players[player_key]["stand"] and player_key!="dealer") :
			all_stand = false
	return all_stand
func all_busted():
	
	var all_busted = true
	for player_key in players.keys():
		if (!players[player_key]["busted"] and player_key!="dealer") :
			all_busted = false
	return all_busted

func shuffle_deck(deck:Array,cut:int):
	if deck.size()<=cut:
		deck.append_array(removed_cards)
		removed_cards.clear()
	deck.shuffle()
func playing_deck(number_of_decks:int):
	for i in range(number_of_decks):
		deck.append_array(Standard_deck)
