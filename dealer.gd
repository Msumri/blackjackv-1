extends Node2D
@onready var logic = $".."
@onready var cards_sprite: AnimatedSprite2D = %cards
@onready var frame_texture = cards_sprite.sprite_frames
@onready var cover=$cover
# Keep track of current card sprites
var card_sprites: Array[Sprite2D] = []
# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	update_hand()  # Draw cards initially
func _process(delta: float) -> void:
	# Only update if hand changes
	var cards = logic.players["dealer"]['hand']
	if cards.size() != card_sprites.size():
		update_hand()

func update_hand() -> void:
	# Remove old card sprites
	for sprite in card_sprites:
		sprite.queue_free()
	card_sprites.clear()

	var cards = logic.players["dealer"]['hand']
	for i in range(cards.size()):
		var cardimage=0
		var card = cards[i]
		var rank = int(card.substr(1, card.length() - 1))
		if "D" in card:
			cardimage=rank - 1
		elif "C" in card:
			cardimage=rank + 12
		elif "H" in card:
			cardimage=rank + 25
		elif "S" in card:
			cardimage=rank + 38
		var new_sprite = Sprite2D.new()
		new_sprite.texture = frame_texture.get_frame_texture('cards',cardimage )
		# Layout cards horizontally with spacing
		new_sprite.position = Vector2(50 * i, 0)
		add_child(new_sprite)
		card_sprites.append(new_sprite)
